import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_web_auth_2/flutter_web_auth_2.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import '../config.dart';
import '../features/personalization/models/user_model.dart';

class APIs {
  APIs._();

  ///******************* User Related APIs *******************
  /// ----------- Google Sign-In Mobile / Web ------------
  static Future<UserModel?> signInWithGoogle() async {
    try {
      final signIn = GoogleSignIn.instance;
      await signIn.initialize(serverClientId: Config.googleClientId);
      GoogleSignInAccount? user = await signIn.attemptLightweightAuthentication();
      user ??= await signIn.authenticate();

      return UserModel(
        id: user.id,
        email: user.email,
        name: user.displayName ?? '',
        profilePicture: user.photoUrl ?? '',
      );
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        return null;
      }
      return null;
    } catch (e) {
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

      if (accessToken == null) return null;

      final userInfoResp = await http.get(Uri.parse('https://www.googleapis.com/oauth2/v3/userinfo'), headers: {'Authorization': 'Bearer $accessToken'});

      if (userInfoResp.statusCode != 200) return null;

      final userData = json.decode(userInfoResp.body);

      return UserModel(
        id: userData['sub'] ?? '',
        email: userData['email'] ?? '',
        name: userData['name'] ?? '',
        profilePicture: userData['picture'] ?? '',
      );
    } catch (e, s) {
      log('Google Sign-In Desktop Error: $e', stackTrace: s);
      return null;
    }
  }

  /// ----------- Выход из Google-аккаунта -----------
  static Future<void> signOutGoogle() async {
    final GoogleSignIn googleSignIn = GoogleSignIn.instance;
    await googleSignIn.signOut();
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
}
