import 'package:lumi_home/features/utils/widgets/buttons/custom_radio_button.dart';
import 'package:material_ui/material_ui.dart';
import 'package:lumi_home/features/utils/widgets/dividers/custom_divider.dart';
import 'package:lumi_home/utils/constants/app_colors.dart';
import 'package:lumi_home/utils/constants/app_sizes.dart';

Future<void> showReminderBottomSheet({required BuildContext context, required ValueChanged<DateTime> onConfirm}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: false,
    backgroundColor: AppColors.transparent,
    builder: (context) {
      return ReminderBottomSheet(onConfirm: onConfirm);
    },
  );
}

class ReminderBottomSheet extends StatefulWidget {
  final ValueChanged<DateTime> onConfirm;

  const ReminderBottomSheet({
    super.key,
    required this.onConfirm,
  });

  @override
  State<ReminderBottomSheet> createState() => _ReminderBottomSheetState();
}

class _ReminderBottomSheetState extends State<ReminderBottomSheet> {
  int selectedOption = 0;
  DateTime? customDate;

  final List<Map<String, dynamic>> options = [
    {'title': 'Напоминть через 1 день', 'duration': const Duration(days: 1)},
    {'title': 'Напоминть через 3 дня', 'duration': const Duration(days: 3)},
    {'title': 'Напоминть через неделю', 'duration': const Duration(days: 7)},
  ];

  DateTime get selectedDate {
    if (selectedOption == 3 && customDate != null) {
      return customDate!;
    }

    return DateTime.now().add(options[selectedOption]['duration'] as Duration);
  }

  Future<void> _selectCustomDate() async {
    final now = DateTime.now();
    final date = await showDatePicker(context: context, initialDate: customDate ?? now.add(const Duration(days: 1)), firstDate: DateTime(now.year, now.month, now.day), lastDate: DateTime(now.year + 5));

    if (date != null) {
      setState(() {
        selectedOption = 3;
        customDate = date;
      });
    }
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');

    return '$day.$month.${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(top: 24, bottom: MediaQuery.of(context).viewInsets.bottom + 20),
      decoration: const BoxDecoration(color: AppColors.nightGrey, borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 32,
              child: Row(
                children: [
                  const SizedBox(width: 32),
                  Expanded(
                    child: Center(
                      child: Text(
                        'Отложить напоминание',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeLg, fontWeight: FontWeight.w500),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 32,
                    child: GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Padding(
                        padding: const EdgeInsets.only(right: 20),
                        child: const Align(alignment: Alignment.centerRight, child: Icon(Icons.close_rounded, size: 25, color: AppColors.darkGrey)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            CustomDivider(indent: 0, endIndent: 0, left: 0, right: 0, top: 5, bottom: 10, color: AppColors.lightSoftNight),
            const SizedBox(height: 10),
            ...List.generate(options.length, (index) {
              return _buildOption(
                title: options[index]['title'] as String,
                isSelected: selectedOption == index,
                onTap: () {
                  setState(() {
                    selectedOption = index;
                  });
                },
              );
            }),
            _buildOption(
              title: customDate != null ? 'Выбранная дата: ${_formatDate(customDate!)}' : 'Выбрать дату',
              isSelected: selectedOption == 3,
              onTap: _selectCustomDate,
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () {
                    widget.onConfirm(selectedDate);
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.greenColorDark,
                    foregroundColor: AppColors.black,
                    elevation: 0,
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(35)),
                    side: BorderSide.none,
                  ),
                  child: Text('Готово', style: TextStyle(fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w500)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOption({required String title, required bool isSelected, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(left: 16, right: 16, bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(color: isSelected ? AppColors.youngNight : AppColors.transparent, borderRadius: BorderRadius.circular(12)),
        child: Row(
          children: [
            Expanded(child: Text(title, style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400))),
            CustomRadioButton(
              title: '',
              imagePath: '',
              value: title,
              groupValue: isSelected ? title : null,
              onChanged: (_) => onTap(),
              radioOnly: true,
              padding: EdgeInsets.zero,
            ),
          ],
        ),
      ),
    );
  }
}
