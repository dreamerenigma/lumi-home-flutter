import 'dart:developer';
import 'package:flutter_svg/svg.dart';
import 'package:get/get_utils/src/extensions/context_extensions.dart';
import 'package:lumi_home/common/widgets/animations/scale_on_tap.dart';
import 'package:lumi_home/common/widgets/dividers/custom_divider.dart';
import 'package:lumi_home/common/widgets/headers/app_screen_header.dart';
import 'package:lumi_home/features/personalization/widgets/items/plan_feature_item.dart';
import 'package:lumi_home/features/utils/widgets/scrolls/no_glow_scroll_behavior.dart';
import 'package:lumi_home/utils/constants/app_colors.dart';
import 'package:lumi_home/utils/constants/app_sizes.dart';
import 'package:material_ui/material_ui.dart';

class PlanManagementScreen extends StatefulWidget {
  final DateTime registeredAt;
  final int identifiedPlantsCount;
  final int addedPlantsCount;
  final List<PlanFeatureItem> features;

  const PlanManagementScreen({
    super.key,
    required this.registeredAt,
    required this.identifiedPlantsCount,
    required this.addedPlantsCount,
    required this.features,
  });

  @override
  State<PlanManagementScreen> createState() => _PlanManagementScreenState();
}

class _PlanManagementScreenState extends State<PlanManagementScreen> {
  String get _registrationDate {
    const months = [
      'января',
      'февраля',
      'марта',
      'апреля',
      'мая',
      'июня',
      'июля',
      'августа',
      'сентября',
      'октября',
      'ноября',
      'декабря',
    ];

    return '${widget.registeredAt.day} ${months[widget.registeredAt.month - 1]}, ${widget.registeredAt.year}';
  }

  String get _membershipEmoji {
    final now = DateTime.now();
    final days = now.difference(widget.registeredAt).inDays;

    if (days <= 7) return '😭';
    if (days <= 30) return '😌';
    if (days <= 90) return '🙂';

    return '😄';
  }

  @override
  void initState() {
    super.initState();

    for (final item in widget.features) {
      log('${item.title}: ${item.iconWidth} x ${item.iconHeight}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            AppScreenHeader(title: 'Управление планом'),
            Expanded(
              child: ScrollConfiguration(
                behavior: NoGlowScrollBehavior(),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildMembershipCard(),
                      const SizedBox(height: 14),
                      _buildFeaturesCard(),
                    ],
                  ),
                ),
              ),
            ),
            CustomDivider(indent: 0, endIndent: 0, left: 0, right: 0, top: 10, bottom: 10, color: AppColors.dividerGreenDark),
            _buildActions(context),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildMembershipCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.dialogGreenDark, borderRadius: BorderRadius.circular(14)),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Участник с', style: TextStyle(color: AppColors.darkGrey, fontSize: 15, fontWeight: FontWeight.w400)),
                    const SizedBox(height: 3),
                    Text(_registrationDate, style: TextStyle(fontSize: AppSizes.fontSizeLg, fontWeight: FontWeight.w500)),
                  ],
                ),
              ),
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(color: AppColors.backgroundGreenDark.withValues(alpha: 0.15), shape: BoxShape.circle),
                alignment: Alignment.center,
                child: Text(_membershipEmoji, style: TextStyle(fontSize: 26, fontWeight: FontWeight.w400)),
              ),
            ],
          ),
          const SizedBox(height: 30),
          Row(
            children: [
              Expanded(child: _buildStatistic(title: 'Опознанные растения', count: widget.identifiedPlantsCount)),
              const SizedBox(width: 12),
              Expanded(child: _buildStatistic(title: 'Добавленные растения', count: widget.addedPlantsCount)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatistic({required String title, required int count}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 130),
          child: Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: AppColors.grey, fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w400, height: 1.3),
          ),
        ),
        const SizedBox(height: 6),
        Text(count.toString(), style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeBg, fontWeight: FontWeight.w500)),
      ],
    );
  }

  Widget _buildFeaturesCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.greenCardDark, borderRadius: BorderRadius.circular(14)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Максимально повысьте ценность свего членства с помощью этих неиспользованных преимуществ, которые только и ждут, чтобы их открыли.',
            style: TextStyle(color: AppColors.buttonDisabled, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400, height: 1.4),
          ),
          const SizedBox(height: 30),
          ...widget.features.asMap().entries.map((entry) {
            return Padding(padding: EdgeInsets.only(bottom: entry.key == widget.features.length - 1 ? 0 : 22), child: _buildFeatureItem(entry.value));
          }),
        ],
      ),
    );
  }

  Widget _buildFeatureItem(PlanFeatureItem item) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: 28,
          height: 28,
          child: SvgPicture.asset(item.iconPath, width: item.iconWidth, height: item.iconHeight, colorFilter: item.iconColor != null ? ColorFilter.mode(item.iconColor!, BlendMode.srcIn) : null),
        ),
        const SizedBox(width: 14),
        Expanded(child: Text(item.title, style: TextStyle(color: AppColors.white, fontSize: 17, fontWeight: FontWeight.w400))),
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
                child: Text('Подключить план', style: TextStyle(fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w500)),
              ),
            ),
          ),
          const SizedBox(height: 12),
          ScaleOnTap(
            onTap: () {},
            child: SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton(
                onPressed: () {},
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.greenColorDark.withValues(alpha: 0.4),
                  side: BorderSide(color: AppColors.greenColorDark, width: 1),
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(35)),
                ),
                child: Text(
                  'Для отмены перейдите в Google Play',
                  style: TextStyle(color: AppColors.greenColorDark, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w500),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
