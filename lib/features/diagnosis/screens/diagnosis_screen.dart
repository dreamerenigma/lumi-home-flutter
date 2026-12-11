import 'package:flutter_svg/svg.dart';
import 'package:get/get_utils/src/extensions/context_extensions.dart';
import 'package:lumi_home/common/widgets/overlays/bottom_blur_overlay.dart';
import 'package:lumi_home/core/enum/recognize_mode_type.dart';
import 'package:lumi_home/data/mock_plants_data.dart';
import 'package:lumi_home/data/mock_user_plants_data.dart';
import 'package:lumi_home/features/diagnosis/screens/history_diagnosis_screen.dart';
import 'package:lumi_home/features/diagnosis/screens/lux_meter_screen.dart';
import 'package:lumi_home/features/diagnosis/screens/plant_support_screen.dart';
import 'package:lumi_home/features/diagnosis/widgets/buttons/diagnosis_button.dart';
import 'package:lumi_home/features/diagnosis/widgets/cards/care_tool_card.dart';
import 'package:lumi_home/features/diagnosis/widgets/dialogs/calculator_water_bottom_sheet_dialog.dart';
import 'package:lumi_home/features/home/screens/recognize_screen.dart';
import 'package:lumi_home/features/home/widgets/cards/plants_card.dart';
import 'package:lumi_home/features/personalization/widgets/dialogs/tools_bottom_dialog.dart';
import 'package:lumi_home/features/plants/models/user_plant_model.dart';
import 'package:lumi_home/features/utils/widgets/dividers/logo_divider.dart';
import 'package:lumi_home/features/utils/widgets/scrolls/no_glow_scroll_behavior.dart';
import 'package:lumi_home/utils/constants/app_colors.dart';
import 'package:lumi_home/utils/constants/app_images.dart';
import 'package:lumi_home/utils/constants/app_sizes.dart';
import 'package:lumi_home/utils/constants/app_vectors.dart';
import 'package:material_ui/material_ui.dart';

class DiagnosisScreen extends StatefulWidget {
  const DiagnosisScreen({super.key});

  @override
  State<DiagnosisScreen> createState() => _DiagnosisScreenState();
}

class _DiagnosisScreenState extends State<DiagnosisScreen> {
  final List<UserPlantModel> userPlants = mockUserPlants;
  bool _isPressed = false;

  void _setPressed(bool value) {
    if (_isPressed != value) {
      setState(() => _isPressed = value);
    }
  }

  void _openDiagnosis() {
    Navigator.push(context, MaterialPageRoute(builder: (context) => const RecognizeScreen(mode: RecognizeModeType.diagnosis)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 20, right: 20, top: 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Диагноз', style: TextStyle(fontSize: AppSizes.fontSizeMg, fontWeight: FontWeight.w600)),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Material(
                            color: AppColors.transparent,
                            child: Ink(
                              decoration: BoxDecoration(borderRadius: BorderRadius.circular(12)),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(25),
                                hoverColor: context.isDarkMode ? AppColors.softNight : AppColors.grey,
                                splashColor: context.isDarkMode ? AppColors.softNight : AppColors.grey,
                                highlightColor: context.isDarkMode ? AppColors.softNight : AppColors.grey,
                                onTap: () {
                                  Navigator.push(context, MaterialPageRoute(builder: (context) => const PlantSupportScreen()));
                                },
                                child: Padding(
                                  padding: const EdgeInsets.all(8),
                                  child: SvgPicture.asset(AppVectors.supportChat, width: 25, height: 25, colorFilter: ColorFilter.mode(context.isDarkMode ? AppColors.white : AppColors.black, BlendMode.srcIn)),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Material(
                            color: AppColors.transparent,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(25),
                              hoverColor: context.isDarkMode ? AppColors.softNight : AppColors.grey,
                              splashColor: context.isDarkMode ? AppColors.softNight : AppColors.grey,
                              highlightColor: context.isDarkMode ? AppColors.softNight : AppColors.grey,
                              onTap: () {
                                Navigator.push(context, MaterialPageRoute(builder: (_) => HistoryDiagnosisScreen(
                                  onAutomaticDiagnosis: () {
                                    Navigator.push(context, MaterialPageRoute(builder: (_) => const RecognizeScreen(mode: RecognizeModeType.diagnosis)));
                                  },
                                )));
                              },
                              child: Padding(
                                padding: const EdgeInsets.all(8),
                                child: SvgPicture.asset(AppVectors.time, width: 28, height: 28, colorFilter: ColorFilter.mode(context.isDarkMode ? AppColors.white : AppColors.black, BlendMode.srcIn)),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ScrollConfiguration(
                    behavior: NoGlowScrollBehavior(),
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: Column(
                              children: [
                                GestureDetector(
                                  onTapDown: (_) => _setPressed(true),
                                  onTapUp: (_) => _setPressed(false),
                                  onTapCancel: () => _setPressed(false),
                                  onTap: _openDiagnosis,
                                  child: AnimatedScale(
                                    scale: _isPressed ? 0.96 : 1.0,
                                    duration: const Duration(milliseconds: 150),
                                    curve: Curves.easeOut,
                                    child: Container(
                                      width: double.infinity,
                                      decoration: BoxDecoration(color: context.isDarkMode ? AppColors.greenCardDark : AppColors.white, borderRadius: BorderRadius.circular(14)),
                                      child: Column(
                                        children: [
                                          ClipRRect(
                                            borderRadius: const BorderRadius.only(topLeft: Radius.circular(16), topRight: Radius.circular(16)),
                                            child: SizedBox(
                                              width: double.infinity,
                                              height: 280,
                                              child: Stack(
                                                children: [
                                                  Positioned.fill(
                                                    child: ShaderMask(
                                                      blendMode: BlendMode.dstIn,
                                                      shaderCallback: (bounds) {
                                                        return const RadialGradient(center: Alignment.center, radius: 0.85, colors: [AppColors.black, AppColors.transparent], stops: [0.55, 1.0]).createShader(bounds);
                                                      },
                                                      child: Image.asset(AppImages.diagnosis, width: double.infinity, height: double.infinity, fit: BoxFit.cover),
                                                    ),
                                                  ),
                                                  Positioned.fill(
                                                    child: DecoratedBox(
                                                      decoration: BoxDecoration(
                                                        gradient: LinearGradient(
                                                          begin: Alignment.topCenter,
                                                          end: Alignment.bottomCenter,
                                                          colors: [AppColors.transparent, AppColors.transparent, context.isDarkMode ? AppColors.greenCardDark : AppColors.white],
                                                          stops: const [0.45, 0.65, 1.0],
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                  Positioned(top: 10, right: 25, child: _buildDiagnosisIcon(AppVectors.medkit, AppColors.warning)),
                                                  Positioned(top: 85, right: 10, child: _buildDiagnosisIcon(AppVectors.bug, AppColors.blueGreen)),
                                                  Positioned(top: 145, right: 60, child: _buildDiagnosisIcon(AppVectors.water, AppColors.blue)),
                                                ],
                                              ),
                                            ),
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.symmetric(horizontal: 20),
                                            child: Text(
                                              'Мгновенная проверка здоровья, диагностика и лечение',
                                              textAlign: TextAlign.center,
                                              style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w400),
                                            ),
                                          ),
                                          const SizedBox(height: 15),
                                          Padding(
                                            padding: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
                                            child: DiagnosisButton(
                                              title: 'Автоматическая диагностика',
                                              onPressed: () {
                                                Navigator.push(context, MaterialPageRoute(builder: (context) => const RecognizeScreen(mode: RecognizeModeType.diagnosis)));
                                              },
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 25),
                                _buildDashboardSection(context, title: 'Проблемы растений', child: PlantsCard(userPlants: userPlants, allPlants: mockPlants)),
                                const SizedBox(height: 25),
                                _buildDashboardSection(context, title: 'Проблемы растений по частям', showSearch: false, child: PlantsCard(userPlants: userPlants, allPlants: mockPlants)),
                                const SizedBox(height: 25),
                                _buildCareToolsSection(context),
                              ],
                            ),
                          ),
                          const SizedBox(height: 25),
                          const LogoDivider(),
                          const SizedBox(height: 80),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const BottomBlurOverlay(),
          ],
        ),
      ),
    );
  }

  Widget _buildDiagnosisIcon(String icon, Color iconColor) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(shape: BoxShape.circle, color: AppColors.transparent, border: Border.all(color: AppColors.darkerGrey, width: 2)),
      alignment: Alignment.center,
      child: SvgPicture.asset(icon, width: 30, height: 30, colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn)),
    );
  }

  Widget _buildDashboardSection(BuildContext context, {required String title, required Widget child, bool showSearch = true}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: Text(title, style: TextStyle(fontSize: AppSizes.fontSizeXl, fontWeight: FontWeight.w600))),
            if (showSearch) ...[
              const SizedBox(width: 8),
              GestureDetector(
                child: Icon(Icons.search_rounded, size: 28, color: AppColors.buttonDisabled),
                onTap: () {
                  showToolsBottomDialog(context);
                },
              ),
            ],
          ],
        ),
        const SizedBox(height: 15),
        child,
      ],
    );
  }

  Widget _buildCareToolsSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text('Инструменты ухода', style: TextStyle(fontSize: AppSizes.fontSizeXl, fontWeight: FontWeight.w600))),
            GestureDetector(
              onTap: () {
                showToolsBottomDialog(context);
              },
              child: Icon(Icons.more_horiz, size: 28, color: AppColors.buttonDisabled),
            ),
          ],
        ),
        const SizedBox(height: 14),
        CareToolCard(
          icon: AppVectors.waterCalculator,
          title: 'Калькулятор воды',
          description: 'Узнайте, сколько именно воды нужно вашему растению.',
          onPressed: () {
            showCalculatorWaterBottomSheetDialog(
              context,
              onTakePhoto: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => const RecognizeScreen(mode: RecognizeModeType.diagnosis)));
              },
            );
          },
        ),
        const SizedBox(height: 12),
        CareToolCard(
          icon: AppVectors.luxMeter,
          title: 'Люксометр',
          description: 'Определите наилучшее место для роста с помощью измерений света!',
          onPressed: () {
            Navigator.push(context, MaterialPageRoute(builder: (context) => const LuxMeterScreen()));
          },
        ),
        const SizedBox(height: 12),
        CareToolCard(
          icon: AppVectors.transfer,
          title: 'Проверка пересадки',
          description: 'Просто отсканируйте, чтобы узнать, пора ли пересаживать.',
          onPressed: () {},
        ),
        const SizedBox(height: 12),
        CareToolCard(
          icon: AppVectors.advisor,
          title: 'Советник по растениям',
          description: 'Получите индивидуальные рекомендации по уходу за растениями, чтобы решить любые проблемы.',
          onPressed: () {
            Navigator.push(context, MaterialPageRoute(builder: (context) => const PlantSupportScreen()));
          },
        ),
      ],
    );
  }
}
