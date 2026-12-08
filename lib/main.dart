import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:get_storage/get_storage.dart';
import 'package:lumi_home/firebase_options.dart';
import 'package:lumi_home/utils/helpers/db_helper.dart';
import 'package:lumi_home/utils/local_storage/storage_utility.dart';
import 'package:lumi_home/utils/platforms/platform_utils.dart';
import 'app/app.dart';
import 'data/seed_data.dart';
import 'features/utils/windows/window_manager.dart';
import 'bindings/general_bindings.dart';

Future<void> main() async {
  /// -- Widget Binding
  final widgetsBinding = WidgetsFlutterBinding.ensureInitialized();

  /// -- Await Splash until other items Load
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  await DBHelper.getDatabase();
  await SeedData.loadInitialData();

  /// -- GetX Local Storage
  await GetStorage.init();

  /// -- Initialize Firebase
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform).then((FirebaseApp value) {});

  /// -- Initialize LocalStorage
  await LocalStorage.init('lumi_home_bucket');

  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  /// -- Initialize bindings here to ensure they're ready
  GeneralBindings().dependencies();

  if (isWindows) {
    await WindowManager.initWindow();
  }
  /// -- Initialize application services
  await initApp();

  /// -- Run the application
  runApp(const App());

  FlutterNativeSplash.remove();
}
