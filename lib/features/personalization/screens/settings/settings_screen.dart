import 'dart:developer';
import 'package:android_intent_plus/android_intent.dart';
import 'package:app_settings/app_settings.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:lumi_home/common/widgets/headers/app_screen_header.dart';
import 'package:lumi_home/core/services/personalizations/care_notification_storage_service.dart';
import 'package:lumi_home/features/personalization/controllers/user_controller.dart';
import 'package:lumi_home/features/personalization/models/care_notification_settings_model.dart';
import 'package:lumi_home/features/personalization/models/settings_option_model.dart';
import 'package:lumi_home/features/personalization/screens/profile/user_profile_screen.dart';
import 'package:lumi_home/features/personalization/screens/settings/delete_account_screen.dart';
import 'package:lumi_home/features/personalization/screens/settings/photography_tips_screen.dart';
import 'package:lumi_home/features/personalization/screens/settings/themes_screen.dart';
import 'package:lumi_home/features/personalization/widgets/dialogs/care_notification_bottom_sheet.dart';
import 'package:lumi_home/features/personalization/widgets/dialogs/logout_dialog.dart';
import 'package:lumi_home/features/personalization/widgets/items/plan_feature_item.dart';
import 'package:lumi_home/features/utils/widgets/scrolls/no_glow_scroll_behavior.dart';
import 'package:lumi_home/routes/routes.dart';
import 'package:lumi_home/utils/helpers/db_helper.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:lumi_home/features/personalization/screens/settings/plan_management_screen.dart';
import 'package:lumi_home/features/personalization/screens/settings/select_language_screen.dart';
import 'package:lumi_home/utils/constants/app_sizes.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../api/apis.dart';
import '../../../../utils/constants/app_colors.dart';
import '../../../../utils/constants/app_vectors.dart';
import '../../widgets/dialogs/confirm_clear_cash_dialog.dart';
import '../../widgets/options/settings_option.dart';
import '../help/help_center_screen.dart';
import '../help/support/support_screen.dart';
import '../info/info_app_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final CareNotificationStorageService notificationStorage;
  late final UserController userController;
  CareNotificationSettingsModel? notificationSettings;
  String cacheSize = '751K';
  bool isAutoSaveEnabled = true;
  DateTime? userCreatedAt;

  @override
  void initState() {
    super.initState();
    userController = Get.find<UserController>();
    notificationStorage = CareNotificationStorageService();
    notificationSettings = notificationStorage.getSettings();
    _loadUserCreatedAt();
  }

  Future<void> _openCareNotificationSettings() async {
    final currentSettings = notificationSettings ?? CareNotificationSettingsModel.initial();
    final result = await showCareNotificationBottomSheet(context, initialTime: currentSettings.time, initialEnabled: currentSettings.isEnabled);

    if (!mounted || result == null) return;

    await notificationStorage.saveSettings(result);

    if (!mounted) return;

    setState(() {
      notificationSettings = result;
    });
  }

  Future<void> _loadUserCreatedAt() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    try {
      final document = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();

      if (!mounted || !document.exists) return;

      final createdAt = document.data()?['createdAt'];

      if (createdAt is Timestamp) {
        setState(() {
          userCreatedAt = createdAt.toDate();
        });
      }
    } catch (error) {
      log('Ошибка получения даты регистрации: $error');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            AppScreenHeader(title: 'Настройки'),
            Expanded(
              child: ScrollConfiguration(
                behavior: NoGlowScrollBehavior(),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.only(left: 20, right: 20, bottom: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 16),
                      Text('Членство', style: TextStyle(fontSize: AppSizes.fontSizeBg, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 14),
                      SettingsSection(
                        context: context,
                        options: [
                          SettingsOptionModel(iconPath: AppVectors.premium, title: 'Моя премиальная услуга', subtitle: 'Статус членства: Premium', onTap: () {}),
                          SettingsOptionModel(
                            iconPath: AppVectors.plan,
                            title: 'Управление Планом',
                            onTap: () async {
                              if (userCreatedAt == null) {
                                Get.snackbar('Ошибка', 'Не удалось получить дату регистрации пользователя');
                                return;
                              }

                              Get.to(() => PlanManagementScreen(
                                registeredAt: userCreatedAt!,
                                identifiedPlantsCount: 12,
                                addedPlantsCount: 8,
                                features: [
                                  PlanFeatureItem(iconPath: AppVectors.cameraFilled, title: 'Неограниченная идентификация', iconWidth: 28, iconHeight: 28, iconColor: AppColors.greenColorDark),
                                  PlanFeatureItem(iconPath: AppVectors.medkit, title: 'Неограниченные проверки состояния растений', iconWidth: 25, iconHeight: 25, iconColor: AppColors.orange),
                                  PlanFeatureItem(iconPath: AppVectors.naturePlant, title: 'Подробное руководство по уходу за растениями', iconWidth: 25, iconHeight: 25, iconColor: AppColors.blueGreen),
                                  PlanFeatureItem(iconPath: AppVectors.dog, title: 'Токсично для питомцев', iconWidth: 25, iconHeight: 25),
                                  PlanFeatureItem(iconPath: AppVectors.idWeed, title: 'Идентификация сорняков', iconWidth: 25, iconHeight: 25),
                                  PlanFeatureItem(iconPath: AppVectors.plant, title: 'Поисковику растений', iconWidth: 25, iconHeight: 25),
                                  PlanFeatureItem(iconPath: AppVectors.waterCalculator, title: 'Калькулятор полива', iconWidth: 25, iconHeight: 25),
                                  PlanFeatureItem(iconPath: AppVectors.luxMeter, title: 'Люксометр', iconWidth: 25, iconHeight: 25),
                                  PlanFeatureItem(iconPath: AppVectors.bookOpen, title: 'Книги о растениях', iconWidth: 25, iconHeight: 25, iconColor: AppColors.buttonPrimary),
                                  PlanFeatureItem(iconPath: AppVectors.id, title: 'Идентификация 360', iconWidth: 25, iconHeight: 25),
                                  PlanFeatureItem(iconPath: AppVectors.butterfly, title: 'Идентификация насекомых', iconWidth: 25, iconHeight: 25),
                                  PlanFeatureItem(iconPath: AppVectors.bird, title: 'Идентификация птиц', iconWidth: 25, iconHeight: 25),
                                ],
                              ));
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 32),
                      Text('Общие настройки', style: TextStyle(fontSize: AppSizes.fontSizeBg, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 15),
                      SettingsSection(
                        context: context,
                        options: [
                          SettingsOptionModel(
                            iconPath: AppVectors.language,
                            title: 'Установите язык',
                            onTap: () {
                              Get.to(() => const SelectLanguageScreen());
                            },
                          ),
                          SettingsOptionModel(
                            iconPath: AppVectors.themes,
                            title: 'Темы приложения',
                            onTap: () {
                              Get.to(() => const ThemesScreen());
                            },
                          ),
                          SettingsOptionModel(
                            iconPath: AppVectors.notification,
                            title: 'Уведомление об уходе',
                            onTap: _openCareNotificationSettings,
                          ),
                          SettingsOptionModel(
                            iconPath: AppVectors.unlock,
                            title: 'Разрешить доступ',
                            onTap: () {
                              if (defaultTargetPlatform == TargetPlatform.android) {
                                final intent = AndroidIntent(action: 'android.settings.APPLICATION_DETAILS_SETTINGS', data: 'package:com.inputstudios.lumi_home');
                                intent.launch();
                              } else if (defaultTargetPlatform == TargetPlatform.iOS) {
                                AppSettings.openAppSettings();
                              }
                            },
                          ),
                          SettingsOptionModel(
                            iconPath: AppVectors.image,
                            title: 'Автосохранение фото в альбом',
                            hasSwitch: true,
                            switchValue: isAutoSaveEnabled,
                            onSwitchChanged: (value) {
                              setState(() {
                                isAutoSaveEnabled = value;
                              });
                            },
                            onTap: () {
                              setState(() {
                                isAutoSaveEnabled = !isAutoSaveEnabled;
                              });
                            },
                          ),
                          SettingsOptionModel(
                            iconPath: AppVectors.clear,
                            title: 'Очистить кэш',
                            trailingText: cacheSize,
                            showArrow: false,
                            onTap: () async {
                              final confirm = await showConfirmClearCashDialog(context);

                              if (confirm == true) {
                                await APIs.clearCache();
                                setState(() {
                                  cacheSize = '0B';
                                });
                              }
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 32),
                      Text('Помощь', style: TextStyle(fontSize: AppSizes.fontSizeBg, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 14),
                      SettingsSection(
                        context: context,
                        options: [
                          SettingsOptionModel(
                            iconPath: AppVectors.like,
                            title: 'Поощряйте нас',
                            onTap: () async {
                              const packageName = 'com.inputstudios.lumi_home';
                              final url = Uri.parse('https://play.google.com/store/apps/details?id=$packageName');

                              if (await canLaunchUrl(url)) {
                                await launchUrl(url, mode: LaunchMode.externalApplication);
                              } else {
                                log('Не удалось открыть Google Play: $url');
                              }
                            },
                          ),
                          SettingsOptionModel(
                            iconPath: AppVectors.help,
                            title: 'Помощь',
                            onTap: () {
                              Get.to(() => const HelpCenterScreen());
                            },
                          ),
                          SettingsOptionModel(
                            iconPath: AppVectors.message, title: 'Свяжитесь с нами',
                            onTap: () {
                              Get.to(() => const SupportScreen());
                            },
                          ),
                          SettingsOptionModel(iconPath: AppVectors.camera, title: 'Советы по фото', onTap: () {
                            Get.to(() => const PhotographyTipsScreen());
                          }),
                        ],
                      ),
                      const SizedBox(height: 32),
                      Text('Аккаунт', style: TextStyle(fontSize: AppSizes.fontSizeBg, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 14),
                      SettingsSection(
                        context: context,
                        options: [
                          SettingsOptionModel(iconPath: AppVectors.user, title: ' Профиль',
                            onTap: () {
                              final userId = userController.user.value.id;

                              if (userId.isEmpty) {
                                Get.snackbar('Ошибка', 'Не удалось определить пользователя');
                                return;
                              }

                              Get.to(() => UserProfileScreen(userId: userId));
                            },
                          ),
                          SettingsOptionModel(iconPath: AppVectors.deleteUser, title: ' Удалить аккаунт', onTap: () {
                            Get.to(() => const DeleteAccountScreen());
                          }),
                          SettingsOptionModel(
                            iconPath: AppVectors.entry,
                            title: 'Выйти из аккаунта',
                            onTap: () async {
                              final confirmed = await LogoutDialog.showLogoutDialog(
                                context,
                                onConfirm: () async {
                                  await APIs.signOut();
                                  await DBHelper.clearUser();

                                  Get.find<UserController>().logout();
                                },
                              );

                              if (!confirmed || !context.mounted) return;

                              Get.offAllNamed(Routes.signIn);
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 32),
                      Text('Информация', style: TextStyle(fontSize: AppSizes.fontSizeBg, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 14),
                      SettingsSection(
                        context: context,
                        options: [
                          SettingsOptionModel(iconPath: AppVectors.policy, title: 'Политика конфиденциальности', onTap: () {}),
                          SettingsOptionModel(iconPath: AppVectors.document, title: 'Условия использования', onTap: () {}),
                        ],
                      ),
                      const SizedBox(height: 32),
                      Text('О приложении', style: TextStyle(fontSize: AppSizes.fontSizeBg, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 14),
                      SettingsSection(
                        context: context,
                        options: [
                          SettingsOptionModel(
                            iconPath: AppVectors.info,
                            title: 'Информация о приложении',
                            onTap: () {
                              Get.to(() => const InfoAppScreen());
                            },
                          ),
                          SettingsOptionModel(
                            iconPath: AppVectors.star,
                            title: 'Оцените приложение',
                            onTap: () async {
                              const packageName = 'com.inputstudios.lumi_home';
                              final url = Uri.parse('https://play.google.com/store/apps/details?id=$packageName');

                              if (await canLaunchUrl(url)) {
                                await launchUrl(url, mode: LaunchMode.externalApplication);
                              } else {
                                log('Не удалось открыть Google Play: $url');
                              }
                            },
                          ),
                          SettingsOptionModel(
                            iconPath: AppVectors.arrowForward,
                            title: 'Рекомендовать друзьям',
                            onTap: () {
                              if (defaultTargetPlatform == TargetPlatform.android) {
                                final intent = AndroidIntent(
                                  action: 'android.intent.action.SEND',
                                  type: 'text/plain',
                                  arguments: <String, dynamic>{
                                    'android.intent.extra.TEXT': 'Попробуй это приложение LumiHome: https://play.google.com/store/apps/details?id=com.inputstudios.lumi_home',
                                  },
                                );
                                intent.launch();
                              } else if (defaultTargetPlatform == TargetPlatform.iOS) {
                                SharePlus.instance.share(ShareParams(text: 'Попробуй это приложение LumiHome: https://apps.apple.com/app/idYOUR_APP_ID'));
                              }
                            },
                          ),
                        ],
                      ),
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
}
