import 'package:material_ui/material_ui.dart';
import '../../core/enum/add_item_type.dart';
import '../../features/add/screens/add_item_screen.dart';

Future<Object?> openAddItemScreen(BuildContext context, AddItemType type) {
  return Navigator.of(context, rootNavigator: true).push<Object>(
    PageRouteBuilder<Object>(
      opaque: false,
      pageBuilder: (context, animation, secondaryAnimation) => AddItemScreen(type: type),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final fade = FadeTransition(opacity: animation, child: child);

        return SlideTransition(position: Tween<Offset>(begin: const Offset(0, 0.05), end: Offset.zero).animate(animation), child: fade);
      },
      transitionDuration: const Duration(milliseconds: 250),
    ),
  );
}
