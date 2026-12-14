import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lumi_home/common/widgets/navigations/nav_item_data.dart';
import 'package:lumi_home/common/widgets/navigations/nav_item_widget.dart';
import 'package:lumi_home/common/widgets/navigations/navigation_observer.dart';
import 'package:lumi_home/utils/constants/app_vectors.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:heroicons/heroicons.dart';
import 'package:lumi_home/routes/custom_page_route.dart';
import 'package:lumi_home/utils/constants/app_colors.dart';
import 'package:lumi_home/utils/helpers/helper_functions.dart';
import 'package:lumi_home/utils/platforms/platform_utils.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import '../shimmers/shimmer.dart';
import '../../../features/personalization/controllers/user_controller.dart';
import '../../../generated/l10n/l10n.dart';
import '../../../providers/navigation_controller.dart';

class NavigationMenu extends StatefulWidget {
  const NavigationMenu({super.key});

  @override
  State<NavigationMenu> createState() => _NavigationMenuState();
}

class _NavigationMenuState extends State<NavigationMenu> {
  late final NavigationController navigationController;
  final GlobalKey<NavigatorState> innerNavigatorKey = GlobalKey<NavigatorState>();
  final RxBool _showBottomNavigation = true.obs;

  @override
  void initState() {
    super.initState();
    navigationController = Get.put(NavigationController(), permanent: true);
  }

  void _updateBottomNavigation() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final navigationController = Get.find<NavigationController>();
      final currentIndex = navigationController.selectedIndex.value;
      final currentNavigator = navigationController.navigatorKeys[currentIndex].currentState;
      final shouldShow = currentNavigator?.canPop() != true;

      _showBottomNavigation.value = shouldShow;
    });
  }

  @override
  Widget build(BuildContext context) {
    final navigationController = Get.put(NavigationController());
    final width = MediaQuery.of(context).size.width;
    final showMenu = !(isWebOrWindows && width >= 1040);

    return Scaffold(
      backgroundColor: AppColors.transparent,
      extendBody: true,
      body: Stack(
        children: [
          Obx(() {
            final index = navigationController.selectedIndex.value;

            return IndexedStack(
              index: index,
              children: navigationController.navigatorKeys.asMap().entries.map((entry) {
                return Navigator(
                  key: entry.value,
                  observers: [
                    NavigationObserver(
                      onNavigationChanged: () {
                        _updateBottomNavigation();
                      },
                    ),
                  ],
                  onGenerateRoute: (settings) {
                    return createPageRouteNoAnimation(navigationController.getScreen(entry.key));
                  },
                );
              }).toList(),
            );
          }),
          if (showMenu)
            Positioned(
              left: 12,
              right: 12,
              bottom: 12,
              child: Obx(() {
                final visible = _showBottomNavigation.value;

                return IgnorePointer(
                  ignoring: !visible,
                  child: AnimatedSlide(
                    duration: const Duration(milliseconds: 250),
                    offset: visible ? Offset.zero : const Offset(0, 1.5),
                    child: AnimatedOpacity(duration: const Duration(milliseconds: 200), opacity: visible ? 1 : 0, child: _buildFloatingNavBar(context)),
                  ),
                );
              }),
            ),
        ],
      ),
    );
  }

  Widget _buildFloatingNavBar(BuildContext context) {
    final darkMode = HelperFunctions.isDarkMode(context);

    final items = [
      NavItemData(icon: const HeroIcon(HeroIcons.home), activeIcon: const Icon(Icons.home), label: 'Главная'),
      NavItemData(icon: const Icon(BootstrapIcons.journal, size: 20), activeIcon: const Icon(BootstrapIcons.journal_text, size: 20), label: S.of(context).journals),
      NavItemData(
        icon: SvgPicture.asset(AppVectors.diagnosisOutline, width: 30, height: 30, colorFilter: ColorFilter.mode(context.isDarkMode ? AppColors.white : AppColors.black, BlendMode.srcIn)),
        activeIcon: SvgPicture.asset(AppVectors.diagnosisFilled, width: 30, height: 30, colorFilter: ColorFilter.mode(AppColors.primary, BlendMode.srcIn)),
        label: 'Диагноз',
      ),
      NavItemData(icon: Icon(PhosphorIcons.plant(PhosphorIconsStyle.regular)), activeIcon: Icon(PhosphorIcons.plant(PhosphorIconsStyle.fill)), label: S.of(context).plants),
      // NavItemData(
      //   icon: SvgPicture.asset(AppVectors.forumOutline, width: 30, height: 30, colorFilter: ColorFilter.mode(context.isDarkMode ? AppColors.white : AppColors.black, BlendMode.srcIn)),
      //   activeIcon: SvgPicture.asset(AppVectors.forumFilled, width: 30, height: 30, colorFilter: ColorFilter.mode(AppColors.primary, BlendMode.srcIn)),
      //   label: 'Форум',
      // ),
      NavItemData(
        icon: Obx(() {
          final userController = Get.find<UserController>();
          final networkImage = userController.user.value.profilePicture;

          if (userController.imageUploading.value) {
            return const ShimmerEffect(width: 30, height: 30, radius: 30);
          }

          return Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(shape: BoxShape.circle, image: networkImage.isNotEmpty ? DecorationImage(image: NetworkImage(networkImage), fit: BoxFit.cover) : null),
            child: networkImage.isEmpty
              ? SvgPicture.asset(AppVectors.user, width: 30, height: 30, colorFilter: ColorFilter.mode(context.isDarkMode ? AppColors.white : AppColors.black, BlendMode.srcIn))
              : null,
          );
        }),
        activeIcon: buildProfileIcon(),
        label: S.of(context).profile,
      ),
    ];

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 5),
      decoration: BoxDecoration(color: darkMode ? AppColors.greenCardDark : AppColors.white, borderRadius: BorderRadius.circular(35)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(items.length, (index) => NavItemWidget(item: items[index], index: index, itemCount: items.length)),
      ),
    );
  }

  Widget buildProfileIcon() {
    return Obx(() {
      final userController = Get.find<UserController>();

      if (userController.imageUploading.value) {
        return const ShimmerEffect(width: 30, height: 30, radius: 30);
      }

      final imageUrl = userController.user.value.profilePicture;

      return Container(
        width: 22,
        height: 22,
        decoration: BoxDecoration(shape: BoxShape.circle, image: imageUrl.isNotEmpty ? DecorationImage(image: NetworkImage(imageUrl), fit: BoxFit.cover) : null),
        child: imageUrl.isEmpty
          ? SvgPicture.asset(AppVectors.user, width: 30, height: 30, colorFilter: ColorFilter.mode(AppColors.primary, BlendMode.srcIn))
          : null,
      );
    });
  }
}
