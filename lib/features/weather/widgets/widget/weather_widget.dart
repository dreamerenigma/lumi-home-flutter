import 'package:lumi_home/core/enum/weather_icon_position_type.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lumi_home/features/weather/models/weather_model.dart';
import 'package:lumi_home/utils/constants/app_colors.dart';
import 'package:lumi_home/utils/constants/app_sizes.dart';
import 'package:lumi_home/utils/constants/app_vectors.dart';

class WeatherWidget extends StatelessWidget {
  final WeatherModel? weather;
  final WeatherIconPositionType iconPosition;

  const WeatherWidget({
    super.key,
    required this.weather,
    this.iconPosition = WeatherIconPositionType.top,
  });

  String get weatherIcon {
    if (weather == null) return AppVectors.cloudy;

    switch (weather!.weatherCode) {
      case 0:
        return AppVectors.sun;
      case 1:
      case 2:
        return AppVectors.cloudySun;
      case 3:
        return AppVectors.cloudy;
      case 45:
      case 48:
        return AppVectors.fog;
      case 51:
      case 53:
      case 55:
      case 56:
      case 57:
      case 61:
      case 63:
      case 65:
      case 66:
      case 67:
      case 80:
      case 81:
      case 82:
        return AppVectors.cloudRain;
      case 71:
      case 73:
      case 75:
      case 77:
      case 85:
      case 86:
        return AppVectors.cloudSnow;
      case 95:
      case 96:
      case 97:
      case 99:
        return AppVectors.thunderstormsHail;
      default:
        return AppVectors.cloudy;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (weather == null) {
      return const SizedBox(width: 110, height: 55);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (iconPosition == WeatherIconPositionType.top) ...[
          buildWeatherIcon(),
          buildTemperatures(),
        ] else ...[
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              buildTemperatures(),
              const SizedBox(width: 4),
              buildWeatherIcon(),
            ],
          ),
        ],
      ],
    );
  }

  Widget buildWeatherIcon() {
    return SvgPicture.asset(weatherIcon, width: 36, height: 36, fit: BoxFit.contain);
  }

  Widget buildTemperatures() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SvgPicture.asset(AppVectors.sun, width: 21, height: 21),
        const SizedBox(width: 4),
        Text('${weather!.temperatureMax.round()}°C', style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w500)),
        const SizedBox(width: 12),
        SvgPicture.asset(AppVectors.moon, width: 21, height: 21),
        const SizedBox(width: 4),
        Text('${weather!.temperatureMin.round()}°C', style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w500)),
      ],
    );
  }
}
