import 'package:lumi_home/common/widgets/switches/custom_switch.dart';
import 'package:lumi_home/features/personalization/models/care_notification_settings_model.dart';
import 'package:lumi_home/features/personalization/widgets/buttons/close_button_circle.dart';
import 'package:lumi_home/features/utils/widgets/scrolls/no_glow_scroll_behavior.dart';
import 'package:material_ui/material_ui.dart';
import 'package:lumi_home/utils/constants/app_colors.dart';
import 'package:lumi_home/utils/constants/app_sizes.dart';
import 'package:lumi_home/common/widgets/dividers/custom_divider.dart';

Future<CareNotificationSettingsModel?> showCareNotificationBottomSheet(
  BuildContext context, {
  TimeOfDay initialTime = const TimeOfDay(hour: 15, minute: 0),
  bool initialEnabled = true,
}) {
  return showModalBottomSheet<CareNotificationSettingsModel>(
    context: context,
    backgroundColor: AppColors.transparent,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: false,
    builder: (_) => CareNotificationBottomSheet(initialTime: initialTime, initialEnabled: initialEnabled),
  );
}

class CareNotificationBottomSheet extends StatefulWidget {
  final TimeOfDay initialTime;
  final bool initialEnabled;

  const CareNotificationBottomSheet({
    super.key,
    required this.initialTime,
    required this.initialEnabled,
  });

  @override
  State<CareNotificationBottomSheet> createState() => _CareNotificationBottomSheetState();
}

class _CareNotificationBottomSheetState extends State<CareNotificationBottomSheet> {
  late final FixedExtentScrollController hourController;
  late final FixedExtentScrollController minuteController;
  late int selectedHour;
  late int selectedMinute;
  late bool isEnabled;

  TimeOfDay get selectedTime => TimeOfDay(hour: selectedHour, minute: selectedMinute);
  String get formattedTime => '${selectedHour.toString().padLeft(2, '0')}:''${selectedMinute.toString().padLeft(2, '0')}';

  @override
  void initState() {
    super.initState();
    selectedHour = widget.initialTime.hour;
    selectedMinute = widget.initialTime.minute;
    isEnabled = widget.initialEnabled;
    hourController = FixedExtentScrollController(initialItem: selectedHour);
    minuteController = FixedExtentScrollController(initialItem: selectedMinute);
  }

  @override
  void dispose() {
    hourController.dispose();
    minuteController.dispose();
    super.dispose();
  }

  void _onDone() {
    final settings = CareNotificationSettingsModel(isEnabled: isEnabled, time: selectedTime);

    Navigator.pop(context, settings);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(color: AppColors.bottomDialogGreenDark, borderRadius: BorderRadius.circular(24)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(padding: const EdgeInsets.only(left: 20, right: 20, top: 12), child: _buildHeader()),
            const SizedBox(height: 5),
            CustomDivider(indent: 0, endIndent: 0, left: 0, right: 0, top: 10, bottom: 10, color: AppColors.dividerGreenDark),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 5),
                  _buildNotificationCard(),
                ],
              ),
            ),
            const SizedBox(height: 10),
            _buildTimePicker(),
            Padding(
              padding: const EdgeInsets.only(left: 20, right: 20, bottom: 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 15),
                  _buildDoneButton(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return SizedBox(
      height: 44,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Center(child: Text('Уведомление об уходе', textAlign: TextAlign.center, style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeLg, fontWeight: FontWeight.w600))),
          Align(alignment: Alignment.centerRight, child: CloseButtonCircle(onTap: () => Navigator.pop(context))),
        ],
      ),
    );
  }

  Widget _buildNotificationCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(color: AppColors.backgroundGreenDark, borderRadius: BorderRadius.circular(14)),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Уведомление', style: TextStyle(color: AppColors.white, fontSize: 17, fontWeight: FontWeight.w400)),
                Text(formattedTime, style: TextStyle(color: AppColors.greenColor, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400)),
              ],
            ),
          ),
          CustomSwitch(
            value: isEnabled,
            onChanged: (value) {
              setState(() => isEnabled = value);
            },
            activeColor: AppColors.greenColorDark,
            switchWidth: 44,
            switchHeight: 28,
            thumbSize: 21,
            thumbPadding: 3,
          ),
        ],
      ),
    );
  }

  Widget _buildTimePicker() {
    return SizedBox(
      height: 120,
      child: Stack(
        alignment: Alignment.center,
        children: [
          IgnorePointer(child: Center(child: Container(height: 46, decoration: BoxDecoration(color: AppColors.backgroundGreenDark.withValues(alpha: 0.5))))),
          Row(
            children: [
              Expanded(
                child: _buildPicker(
                  controller: hourController,
                  itemCount: 24,
                  selectedValue: selectedHour,
                  onSelectedItemChanged: (value) {
                    setState(() => selectedHour = value);
                  },
                ),
              ),
              SizedBox(width: 24, child: Center(child: Text(':', style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeMg, fontWeight: FontWeight.w600)))),
              Expanded(
                child: _buildPicker(
                  controller: minuteController,
                  itemCount: 60,
                  selectedValue: selectedMinute,
                  onSelectedItemChanged: (value) {
                    setState(() => selectedMinute = value);
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPicker({required FixedExtentScrollController controller, required int itemCount, required int selectedValue, required ValueChanged<int> onSelectedItemChanged}) {
    return ScrollConfiguration(
      behavior: NoGlowScrollBehavior(),
      child: ListWheelScrollView.useDelegate(
        controller: controller,
        itemExtent: 44,
        perspective: 0.003,
        diameterRatio: 1.8,
        physics: const FixedExtentScrollPhysics(),
        onSelectedItemChanged: onSelectedItemChanged,
        childDelegate: ListWheelChildBuilderDelegate(
          childCount: itemCount,
          builder: (context, index) {
            final isSelected = index == selectedValue;

            return Center(
              child: AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 150),
                curve: Curves.easeInOut,
                style: TextStyle(color: isSelected ? AppColors.white : AppColors.darkGrey, fontSize: isSelected ? 21 : 18, fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400),
                child: Text(index.toString().padLeft(2, '0')),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildDoneButton() {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton(
        onPressed: _onDone,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.greenColor,
          foregroundColor: AppColors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(35)),
          side: BorderSide.none,
        ),
        child: Text('Готово', style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w500)),
      ),
    );
  }
}
