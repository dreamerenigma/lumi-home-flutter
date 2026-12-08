import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lumi_home/utils/constants/app_vectors.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:heroicons/heroicons.dart';
import 'package:iconsax/iconsax.dart';
import 'package:lumi_home/routes/custom_page_route.dart';
import 'package:lumi_home/utils/constants/app_colors.dart';
import 'package:lumi_home/utils/helpers/helper_functions.dart';
import 'package:lumi_home/utils/platforms/platform_utils.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import '../shimmers/shimmer.dart';
import '../../../features/personalization/controllers/user_controller.dart';
import '../../../generated/l10n/l10n.dart';
import '../../../providers/navigation_controller.dart';

class NavItemData {
  final Widget icon;
  final Widget activeIcon;
  final String label;

  NavItemData({
    required this.icon,
    required this.activeIcon,
    required this.label,
  });
}

class NavigationMenu extends StatefulWidget {
  const NavigationMenu({super.key});

  @override
  State<NavigationMenu> createState() => _NavigationMenuState();
}

class _NavigationMenuState extends State<NavigationMenu> {
  final GlobalKey<NavigatorState> innerNavigatorKey = GlobalKey<NavigatorState>();
  final RxBool _showBottomNavigation = true.obs;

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
                    _NavigationObserver(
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
}

Widget _buildFloatingNavBar(BuildContext context) {
  final darkMode = HelperFunctions.isDarkMode(context);

  final items = [
    NavItemData(icon: const HeroIcon(HeroIcons.home), activeIcon: const Icon(Icons.home), label: 'Главная'),
    NavItemData(icon: const Icon(BootstrapIcons.journal, size: 20), activeIcon: const Icon(BootstrapIcons.journal_text, size: 20), label: S.of(context).journals),
    NavItemData(icon: SvgPicture.asset(AppVectors.diagnosisOutline), activeIcon: SvgPicture.asset(AppVectors.diagnosisFilled), label: 'Диагноз'),
    NavItemData(icon: Icon(PhosphorIcons.plant(PhosphorIconsStyle.regular)), activeIcon: Icon(PhosphorIcons.plant(PhosphorIconsStyle.fill)), label: S.of(context).plants),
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
          child: networkImage.isEmpty ? const Icon(Iconsax.user) : null,
        );
      }),
      activeIcon: Obx(() {
        final userController = Get.find<UserController>();
        final networkImage = userController.user.value.profilePicture;

        return Container(
          width: 22,
          height: 22,
          decoration: BoxDecoration(shape: BoxShape.circle, image: networkImage.isNotEmpty ? DecorationImage(image: NetworkImage(networkImage), fit: BoxFit.cover) : null),
          child: networkImage.isEmpty ? const Icon(Iconsax.user) : null,
        );
      }),
      label: S.of(context).profile,
    ),
  ];

  return Container(
    padding: const EdgeInsets.symmetric(vertical: 5),
    decoration: BoxDecoration(
      color: darkMode ? AppColors.youngNight : AppColors.white,
      borderRadius: BorderRadius.circular(35),
      boxShadow: [
        BoxShadow(color: AppColors.black.withAlpha((0.15 * 255).toInt()), blurRadius: 20, offset: const Offset(0, 8)),
      ],
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: List.generate(items.length, (index) => NavItemWidget(item: items[index], index: index, itemCount: items.length)),
    )
  );
}

class NavItemWidget extends StatefulWidget {
  final NavItemData item;
  final int index;
  final int itemCount;

  const NavItemWidget({super.key, required this.item, required this.index, required this.itemCount});

  @override
  State<NavItemWidget> createState() => _NavItemWidgetState();
}

class _NavItemWidgetState extends State<NavItemWidget> {
  double tapScale = 1.0;

  void _onTapDown() {
    setState(() {
      tapScale = 1.05;
    });
  }

  void _onTapUpOrCancel() {
    setState(() {
      tapScale = 1.0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<NavigationController>();

    EdgeInsets padding;
    if (widget.index == 0) {
      padding = const EdgeInsets.only(left: 5, right: 0);
    } else if (widget.index == widget.itemCount - 1) {
      padding = const EdgeInsets.only(left: 0, right: 5);
    } else {
      padding = const EdgeInsets.symmetric(horizontal: 0);
    }

    return Obx(() {
      final isSelected = controller.selectedIndex.value == widget.index;
      final activeColor = AppColors.primary;
      final inactiveColor = AppColors.grey;

      return GestureDetector(
        onTap: () => controller.selectedIndex.value = widget.index,
        onTapDown: (_) => _onTapDown(),
        onTapUp: (_) => _onTapUpOrCancel(),
        onTapCancel: () => _onTapUpOrCancel(),
        child: Padding(
          padding: padding,
          child: AnimatedScale(
            scale: tapScale,
            duration: const Duration(milliseconds: 150),
            curve: Curves.easeOut,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(color: isSelected ? AppColors.primaryDark.withAlpha((0.2 * 255).toInt()) : AppColors.transparent, borderRadius: BorderRadius.circular(35)),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 28,
                    height: 28,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      child: IconTheme(data: IconThemeData(color: isSelected ? activeColor : inactiveColor), child: isSelected ? widget.item.activeIcon : widget.item.icon),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(widget.item.label, style: TextStyle(color: isSelected ? activeColor : inactiveColor, fontSize: 11, fontWeight: FontWeight.w400)),
                ],
              ),
            ),
          ),
        ),
      );
    });
  }
}

class _NavigationObserver extends NavigatorObserver {
  final VoidCallback onNavigationChanged;

  _NavigationObserver({
    required this.onNavigationChanged,
  });

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPush(route, previousRoute);
    onNavigationChanged();
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPop(route, previousRoute);
    onNavigationChanged();
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didRemove(route, previousRoute);
    onNavigationChanged();
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);
    onNavigationChanged();
  }
}
