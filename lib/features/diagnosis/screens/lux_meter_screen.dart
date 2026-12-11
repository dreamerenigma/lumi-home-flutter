import 'dart:async';
import 'dart:developer' show log;
import 'package:flutter_svg/svg.dart';
import 'package:lumi_home/common/widgets/animations/scale_on_tap.dart';
import 'package:lumi_home/core/enum/lux_unit_type.dart';
import 'package:lumi_home/features/diagnosis/screens/lux_meter_guide_screen.dart';
import 'package:lumi_home/features/diagnosis/services/lux_meter_service.dart';
import 'package:lumi_home/features/diagnosis/widgets/painters/lux_meter_painter.dart';
import 'package:lumi_home/features/personalization/widgets/dialogs/tools_bottom_dialog.dart';
import 'package:lumi_home/features/utils/widgets/scrolls/no_glow_scroll_behavior.dart';
import 'package:lumi_home/utils/constants/app_colors.dart';
import 'package:lumi_home/utils/constants/app_sizes.dart';
import 'package:lumi_home/utils/constants/app_vectors.dart';
import 'package:material_ui/material_ui.dart';

class LuxMeterScreen extends StatefulWidget {
  const LuxMeterScreen({super.key});

  @override
  State<LuxMeterScreen> createState() => _LuxMeterScreenState();
}

class _LuxMeterScreenState extends State<LuxMeterScreen> {
  late final LuxMeterService luxMeterService;
  StreamSubscription<double>? luxSubscription;
  LuxUnitType _selectedUnit = LuxUnitType.lux;
  double _luxValue = 200;

  double get _displayValue {
    if (_selectedUnit == LuxUnitType.fc) {
      return _luxValue / 10.764;
    }

    return _luxValue;
  }

  String get _formattedValue {
    return _displayValue.round().toString();
  }

  String get _lightLevel {
    if (_luxValue < 1500) {
      return 'Недостаток света для растений';
    }

    if (_luxValue <= 6000) {
      return 'Частичное солнце';
    }

    return 'Полное солнце';
  }

  @override
  void initState() {
    super.initState();
    luxMeterService = LuxMeterService();
    luxSubscription = luxMeterService.luxStream.listen(
      _updateLuxValue,
      onError: (error) {
        log('Lux measurement error: $error');
      },
    );

    _startLuxMeasurement();
  }

  @override
  void dispose() {
    luxSubscription?.cancel();
    luxMeterService.dispose();
    super.dispose();
  }

  void _selectUnit(LuxUnitType unit) {
    setState(() {
      _selectedUnit = unit;
    });
  }

  void _updateLuxValue(double value) {
    if (!mounted) return;

    setState(() {
      _luxValue = value.clamp(0.0, 50000.0);
    });
  }

  Future<void> _startLuxMeasurement() async {
    try {
      final isAvailable = await luxMeterService.start();

      if (!mounted) return;

      if (!isAvailable) {
        log('Light sensor is unavailable');
      }
    } catch (error) {
      log('Failed to start lux measurement: $error');
    }
  }

  void _showMeasurementInfo() {}

  void _resetMeasurement() {
    setState(() {
      _luxValue = 0;
    });
  }

  void _openGuide() {
    Navigator.push(context, MaterialPageRoute(builder: (context) => const LuxMeterGuideScreen()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const SizedBox(height: 15),
            Expanded(
              child: ScrollConfiguration(
                behavior: NoGlowScrollBehavior(),
                child: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildInfoCard(),
                        const SizedBox(height: 35),
                        _buildLuxMeter(),
                        const SizedBox(height: 40),
                        _buildMeasurementInfo(),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            _buildBottomActions(),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close_rounded, size: 25)),
          IconButton(onPressed: () => showToolsBottomDialog(context), icon: const Icon(Icons.more_vert, size: 25)),
        ],
      ),
    );
  }

  Widget _buildInfoCard() {
    return Container(
      decoration: BoxDecoration(color: AppColors.success.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(8)),
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(padding: const EdgeInsets.only(top: 2), child: SvgPicture.asset(AppVectors.lampBulb, width: 17, height: 17)),
          const SizedBox(width: 8),
          const Expanded(
            child: Text('Для более точного измерения направьте фронтальную камеру на свет.', style: TextStyle(color: AppColors.white, fontSize: 15, fontWeight: FontWeight.w400, height: 1.5)),
          ),
        ],
      ),
    );
  }

  Widget _buildLuxMeter() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          children: [
            SizedBox(
              height: 190,
              width: double.infinity,
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(end: _luxValue.clamp(0.0, 50000.0)),
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOutCubic,
                builder: (context, animatedValue, child) {
                  return CustomPaint(painter: LuxMeterPainter(value: animatedValue, maxValue: 50000), child: child);
                },
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    _buildUnitSelector(),
                    const SizedBox(height: 12),
                    Text(_formattedValue, style: const TextStyle(fontSize: 42, fontWeight: FontWeight.w600, color: AppColors.white)),
                    const SizedBox(height: 4),
                    Text(
                      _selectedUnit == LuxUnitType.lux ? 'LUX' : 'FC',
                      style: TextStyle(color: AppColors.white.withValues(alpha: 0.6), fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w400),
                    ),
                    const SizedBox(height: 4),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUnitSelector() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
      decoration: BoxDecoration(color: AppColors.greenCardDark, borderRadius: BorderRadius.circular(30)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildUnitButton(title: 'lux', unit: LuxUnitType.lux),
          _buildUnitButton(title: 'FC', unit: LuxUnitType.fc),
        ],
      ),
    );
  }

  Widget _buildUnitButton({required String title, required LuxUnitType unit}) {
    final isSelected = _selectedUnit == unit;

    return GestureDetector(
      onTap: () => _selectUnit(unit),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
        decoration: BoxDecoration(color: isSelected ? AppColors.deepNight : AppColors.transparent, borderRadius: BorderRadius.circular(30)),
        child: Text(title, style: TextStyle(color: AppColors.grey, fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w400)),
      ),
    );
  }

  Widget _buildMeasurementInfo() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      decoration: BoxDecoration(color: AppColors.greenCardDark, borderRadius: BorderRadius.circular(12)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Результат измерения', style: TextStyle(color: AppColors.steelGrey, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400)),
              const SizedBox(width: 6),
              GestureDetector(
                onTap: _showMeasurementInfo,
                child: SvgPicture.asset(AppVectors.info, width: 18, height: 18, colorFilter: ColorFilter.mode(AppColors.steelGrey, BlendMode.srcIn)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildLightLevel(),
        ],
      ),
    );
  }

  Widget _buildLightLevel() {
    return Center(
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        child: Text(
          _lightLevel,
          key: ValueKey(_lightLevel),
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeXl, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  Widget _buildBottomActions() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ScaleOnTap(
            onTap: _resetMeasurement,
            child: SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton(
                onPressed: _resetMeasurement,
                style: OutlinedButton.styleFrom(
                  backgroundColor: AppColors.transparent,
                  foregroundColor: AppColors.transparent,
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  side: BorderSide(color: AppColors.greenColorDark, width: 1),
                  splashFactory: NoSplash.splashFactory,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(35)),
                ),
                child: Text('Сбросить', style: TextStyle(color: AppColors.greenColorDark, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400)),
              ),
            ),
          ),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: _openGuide,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text('Как пользоваться Светодальномером?', style: TextStyle(color: AppColors.greenColorDark, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400)),
            ),
          ),
        ],
      ),
    );
  }
}
