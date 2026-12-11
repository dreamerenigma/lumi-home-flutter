import 'package:lumi_home/common/widgets/headers/app_screen_header.dart';
import 'package:lumi_home/features/personalization/models/photography_tip_model.dart';
import 'package:lumi_home/features/personalization/widgets/painters/tip_arrow_painter.dart';
import 'package:lumi_home/features/utils/widgets/scrolls/no_glow_scroll_behavior.dart';
import 'package:lumi_home/utils/constants/app_colors.dart';
import 'package:lumi_home/utils/constants/app_images.dart';
import 'package:lumi_home/utils/constants/app_sizes.dart';
import 'package:material_ui/material_ui.dart';

class PhotographyTipsScreen extends StatefulWidget {
  const PhotographyTipsScreen({super.key});

  @override
  State<PhotographyTipsScreen> createState() => _PhotographyTipsScreenState();
}

class _PhotographyTipsScreenState extends State<PhotographyTipsScreen> {
  static const List<PhotographyTipModel> tips = [
    PhotographyTipModel(
      text: 'Поместите растение в центр кадра, избегайте тёмных или размытых фотографий.',
      beforeImage: AppImages.tip01Before,
      afterImage: AppImages.tip01After,
      arrowStartFactor: 0.25,
      arrowEndFactor: 0.75,
    ),
    PhotographyTipModel(
      text: 'Если растение слишком велико для кадра, сфотографируйте узнаваемые листья или цветок.',
      beforeImage: AppImages.tip02Before,
      afterImage: AppImages.tip02After,
      arrowStartFactor: 0.40,
      arrowEndFactor: 0.65,
    ),
    PhotographyTipModel(
      text: 'Избегайте приближения слишком близко. Убедитесь, что листья и цветок хорошо видны.',
      beforeImage: AppImages.tip03Before,
      afterImage: AppImages.tip03After,
      arrowStartFactor: 0.25,
      arrowEndFactor: 0.8,
    ),
    PhotographyTipModel(
      text: 'Используйте хорошее естественное освещение. Избегайте тёмных снимков и сильных теней.',
      beforeImage: AppImages.tip04Before,
      afterImage: AppImages.tip04After,
      arrowStartFactor: 0.35,
      arrowEndFactor: 0.65,
    ),
    PhotographyTipModel(
      text: 'Выбирайте нейтральный фон, чтобы растение хорошо выделялось на фотографии.',
      beforeImage: AppImages.tip05Before,
      afterImage: AppImages.tip05After,
      arrowStartFactor: 0.30,
      arrowEndFactor: 0.70,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            AppScreenHeader(title: 'Советы по фото'),
            Expanded(
              child: ScrollConfiguration(
                behavior: NoGlowScrollBehavior(),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.only(left: 20, right: 20, bottom: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 16),
                      Text('Советы по фотосъёмке:', style: TextStyle(fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400)),
                      const SizedBox(height: 14),
                      ...tips.asMap().entries.map((entry) {
                        return Padding(
                          padding: EdgeInsets.only(bottom: entry.key == tips.length - 1 ? 0 : 28),
                          child: _buildTipItem(entry.key + 1, entry.value, context),
                        );
                      }),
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

  Widget _buildTipItem(int number, PhotographyTipModel tip, BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('$number. ${tip.text}', style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400, height: 1.4)),
        const SizedBox(height: 14),
        Stack(
          alignment: Alignment.center,
          children: [
            Row(
              children: [
                Expanded(child: _buildTipImage(tip.beforeImage)),
                const SizedBox(width: 8),
                Expanded(child: _buildTipImage(tip.afterImage)),
              ],
            ),
            Positioned.fill(child: IgnorePointer(child: CustomPaint(painter: TipArrowPainter(startFactor: tip.arrowStartFactor, endFactor: tip.arrowEndFactor)))),
          ],
        ),
      ],
    );
  }

  Widget _buildTipImage(String imagePath) {
    return AspectRatio(
      aspectRatio: 0.8,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(9),
        child: Image.asset(
          imagePath,
          width: double.infinity,
          height: double.infinity,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return Container(color: AppColors.black, alignment: Alignment.center, child: const Icon(Icons.broken_image_outlined, size: 28, color: AppColors.grey));
          },
        ),
      ),
    );
  }
}
