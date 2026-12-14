import 'package:lumi_home/features/diagnosis/screens/diagnosis_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:lumi_home/features/plants/screens/plants_screen.dart';
import '../features/home/screens/home_screen.dart';
import '../features/journals/screens/journals_screen.dart';
import '../features/personalization/screens/profile/profile_screen.dart';
import '../features/utils/screens/internet_aware_screen.dart';

class NavigationController extends GetxController {
  final GlobalKey<NavigatorState> innerNavigatorKey = GlobalKey<NavigatorState>();
  final Rx<int> selectedIndex = 0.obs;
  final RxInt journalsTabIndex = 0.obs;
  final cartItemCount = 2.obs;
  var isConnected = true.obs;
  int previousIndex = 0;

  List<Widget> screens = [
    const HomeScreen(insideShell: true),
    const JournalsScreen(),
    const DiagnosisScreen(),
    const PlantsScreen(),
    const ProfileScreen(),
  ];

  final navigatorKeys = [
    GlobalKey<NavigatorState>(),
    GlobalKey<NavigatorState>(),
    GlobalKey<NavigatorState>(),
    GlobalKey<NavigatorState>(),
    GlobalKey<NavigatorState>(),
  ];

  void changeTabIndex(int index) {
    selectedIndex.value = index;
  }

  void openMyJournals() {
    journalsTabIndex.value = 1;
    selectedIndex.value = 1;
  }

  @override
  void onInit() {
    super.onInit();
    Connectivity().onConnectivityChanged.listen((List<ConnectivityResult> result) {
      isConnected.value = !result.contains(ConnectivityResult.none);
    });

    _checkInitialConnectivity();
  }

  Future<void> _checkInitialConnectivity() async {
    List<ConnectivityResult> connectivityResult = await Connectivity().checkConnectivity();
    isConnected.value = !connectivityResult.contains(ConnectivityResult.none);
  }

  Widget getScreen(int index) {
    return InternetAwareScreen(connectedScreen: screens[index], title: _getScreenTitle(index));
  }

  String _getScreenTitle(int index) {
    switch (index) {
      case 0:
        return 'Home';
      case 1:
        return 'Journals';
      case 2:
        return 'Add';
      case 3:
        return 'Plants';
      case 4:
        return 'Profile';
      default:
        return '';
    }
  }
}
