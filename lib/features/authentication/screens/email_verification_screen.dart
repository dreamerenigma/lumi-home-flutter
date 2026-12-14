import 'dart:developer';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:lumi_home/common/widgets/headers/app_screen_header.dart';
import 'package:lumi_home/routes/routes.dart';
import 'package:lumi_home/utils/constants/app_colors.dart';
import 'package:lumi_home/utils/constants/app_sizes.dart';
import 'package:material_ui/material_ui.dart';

class EmailVerificationScreen extends StatefulWidget {
  final String email;

  const EmailVerificationScreen({
    super.key,
    required this.email,
  });

  @override
  State<EmailVerificationScreen> createState() => _EmailVerificationScreenState();
}

class _EmailVerificationScreenState extends State<EmailVerificationScreen> {
  bool isChecking = false;
  bool isSending = false;

  Future<void> _checkVerification() async {
    setState(() {
      isChecking = true;
    });

    try {
      final user = FirebaseAuth.instance.currentUser;

      if (user == null) {
        Get.snackbar('Ошибка', 'Не удалось получить данные аккаунта');
        return;
      }

      await user.reload();

      final refreshedUser = FirebaseAuth.instance.currentUser;

      if (refreshedUser?.emailVerified == true) {
        Get.snackbar('Успешно', 'Электронная почта подтверждена');

        Get.offAllNamed(Routes.splash);
      } else {
        Get.snackbar('Почта не подтверждена', 'Перейдите по ссылке из письма и попробуйте снова');
      }
    } catch (error) {
      Get.snackbar('Ошибка', 'Не удалось проверить подтверждение почты');
      log('Email verification check error: $error');
    } finally {
      if (mounted) {
        setState(() {
          isChecking = false;
        });
      }
    }
  }

  Future<void> _resendVerificationEmail() async {
    setState(() {
      isSending = true;
    });

    try {
      final user = FirebaseAuth.instance.currentUser;

      if (user == null) {
        throw Exception('Пользователь не авторизован');
      }

      await user.sendEmailVerification();

      Get.snackbar('Письмо отправлено', 'Проверьте свою электронную почту');
    } catch (error) {
      Get.snackbar('Ошибка', 'Не удалось отправить письмо повторно');
      log('Resend verification error: $error');
    } finally {
      if (mounted) {
        setState(() {
          isSending = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const AppScreenHeader(title: 'Подтверждение почты'),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.mark_email_unread_outlined, size: 75, color: AppColors.greenColorDark),
                    const SizedBox(height: 28),
                    Text(
                      'Проверьте свою почту',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: AppSizes.fontSizeXl, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Мы отправили письмо со ссылкой для подтверждения на:',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.grey, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400, height: 1.4),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      widget.email,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.greenColorDark, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Откройте письмо и перейдите по ссылке, чтобы подтвердить адрес электронной почты.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.grey, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400, height: 1.5),
                    ),
                    const SizedBox(height: 32),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: isChecking ? null : _checkVerification,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.greenColorDark,
                          foregroundColor: AppColors.white,
                          disabledBackgroundColor: AppColors.greenColorDark,
                          disabledForegroundColor: AppColors.white,
                          elevation: 0,
                          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(35)),
                          side: BorderSide.none,
                        ),
                        child: isChecking
                          ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: AppColors.white))
                          : Text('Я подтвердил почту',  style: TextStyle(color: AppColors.grey, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w500)),
                      ),
                    ),

                    const SizedBox(height: 18),

                    TextButton(
                      onPressed: isSending ? null : _resendVerificationEmail,
                      child: Text(
                        isSending ? 'Отправляем письмо...' : 'Отправить письмо повторно',
                        style: TextStyle(color: AppColors.greenColorDark, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
