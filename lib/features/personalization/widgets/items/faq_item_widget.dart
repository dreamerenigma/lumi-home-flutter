import 'package:material_ui/material_ui.dart';
import 'package:get/get_utils/src/extensions/context_extensions.dart';
import '../../../../utils/constants/app_colors.dart';
import '../../../../utils/constants/app_sizes.dart';

class FaqItemWidget extends StatefulWidget {
  final String title;
  final String content;
  final bool isFirst;
  final bool isLast;

  const FaqItemWidget({
    super.key,
    required this.title,
    required this.content,
    this.isFirst = false,
    this.isLast = false,
  });

  @override
  State<FaqItemWidget> createState() => _FaqItemWidgetState();
}

class _FaqItemWidgetState extends State<FaqItemWidget>
    with SingleTickerProviderStateMixin {
  bool isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.transparent,
      child: InkWell(
        mouseCursor: SystemMouseCursors.basic,
        splashColor: context.isDarkMode ? AppColors.darkerGrey : AppColors.grey,
        highlightColor: context.isDarkMode ? AppColors.darkerGrey : AppColors.grey,
        borderRadius: BorderRadius.only(
          topLeft: widget.isFirst ? const Radius.circular(12) : Radius.zero,
          topRight: widget.isFirst ? const Radius.circular(12) : Radius.zero,
          bottomLeft: widget.isLast ? const Radius.circular(12) : Radius.zero,
          bottomRight: widget.isLast ? const Radius.circular(12) : Radius.zero,
        ),
        onTap: () {
          setState(() {
            isExpanded = !isExpanded;
          });
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(widget.title, style: TextStyle(fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w500)),
                  ),
                  AnimatedRotation(
                    turns: isExpanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: Icon(Icons.keyboard_arrow_down_rounded, color: context.isDarkMode ? AppColors.grey : AppColors.darkGrey),
                  ),
                ],
              ),
              AnimatedCrossFade(
                firstChild: const SizedBox(),
                secondChild: Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Text(widget.content, style: TextStyle(fontSize: AppSizes.fontSizeSm, color: context.isDarkMode ? AppColors.grey : AppColors.darkGrey)),
                ),
                crossFadeState: isExpanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
                duration: const Duration(milliseconds: 200),
              ),
            ],
          ),
        ),
      ),
    );
  }
}