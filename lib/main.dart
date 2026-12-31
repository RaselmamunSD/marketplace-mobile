import 'package:flutter/material.dart';

import 'app/app.dart';
import 'app/di.dart';
import 'core/settings/app_settings_cubit.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/catalog/presentation/bloc/catalog_cubit.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await setupDependencies();
  await sl<AppSettingsCubit>().load();
  sl<AuthBloc>().add(const AuthSessionChecked());
  sl<CatalogCubit>().loadInitial();
  runApp(const AponBazarApp());
}
