import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '../core/settings/app_settings_cubit.dart';
import '../core/widgets/biometric_lock_gate.dart';
import '../features/auth/presentation/bloc/auth_bloc.dart';
import '../features/catalog/presentation/bloc/catalog_cubit.dart';
import 'di.dart';
import 'router.dart';
import 'theme.dart';

class AponBazarApp extends StatelessWidget {
  const AponBazarApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: sl<AppSettingsCubit>()),
        BlocProvider.value(value: sl<AuthBloc>()),
        BlocProvider.value(value: sl<CatalogCubit>()),
      ],
      child: BlocBuilder<AppSettingsCubit, AppSettingsState>(
        builder: (context, settings) {
          return MaterialApp.router(
            title: 'AponBazar',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: settings.themeMode,
            locale: settings.locale,
            supportedLocales: const [Locale('bn'), Locale('en')],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            routerConfig: appRouter,
            builder: (context, child) => BiometricLockGate(
              child: child ?? const SizedBox.shrink(),
            ),
          );
        },
      ),
    );
  }
}
