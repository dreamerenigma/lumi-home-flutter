import 'package:lumi_home/utils/constants/app_sizes.dart';
import 'package:material_ui/material_ui.dart';
import 'dart:async';
import '../../../generated/l10n/l10n.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/helpers/helper_functions.dart';

class NoInternetScreen extends StatefulWidget {
  final String image;
  final VoidCallback onRetry;

  const NoInternetScreen({
    super.key,
    required this.image,
    required this.onRetry,
  });

  @override
  NoInternetScreenState createState() => NoInternetScreenState();
}

class NoInternetScreenState extends State<NoInternetScreen> {
  bool _isLoading = false;

  void _handleRetry() {
    setState(() {
      _isLoading = true;
    });

    Timer(const Duration(milliseconds: 200), () {
      setState(() {
        _isLoading = false;
      });

      widget.onRetry();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = HelperFunctions.isDarkMode(context);
    final textColor = isDarkMode ? Colors.white : Colors.black;

    return Scaffold(
      backgroundColor: isDarkMode ? AppColors.youngNight : AppColors.light,
      body: Center(
        child: _isLoading
          ? CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(textColor))
          : Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(widget.image, width: HelperFunctions.screenWidth() * 0.8, height: HelperFunctions.screenHeight() * 0.4, fit: BoxFit.contain),
                const SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Text(
                    S.of(context).noInternetConnection,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: textColor, fontSize: AppSizes.fontSizeMg, fontWeight: FontWeight.w400),
                  ),
                ),
                const SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Text(
                    S.of(context).checkInternetSettings,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: textColor.withAlpha((0.7 * 255).toInt()), fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400),
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: _handleRetry,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Text(S.of(context).loadMore, style: TextStyle(fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400)),
                  ),
                ),
              ],
        ),
      ),
    );
  }
}
