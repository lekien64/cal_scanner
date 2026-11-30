import 'package:device_preview/device_preview.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:flutter_localizations/flutter_localizations.dart';
import 'core/di/service_locator.dart';
import 'features/calories/presentation/cubit/food_log_cubit.dart';
import 'features/onboarding/presentation/cubit/onboarding_cubit.dart';
import 'theme/app_typography.dart';
import 'theme/theme.dart';
import 'theme/theme_controller.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  timeago.setLocaleMessages('vi', timeago.ViMessages());
  final prefs = await SharedPreferences.getInstance();
  await ThemeController.load(prefs);
  final showOnboarding = !(prefs.getBool('onboarding_complete') ?? false);
  await configureDependencies(prefs: prefs, showOnboarding: showOnboarding);
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp, DeviceOrientation.portraitDown]);
  runApp(DevicePreview(enabled: false, builder: (context) => MyApp(router: sl<GoRouter>())));
}

ThemeData _withReadableText(ThemeData theme) => theme.copyWith(
  textTheme: AppTypography.textTheme.apply(
    bodyColor: theme.colorScheme.onSurface,
    displayColor: theme.colorScheme.onSurface,
  ),
);

class MyApp extends StatelessWidget {
  final GoRouter router;
  const MyApp({super.key, required this.router});
  @override
  Widget build(BuildContext context) => ScreenUtilInit(
    designSize: const Size(360, 690), minTextAdapt: true, splitScreenMode: true,
    builder: (_, child) => MultiBlocProvider(
      providers: [BlocProvider(create: (_) => sl<FoodLogCubit>()), BlocProvider(create: (_) => sl<OnboardingCubit>())],
      child: ValueListenableBuilder<ThemeMode>(
        valueListenable: ThemeController.mode,
        builder: (context, mode, _) => MaterialApp.router(
          routerConfig: router,
          theme: _withReadableText(buildLightTheme()),
          darkTheme: _withReadableText(buildDarkTheme()),
          themeMode: mode, debugShowCheckedModeBanner: false,
          locale: const Locale('vi'), supportedLocales: const [Locale('vi'), Locale('en')],
          localizationsDelegates: const [GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate, GlobalCupertinoLocalizations.delegate],
          title: 'Cal Scanner VN',
        ),
      ),
    ),
  );
}
