import 'package:material_ui/material_ui.dart';
import '../../features/add/models/add_item_type.dart';
import '../../features/add/screens/add_item_screen.dart';

Future<String?> openAddItemScreen(BuildContext context, AddItemType type) {
  return Navigator.of(context, rootNavigator: true).push<String>(
    PageRouteBuilder(
      opaque: false,
      pageBuilder: (context, animation, secondaryAnimation) => AddItemScreen(type: type),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final fade = FadeTransition(opacity: animation, child: child);
        final slide = SlideTransition(position: Tween<Offset>(begin: const Offset(0, 0.05), end: Offset.zero).animate(animation), child: fade);
        return slide;
      },
      transitionDuration: const Duration(milliseconds: 250),
    ),
  );
}
