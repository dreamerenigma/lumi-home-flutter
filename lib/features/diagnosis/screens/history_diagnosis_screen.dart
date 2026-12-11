import 'package:lumi_home/common/widgets/animations/scale_on_tap.dart';
import 'package:lumi_home/common/widgets/headers/app_screen_header.dart';
import 'package:lumi_home/features/diagnosis/models/diagnosis_history_item_model.dart';
import 'package:lumi_home/features/utils/widgets/scrolls/no_glow_scroll_behavior.dart';
import 'package:lumi_home/utils/constants/app_colors.dart';
import 'package:lumi_home/utils/constants/app_images.dart';
import 'package:lumi_home/utils/constants/app_sizes.dart';
import 'package:material_ui/material_ui.dart';

class HistoryDiagnosisScreen extends StatefulWidget {
  final VoidCallback? onAutomaticDiagnosis;

  const HistoryDiagnosisScreen({
    super.key,
    this.onAutomaticDiagnosis,
  });

  @override
  State<HistoryDiagnosisScreen> createState() => _HistoryDiagnosisScreenState();
}

class _HistoryDiagnosisScreenState extends State<HistoryDiagnosisScreen> {
  static final List<DiagnosisHistoryItemModel> history = [
    DiagnosisHistoryItemModel(
      date: DateTime(2026, 4, 6),
      imagePath: AppImages.plant,
      diagnosis: 'Пятна и гниение на листьях',
      markerLeft: 0.45,
      markerTop: 0.25,
    ),
    DiagnosisHistoryItemModel(
      date: DateTime(2026, 4, 4),
      imagePath: AppImages.plant,
      diagnosis: 'Изменение цвета и повреждение листьев',
      markerLeft: 0.2,
      markerTop: 0.4,
    ),
  ];

  String _formatDate(DateTime date) {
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

    return '${date.day.toString().padLeft(2, '0')} ''${months[date.month - 1]}, ${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            AppScreenHeader(title: 'История диагноза'),
            Expanded(
              child: ScrollConfiguration(
                behavior: NoGlowScrollBehavior(),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ...history.asMap().entries.map((entry) {
                        final item = entry.value;

                        return Padding(padding: EdgeInsets.only(bottom: entry.key == history.length - 1 ? 0 : 22), child: _buildHistoryItem(item));
                      }),
                    ],
                  ),
                ),
              ),
            ),
            _buildBottomAction(),
          ],
        ),
      ),
    );
  }

  Widget _buildHistoryItem(DiagnosisHistoryItemModel item) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(_formatDate(item.date), style: TextStyle(fontSize: AppSizes.fontSizeLg, fontWeight: FontWeight.w500)),
        const SizedBox(height: 10),
        _buildDiagnosisCard(item),
      ],
    );
  }

  Widget _buildDiagnosisCard(DiagnosisHistoryItemModel item) {
    return ScaleOnTap(
      onTap: () {},
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: AppColors.greenCardDark, borderRadius: BorderRadius.circular(14)),
        child: Row(
          children: [
            _buildPlantImage(item),
            const SizedBox(width: 20),
            Expanded(child: Text(item.diagnosis, style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeLg, fontWeight: FontWeight.w500, height: 1.5))),
          ],
        ),
      ),
    );
  }

  Widget _buildPlantImage(DiagnosisHistoryItemModel item) {
    return SizedBox(
      width: 100,
      height: 100,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              item.imagePath,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: AppColors.mildNight,
                  alignment: Alignment.center,
                  child: const Icon(Icons.image_not_supported_outlined, color: AppColors.grey, size: 28),
                );
              },
            ),
            Positioned.fill(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return Stack(
                    children: [
                      Positioned(
                        left: constraints.maxWidth * item.markerLeft,
                        top: constraints.maxHeight * item.markerTop,
                        width: 42,
                        height: 42,
                        child: Container(decoration: BoxDecoration(border: Border.all(color: AppColors.red, width: 1.5), borderRadius: BorderRadius.circular(8))),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomAction() {
    return Padding(
      padding: const EdgeInsets.only(left: 20, right: 20, top: 12, bottom: 20),
      child: ScaleOnTap(
        onTap: () => widget.onAutomaticDiagnosis,
        child: SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton(
            onPressed: widget.onAutomaticDiagnosis,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.greenColorDark,
              foregroundColor: AppColors.white,
              elevation: 0,
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(35)),
              side: BorderSide.none,
            ),
            child: Text('Автоматическая диагностика', style: TextStyle(fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w500)),
          ),
        ),
      ),
    );
  }
}
