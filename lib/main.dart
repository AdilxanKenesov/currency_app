import 'package:currency_app/core/theme/app_colors.dart';
import 'package:currency_app/core/theme/app_theme.dart';
import 'package:currency_app/data/repository/currency_repository_impl.dart';
import 'package:currency_app/domain/repository/currency_repository.dart';
import 'package:currency_app/data/source/local/currency_cache.dart';
import 'package:currency_app/data/source/remote/api/currency_api.dart';
import 'package:currency_app/presentation/screens/archive/archive_cubit.dart';
import 'package:currency_app/presentation/screens/converter/converter_cubit.dart';
import 'package:currency_app/presentation/screens/home/home_bloc.dart';
import 'package:currency_app/presentation/screens/settings/settings_cubit.dart';
import 'package:currency_app/presentation/screens/shell/nav_cubit.dart';
import 'package:currency_app/presentation/screens/splash/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarDividerColor: Colors.transparent,
      systemNavigationBarIconBrightness: Brightness.light,
      systemNavigationBarContrastEnforced: false,
      systemStatusBarContrastEnforced: false,
    ),
  );
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  final prefs = await SharedPreferences.getInstance();

  final CurrencyRepository repository = CurrencyRepositoryImpl(
    CurrencyApi(),
    CurrencyCache(prefs),
  );

  runApp(CurrencyApp(repository: repository, prefs: prefs));
}

class CurrencyApp extends StatelessWidget {
  const CurrencyApp({super.key, required this.repository, required this.prefs});

  final CurrencyRepository repository;
  final SharedPreferences prefs;

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider.value(
      value: repository,
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (_) => HomeBloc(repository)..add(LoadCurrenciesEvent()),
          ),
          BlocProvider(create: (_) => SettingsCubit(prefs)),
          BlocProvider(create: (_) => NavCubit()),
          BlocProvider(create: (_) => ConverterCubit()),
          BlocProvider(create: (_) => ArchiveCubit(repository)),
        ],
        child: MaterialApp(
          title: 'Kurs',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.dark,
          color: AppColors.page,
          home: const SplashScreen(),
        ),
      ),
    );
  }
}
