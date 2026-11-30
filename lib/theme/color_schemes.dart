import 'package:flutter/material.dart';

class AppColorsExtension extends ThemeExtension<AppColorsExtension> {
  const AppColorsExtension({required this.success, required this.onSuccess, required this.warning, required this.onWarning, required this.info, required this.onInfo, this.successContainer, this.onSuccessContainer, this.warningContainer, this.onWarningContainer, this.infoContainer, this.onInfoContainer});
  final Color success, onSuccess, warning, onWarning, info, onInfo;
  final Color? successContainer, onSuccessContainer, warningContainer, onWarningContainer, infoContainer, onInfoContainer;

  @override
  AppColorsExtension copyWith({Color? success, Color? onSuccess, Color? warning, Color? onWarning, Color? info, Color? onInfo, Color? successContainer, Color? onSuccessContainer, Color? warningContainer, Color? onWarningContainer, Color? infoContainer, Color? onInfoContainer}) => AppColorsExtension(
    success: success ?? this.success, onSuccess: onSuccess ?? this.onSuccess,
    warning: warning ?? this.warning, onWarning: onWarning ?? this.onWarning,
    info: info ?? this.info, onInfo: onInfo ?? this.onInfo,
    successContainer: successContainer ?? this.successContainer, onSuccessContainer: onSuccessContainer ?? this.onSuccessContainer,
    warningContainer: warningContainer ?? this.warningContainer, onWarningContainer: onWarningContainer ?? this.onWarningContainer,
    infoContainer: infoContainer ?? this.infoContainer, onInfoContainer: onInfoContainer ?? this.onInfoContainer,
  );

  @override
  AppColorsExtension lerp(covariant AppColorsExtension? other, double t) {
    if (other == null) return this;
    return AppColorsExtension(
      success: Color.lerp(success, other.success, t)!, onSuccess: Color.lerp(onSuccess, other.onSuccess, t)!,
      warning: Color.lerp(warning, other.warning, t)!, onWarning: Color.lerp(onWarning, other.onWarning, t)!,
      info: Color.lerp(info, other.info, t)!, onInfo: Color.lerp(onInfo, other.onInfo, t)!,
      successContainer: Color.lerp(successContainer, other.successContainer, t),
      onSuccessContainer: Color.lerp(onSuccessContainer, other.onSuccessContainer, t),
      warningContainer: Color.lerp(warningContainer, other.warningContainer, t),
      onWarningContainer: Color.lerp(onWarningContainer, other.onWarningContainer, t),
      infoContainer: Color.lerp(infoContainer, other.infoContainer, t),
      onInfoContainer: Color.lerp(onInfoContainer, other.onInfoContainer, t),
    );
  }
}

class AppPalettes {
  AppPalettes._();
  static const light = AppColorsExtension(
    success: Color(0xFF2E7D50), onSuccess: Colors.white, successContainer: Color(0xFFD9EBDD), onSuccessContainer: Color(0xFF17472C),
    warning: Color(0xFFE98A38), onWarning: Colors.white, warningContainer: Color(0xFFFFE2C4), onWarningContainer: Color(0xFF713900),
    info: Color(0xFF397FA8), onInfo: Colors.white, infoContainer: Color(0xFFD9EDF9), onInfoContainer: Color(0xFF174B69),
  );
  static const dark = AppColorsExtension(
    success: Color(0xFF8BC99C), onSuccess: Color(0xFF12331F), successContainer: Color(0xFF244B32), onSuccessContainer: Color(0xFFD9F3DF),
    warning: Color(0xFFFFB36F), onWarning: Color(0xFF482300), warningContainer: Color(0xFF663B1C), onWarningContainer: Color(0xFFFFE2C4),
    info: Color(0xFF91C9EB), onInfo: Color(0xFF07344E), infoContainer: Color(0xFF174B69), onInfoContainer: Color(0xFFD9EDF9),
  );
}
