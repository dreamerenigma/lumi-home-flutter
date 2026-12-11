import 'package:get/get_utils/src/extensions/context_extensions.dart';
import 'package:lumi_home/common/widgets/animations/scale_on_tap.dart';
import 'package:lumi_home/common/widgets/buttons/custom_radio_button.dart';
import 'package:lumi_home/common/widgets/dividers/custom_divider.dart';
import 'package:lumi_home/common/widgets/headers/app_screen_header.dart';
import 'package:lumi_home/utils/constants/app_colors.dart';
import 'package:lumi_home/utils/constants/app_sizes.dart';
import 'package:material_ui/material_ui.dart';

class DeleteAccountScreen extends StatefulWidget {
  const DeleteAccountScreen({super.key});

  @override
  State<DeleteAccountScreen> createState() => _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends State<DeleteAccountScreen> {
  String? confirmationValue;

  Future<void> deleteAccount() async {}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            AppScreenHeader(title: 'Удалить аккаунт'),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 25),
                  _buildWarningCard(context),
                  const Spacer(),
                  CustomDivider(indent: 0, endIndent: 0, left: 0, right: 0, top: 0, bottom: 0, color: AppColors.lightSoftNight),
                  const SizedBox(height: 15),
                  _buildActions(context),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWarningCard(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: context.isDarkMode ? AppColors.greenCardDark : AppColors.grey, borderRadius: BorderRadius.circular(12)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Вы уверены, что хотите удалить свою учетную запись LumiHome?',
              style: TextStyle(color: context.isDarkMode ? AppColors.white : AppColors.black, fontSize: AppSizes.fontSizeLg, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 16),
            CustomDivider(indent: 0, endIndent: 0, left: 0, right: 0, top: 0, bottom: 0, color: AppColors.dividerGreenDark),
            const SizedBox(height: 16),
            Text(
              'Если вы решите удалить свою учётную запись, все ваши данные будут удалены без возможности восстановления. Вы уверены, что хотите удалить аккаунт?',
              style: TextStyle(color: context.isDarkMode ? AppColors.grey : AppColors.darkGrey, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400, height: 1.5),
            ),
            const SizedBox(height: 35),
            _buildConfirmation(context),
          ],
        ),
      ),
    );
  }

  Widget _buildConfirmation(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CustomRadioButton(
          title: '',
          imagePath: '',
          value: 'yes',
          radioSize: 24,
          radioIndicatorSize: 22,
          radioDotSize: 13,
          radioSelectedColor: AppColors.greenColorDark,
          groupValue: confirmationValue,
          radioOnly: true,
          onChanged: (value) {
            setState(() {
              confirmationValue = confirmationValue == value ? null : value;
            });
          },
        ),
        const SizedBox(width: 12),
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            setState(() {
              confirmationValue =
              confirmationValue == 'yes' ? null : 'yes';
            });
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Text('Да, я знаю', style: TextStyle(color: context.isDarkMode ? AppColors.white : AppColors.black, fontSize: 17, fontWeight: FontWeight.w400)),
          ),
        ),
      ],
    );
  }

  Widget _buildActions(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          ScaleOnTap(
            onTap: () => Navigator.pop(context),
            child: SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: context.isDarkMode ? AppColors.greenColorDark : AppColors.grey,
                  foregroundColor: context.isDarkMode ? AppColors.white : AppColors.black,
                  elevation: 0,
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(35)),
                  side: BorderSide.none,
                ),
                child: Text('Отмена', style: TextStyle(fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w500)),
              ),
            ),
          ),
          const SizedBox(height: 12),
          ScaleOnTap(
            onTap: confirmationValue == 'yes' ? () => deleteAccount() : () {},
            child: SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton(
                onPressed: confirmationValue == 'yes' ? deleteAccount : null,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.buttonRed,
                  side: BorderSide(color: confirmationValue == 'yes' ? AppColors.buttonRed : AppColors.lightSoftNight, width: 1),
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(35)),
                ),
                child: Text(
                  'Удалить',
                  style: TextStyle(color: confirmationValue == 'yes' ? AppColors.buttonRed : AppColors.lightSoftNight, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w500),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
