import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import '../../../routes/routes.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_vectors.dart';
import '../../../utils/helpers/helper_functions.dart';

class LoaderScreen extends StatefulWidget {
  const LoaderScreen({super.key});

  @override
  State<LoaderScreen> createState() => _LoaderScreenState();
}

class _LoaderScreenState extends State<LoaderScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 3))..repeat();
    _load();
  }

  Future<void> _load() async {
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    Get.offNamed(Routes.signIn);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final darkMode = HelperFunctions.isDarkMode(context);

    return Scaffold(
      body: Center(
        child: RotationTransition(turns: _controller, child: SvgPicture.asset(AppVectors.loader, width: 32, height: 32, colorFilter: ColorFilter.mode(darkMode ? AppColors.white : AppColors.black, BlendMode.srcIn))),
      ),
    );
  }
}
