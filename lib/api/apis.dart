import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:lumi_home/core/services/personalizations/user_profile_firestore_service.dart';
import 'package:lumi_home/features/personalization/models/user_profile_model.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_web_auth_2/flutter_web_auth_2.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import '../config.dart';
import '../features/personalization/models/user_model.dart';

class APIs {
  ///******************* User Related APIs *******************
  /// ----------- Google Sign-In Mobile / Web ------------
  static Future<UserModel?> signInWithGoogle() async {
    try {
      final signIn = GoogleSignIn.instance;

      await signIn.initialize(serverClientId: Config.googleClientId);

      GoogleSignInAccount? googleUser = await signIn.attemptLightweightAuthentication();

      googleUser ??= await signIn.authenticate();

      final googleAuth = googleUser.authentication;
      final idToken = googleAuth.idToken;

      if (idToken == null) {
        log('Google ID token is null');
        return null;
      }

      final credential = GoogleAuthProvider.credential(idToken: idToken);
      final userCredential = await FirebaseAuth.instance.signInWithCredential(credential);
      final firebaseUser = userCredential.user;

      if (firebaseUser == null) {
        log('Firebase user is null');
        return null;
      }

      await syncUserProfiles(firebaseUser);

      return UserModel(id: firebaseUser.uid, email: firebaseUser.email ?? '', name: firebaseUser.displayName ?? '', profilePicture: firebaseUser.photoURL ?? '');
    } on GoogleSignInException catch (e, s) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        return null;
      }

      log('Google Sign-In Error: $e', stackTrace: s);
      return null;
    } on FirebaseAuthException catch (e, s) {
      log('Firebase Auth Error: ${e.code} — ${e.message}', stackTrace: s);
      return null;
    } catch (e, s) {
      log('Sign-In Error: $e', stackTrace: s);
      return null;
    }
  }

  /// ----------- Google Sign-In Desktop (OAuth) ------------
  static Future<UserModel?> signInWithGoogleDesktop() async {
    if (!(Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
      log('Not a desktop platform');
      return null;
    }

    try {
      final clientId = Config.googleDesktopClientId;
      final clientSecret = Config.googleDesktopServerClientId;
      final redirectUri = 'http://localhost:8080';

      final authUrl = Uri.https('accounts.google.com', '/o/oauth2/v2/auth', {
        'client_id': clientId,
        'redirect_uri': redirectUri,
        'response_type': 'code',
        'scope': 'openid email profile',
        'access_type': 'offline',
        'prompt': 'consent',
      });

      final result = await FlutterWebAuth2.authenticate(url: authUrl.toString(), callbackUrlScheme: 'http');

      final code = Uri.parse(result).queryParameters['code'];
      if (code == null) return null;

      final tokenResponse = await http.post(
        Uri.parse('https://oauth2.googleapis.com/token'),
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        body: {
          'code': code,
          'client_id': clientId,
          'client_secret': clientSecret,
          'redirect_uri': redirectUri,
          'grant_type': 'authorization_code',
        },
      );

      if (tokenResponse.statusCode != 200) {
        log('Failed to get token: ${tokenResponse.body}');
        return null;
      }

      final tokenData = json.decode(tokenResponse.body);
      final accessToken = tokenData['access_token'] as String?;
      final idToken = tokenData['id_token'] as String?;

      if (accessToken == null || idToken == null) {
        log('Google access token or ID token is null');
        return null;
      }

      final credential = GoogleAuthProvider.credential(accessToken: accessToken, idToken: idToken);
      final userCredential = await FirebaseAuth.instance.signInWithCredential(credential);

      final firebaseUser = userCredential.user;

      if (firebaseUser == null) {
        log('Firebase user is null');
        return null;
      }

      await syncUserProfiles(firebaseUser);

      return UserModel(id: firebaseUser.uid, email: firebaseUser.email ?? '', name: firebaseUser.displayName ?? '', profilePicture: firebaseUser.photoURL ?? '');
    } catch (e, s) {
      log('Google Sign-In Desktop Error: $e', stackTrace: s);
      return null;
    }
  }

  /// ----------- Регистрация через Email -----------
  static Future<UserCredential> signUpWithEmail({required String email, required String password}) async {
    final auth = FirebaseAuth.instance;

    await auth.setLanguageCode('ru');

    final credential = await auth.createUserWithEmailAndPassword(email: email.trim(), password: password);

    final user = credential.user;

    if (user != null) {
      await syncUserProfiles(user);
    }

    return credential;
  }

  /// ----------- Вход через Email -----------
  static Future<UserCredential> signInWithEmail({required String email, required String password}) async {
    final auth = FirebaseAuth.instance;

    await auth.setLanguageCode('ru');

    return await auth.signInWithEmailAndPassword(email: email.trim(), password: password);
  }

  /// ----------- Выход из аккаунта -----------
  static Future<void> signOut() async {
    await FirebaseAuth.instance.signOut();

    try {
      await GoogleSignIn.instance.signOut();
    } catch (error) {
      log('Google signOut error: $error');
    }
  }

  /// ----------- Очистка кэша приложения -----------
  static Future<void> clearCache() async {
    try {
      final tempDir = await getTemporaryDirectory();

      if (tempDir.existsSync()) await _deleteDirectory(tempDir);
      PaintingBinding.instance.imageCache.clear();
      PaintingBinding.instance.imageCache.clearLiveImages();
    } catch (e) {
      log('Ошибка очистки кэша: $e');
    }
  }

  /// ----------- Удаление директории -----------
  static Future<void> _deleteDirectory(Directory dir) async {
    if (dir.existsSync()) {
      for (var file in dir.listSync()) {
        if (file is File) {
          file.deleteSync();
        } else if (file is Directory) {
          await _deleteDirectory(file);
        }
      }
    }
  }

  /// -----------  -----------
  static Future<void> syncUserProfiles(User firebaseUser) async {
    final profileService = UserProfileFirestoreService();
    final profile = UserProfileModel(id: firebaseUser.uid, authorName: firebaseUser.displayName ?? 'Пользователь', authorAvatar: firebaseUser.photoURL);

    await profileService.syncPublicProfile(profile);
  }
}
