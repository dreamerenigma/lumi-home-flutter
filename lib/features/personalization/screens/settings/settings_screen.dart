import 'dart:developer';
import 'package:android_intent_plus/android_intent.dart';
import 'package:app_settings/app_settings.dart';
import 'package:flutter/foundation.dart';
import 'package:lumi_home/features/utils/widgets/scrolls/no_glow_scroll_behavior.dart';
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
  String cacheSize = '751K';
  bool isAutoSaveEnabled = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 8, right: 16, top: 40),
            child: Row(
              children: [
                Material(
                  type: MaterialType.circle,
                  color: AppColors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(30),
                    splashColor: context.isDarkMode ? AppColors.softNight : AppColors.grey,
                    highlightColor: context.isDarkMode ? AppColors.softNight : AppColors.grey,
                    onTap: () => Navigator.pop(context),
                    child: Padding(padding: const EdgeInsets.all(8), child: Icon(Icons.arrow_back_ios_new_rounded, size: 24)),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Center(
                    child: Text('Настройки', style: TextStyle(color: context.isDarkMode ? AppColors.white : AppColors.black, fontSize: AppSizes.fontSizeLg, fontWeight: FontWeight.w500)),
                  ),
                ),
                const SizedBox(width: 44),
              ],
            ),
          ),
          SizedBox(height: 16),
          Expanded(
            child: ScrollConfiguration(
              behavior: NoGlowScrollBehavior(),
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 16),
                    Text('Членство', style: TextStyle(fontSize: AppSizes.fontSizeBg, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 14),
                    SettingsSection(
                      context: context,
                      options: [
                        SettingsOption(iconPath: AppVectors.premium, title: 'Моя премиальная услуга', subtitle: 'Статус членства: Premium', onTap: () {}),
                        SettingsOption(
                          iconPath: AppVectors.plan,
                          title: 'Управление Планом',
                          onTap: () {
                            Get.to(() => const PlanManagementScreen());
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),
                    Text('Общие настройки', style: TextStyle(fontSize: AppSizes.fontSizeBg, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 14),
                    SettingsSection(
                      context: context,
                      options: [
                        SettingsOption(
                          iconPath: AppVectors.language,
                          title: 'Установите язык',
                          onTap: () {
                            Get.to(() => const SelectLanguageScreen());
                          },
                        ),
                        SettingsOption(
                          iconPath: AppVectors.notification,
                          title: 'Уведомление об уходе',
                          onTap: () {},
                        ),
                        SettingsOption(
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
                        SettingsOption(
                          iconPath: AppVectors.image,
                          title: 'Авосохранение фото в альбом',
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
                        SettingsOption(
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
                      SettingsOption(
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
                        SettingsOption(
                          iconPath: AppVectors.help,
                          title: 'Помощь',
                          onTap: () {
                            Get.to(() => const HelpCenterScreen());
                          },
                        ),
                        SettingsOption(
                          iconPath: AppVectors.message, title: 'Свяжитесь с нами',
                          onTap: () {
                            Get.to(() => const SupportScreen());
                          },
                        ),
                        SettingsOption(iconPath: AppVectors.camera, title: 'Советы по фото', onTap: () {}),
                      ],
                    ),
                    const SizedBox(height: 32),
                    Text('Счет', style: TextStyle(fontSize: AppSizes.fontSizeBg, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 14),
                    SettingsSection(
                      context: context,
                      options: [
                        SettingsOption(iconPath: AppVectors.entry, title: 'Вход / Регистрация', onTap: () {}),
                      ],
                    ),
                    const SizedBox(height: 32),
                    Text('Информация', style: TextStyle(fontSize: AppSizes.fontSizeBg, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 14),
                    SettingsSection(
                      context: context,
                      options: [
                        SettingsOption(iconPath: AppVectors.policy, title: 'Политика конфиденциальности', onTap: () {}),
                        SettingsOption(iconPath: AppVectors.document, title: 'Условия использования', onTap: () {}),
                      ],
                    ),
                    const SizedBox(height: 32),
                    Text('О приложении', style: TextStyle(fontSize: AppSizes.fontSizeBg, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 14),
                    SettingsSection(
                      context: context,
                      options: [
                        SettingsOption(
                          iconPath: AppVectors.info,
                          title: 'Информация о приложении',
                          onTap: () {
                            Get.to(() => const InfoAppScreen());
                          },
                        ),
                        SettingsOption(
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
                        SettingsOption(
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
    );
  }
}
