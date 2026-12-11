import 'package:material_ui/material_ui.dart';
import '../dialogs/light_dialog.dart';

class CustomRadioListTile extends StatefulWidget {
  final IconData? icon;
  final Widget title;
  final String value;
  final String groupValue;
  final Function(String?) onChanged;
  final Color iconColor;

  const CustomRadioListTile({
    super.key,
    this.icon,
    required this.title,
    required this.value,
    required this.groupValue,
    required this.onChanged,
    required this.iconColor,
  });

  @override
  CustomRadioListTileState createState() => CustomRadioListTileState();
}

class CustomRadioListTileState extends State<CustomRadioListTile> {
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        widget.onChanged(widget.value);
      },
      child: Container(
        padding: const EdgeInsets.only(left: 20, right: 12, top: 8, bottom: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                if (widget.icon != null) ...[
                  Icon(widget.icon, color: widget.iconColor),
                  const SizedBox(width: 16),
                ],
                widget.title,
              ],
            ),
            RadioGroup<String>(
              groupValue: widget.groupValue,
              onChanged: widget.onChanged,
              child: Radio<String>(
                value: widget.value,
                activeColor: colorsController.getColor(colorsController.selectedColorScheme.value),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
