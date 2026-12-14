import 'dart:developer';
import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/gestures.dart';
import 'package:lumi_home/api/apis.dart';
import 'package:lumi_home/core/enum/user_gender_type.dart';
import 'package:lumi_home/core/services/authentication/user_firestore_service.dart';
import 'package:lumi_home/features/authentication/screens/email_verification_screen.dart';
import 'package:lumi_home/features/authentication/widgets/images/sign_up_avatar.dart';
import 'package:lumi_home/features/journals/widgets/dialogs/gallery_bottom_sheet_dialog.dart';
import 'package:lumi_home/features/personalization/models/user_model.dart';
import 'package:lumi_home/utils/constants/app_images.dart';
import 'package:material_ui/material_ui.dart';
import 'package:photo_manager/photo_manager.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_sizes.dart';
import 'package:get/get.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  File? _avatarFile;
  UserGenderType? _selectedGender;

  bool isLoading = false;

  String? get _genderAvatar {
    switch (_selectedGender) {
      case UserGenderType.male:
        return AppImages.man;
      case UserGenderType.female:
        return AppImages.woman;
      case null:
        return null;
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> _onPickAvatar() async {
    try {
      final permission = await PhotoManager.requestPermissionExtend();

      if (!permission.hasAccess) {
        await PhotoManager.openSetting();
        return;
      }

      final albums = await PhotoManager.getAssetPathList(type: RequestType.image, hasAll: true);

      if (albums.isEmpty || !mounted) return;

      final result = await showGalleryBottomSheetDialog(context, albums: albums, initialSelection: const [], singleSelection: true, enableCamera: true);

      if (!mounted || result == null) return;

      File? selectedFile;

      if (result.capturedFile != null) {
        selectedFile = File(result.capturedFile!.path);
      }

      else if (result.selectedImages.isNotEmpty) {
        selectedFile = await result.selectedImages.first.file;
      }

      if (!mounted || selectedFile == null) return;

      setState(() {
        _avatarFile = selectedFile;
      });
    } catch (error, stackTrace) {
      log('Avatar selection error: $error', stackTrace: stackTrace);
      Get.snackbar('Ошибка', 'Не удалось выбрать фотографию');
    }
  }

  Future<void> _register() async {
    final name = nameController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text;

    if (name.isEmpty) {
      Get.snackbar('Ошибка', 'Введите имя пользователя');
      return;
    }

    if (email.isEmpty || password.isEmpty) {
      Get.snackbar('Ошибка', 'Заполните электронную почту и пароль');
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      final credential = await APIs.signUpWithEmail(email: email, password: password);
      final user = credential.user;

      if (user == null) {
        throw Exception('Не удалось создать пользователя');
      }

      await user.updateDisplayName(name);
      await user.reload();

      final updatedUser = FirebaseAuth.instance.currentUser;

      if (updatedUser == null) {
        throw Exception('Не удалось получить созданного пользователя');
      }

      final profile = UserModel(id: user.uid, name: name, email: user.email ?? email, profilePicture: user.photoURL ?? '', gender: _selectedGender);

      await UserFirestoreService().syncUser(profile, gender: _selectedGender);

      bool emailSent = false;

      try {
        await user.sendEmailVerification();
        emailSent = true;
      } catch (error) {
        log('Email verification error: $error');
      }

      if (!mounted) return;

      Get.to(() => EmailVerificationScreen(email: email));

      if (!emailSent) {
        Get.snackbar('Аккаунт создан', 'Не удалось отправить письмо. Попробуйте отправить его повторно.');
      }
    } on FirebaseAuthException catch (error) {
      String message;

      switch (error.code) {
        case 'email-already-in-use':
          message = 'Аккаунт с таким адресом уже существует';
          break;
        case 'invalid-email':
          message = 'Некорректный адрес электронной почты';
          break;
        case 'weak-password':
          message = 'Пароль слишком простой';
          break;
        case 'operation-not-allowed':
          message = 'Регистрация по электронной почте отключена';
          break;
        case 'network-request-failed':
          message = 'Проверьте подключение к интернету';
          break;
        default:
          message = 'Не удалось зарегистрироваться. Попробуйте ещё раз';
      }

      Get.snackbar('Ошибка регистрации', message);
    } catch (error) {
      Get.snackbar('Ошибка', 'Не удалось создать аккаунт');
      log('Registration error: $error');
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(viewInsets: EdgeInsets.zero, padding: EdgeInsets.zero, viewPadding: EdgeInsets.zero),
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        body: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 40),
                InkWell(
                  onTap: () => Get.back(),
                  mouseCursor: SystemMouseCursors.basic,
                  splashColor: AppColors.transparent,
                  splashFactory: NoSplash.splashFactory,
                  hoverColor: AppColors.transparent,
                  highlightColor: AppColors.transparent,
                  focusColor: AppColors.transparent,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.arrow_back_ios_new_rounded, size: 25, color: AppColors.primary),
                        SizedBox(width: 6),
                        Text("Назад", style: TextStyle(color: AppColors.primary, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 60),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Center(
                    child: Column(
                      children: [
                        Text("Регистрация", style: TextStyle(fontSize: AppSizes.fontSizeLg, fontWeight: FontWeight.bold)),
                        SizedBox(height: 8),
                        Text("Создайте аккаунт, чтобы войти", style: TextStyle(color: AppColors.darkGrey, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400)),
                        const SizedBox(height: 30),
                        _buildUserAvatar(),
                        const SizedBox(height: 20),
                        SizedBox(
                          height: 48,
                          child: TextSelectionTheme(
                            data: TextSelectionThemeData(
                              cursorColor: AppColors.primary,
                              selectionColor: AppColors.primary.withAlpha((0.3 * 255).toInt()),
                              selectionHandleColor: AppColors.primary,
                            ),
                            child: TextField(
                              controller: nameController,
                              textAlign: TextAlign.center,
                              decoration: InputDecoration(
                                hintText: "Имя пользователя",
                                hintStyle: TextStyle(color: context.isDarkMode ? AppColors.darkGrey : AppColors.grey, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400),
                                filled: true,
                                fillColor: AppColors.greenCardDark,
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                                contentPadding: const EdgeInsets.symmetric(vertical: 8),
                              ),
                              style: TextStyle(color: context.isDarkMode ? AppColors.white : AppColors.black, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        _buildGenderSelector(),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 48,
                          child: TextSelectionTheme(
                            data: TextSelectionThemeData(
                              cursorColor: AppColors.primary,
                              selectionColor: AppColors.primary.withAlpha((0.3 * 255).toInt()),
                              selectionHandleColor: AppColors.primary,
                            ),
                            child: TextField(
                              controller: emailController,
                              textAlign: TextAlign.center,
                              decoration: InputDecoration(
                                hintText: "Электронная почта",
                                hintStyle: TextStyle(color: context.isDarkMode ? AppColors.darkGrey : AppColors.grey, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400),
                                filled: true,
                                fillColor: AppColors.greenCardDark,
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                                contentPadding: const EdgeInsets.symmetric(vertical: 8),
                              ),
                              style: TextStyle(color: context.isDarkMode ? AppColors.white : AppColors.black, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 48,
                          child: TextSelectionTheme(
                            data: TextSelectionThemeData(
                              cursorColor: AppColors.primary,
                              selectionColor: AppColors.primary.withAlpha((0.3 * 255).toInt()),
                              selectionHandleColor: AppColors.primary,
                            ),
                            child: TextField(
                              controller: passwordController,
                              textAlign: TextAlign.center,
                              obscureText: true,
                              obscuringCharacter: '*',
                              decoration: InputDecoration(
                                hintText: "Пароль",
                                hintStyle: TextStyle(color: context.isDarkMode ? AppColors.darkGrey : AppColors.grey, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400),
                                filled: true,
                                fillColor: AppColors.greenCardDark,
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                                contentPadding: const EdgeInsets.symmetric(vertical: 8),
                              ),
                              style: TextStyle(color: context.isDarkMode ? AppColors.white : AppColors.black, fontWeight: FontWeight.w400),
                            ),
                          ),
                        ),
                        const SizedBox(height: 30),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: isLoading ? null : _register,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: AppColors.black,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              side: BorderSide.none,
                            ),
                            child: isLoading
                              ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: AppColors.white))
                              : Text('Продолжить', style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w500),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 16,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: RichText(
                  textAlign: TextAlign.center,
                  text: TextSpan(
                    style: TextStyle(fontSize: AppSizes.fontSizeSm, color: AppColors.darkGrey, fontWeight: FontWeight.w400, height: 1.4),
                    children: [
                      const TextSpan(text: "Войдя в свой аккаунт, вы соглашаетесь с нашей "),
                      TextSpan(
                        text: "Политикой конфиденциальности",
                        style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w400),
                        recognizer: TapGestureRecognizer()..onTap = () {},
                      ),
                      const TextSpan(text: " и "),
                      TextSpan(
                        text: "Условиями использования",
                        style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w400),
                        recognizer: TapGestureRecognizer()..onTap = () {},
                      ),
                      const TextSpan(text: "."),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUserAvatar() {
    return Center(
      child: SignUpAvatar(
        image: _avatarFile != null ? FileImage(_avatarFile!) : null,
        placeholder: _genderAvatar != null ? AssetImage(_genderAvatar!) : null,
        onTap: _onPickAvatar,
      ),
    );
  }

  Widget _buildGenderSelector() {
    return Column(
      children: [
        Row(
          children: [
            _buildGenderOption(gender: UserGenderType.male, title: 'Мужской', image: AppImages.man),
            const SizedBox(width: 12),
            _buildGenderOption(gender: UserGenderType.female, title: 'Женский', image: AppImages.woman),
          ],
        ),
      ],
    );
  }

  Widget _buildGenderOption({required UserGenderType gender, required String title, required String image}) {
    final isSelected = _selectedGender == gender;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedGender = gender;
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary.withValues(alpha: 0.12) : AppColors.greenCardDark,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: isSelected ? AppColors.primary : AppColors.transparent, width: 1.5),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(image, width: 32, height: 32, fit: BoxFit.cover),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  title,
                  style: TextStyle(color: context.isDarkMode ? AppColors.white : AppColors.black, fontSize: AppSizes.fontSizeSm, fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400),
                ),
              ),
              if (isSelected) ...[
                const SizedBox(width: 5),
                Icon(Icons.check_circle_rounded, size: 18, color: AppColors.primary),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
