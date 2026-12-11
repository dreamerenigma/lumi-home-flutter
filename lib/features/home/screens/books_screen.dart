import 'package:lumi_home/common/widgets/headers/app_screen_header.dart';
import 'package:material_ui/material_ui.dart';

class BooksScreen extends StatelessWidget {
  const BooksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            AppScreenHeader(title: 'Книги'),
          ],
        ),
      ),
    );
  }
}
