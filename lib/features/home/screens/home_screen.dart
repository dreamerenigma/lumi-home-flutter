import 'package:material_ui/material_ui.dart';
import '../../../utils/constants/app_colors.dart';

class HomeScreen extends StatefulWidget {
  final bool insideShell;
  final double shellAppBarHeight;

  const HomeScreen({super.key, this.insideShell = false, this.shellAppBarHeight = 0});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ScrollController scrollController = ScrollController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.home_outlined, size: 80, color: AppColors.greenDark),
            const SizedBox(height: 16),
            const Text('Добро пожаловать!', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text('Вы успешно вошли в систему через Google', textAlign: TextAlign.center, style: TextStyle(fontSize: 16)),
          ],
        ),
      ),
    );
  }
}
