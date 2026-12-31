import 'package:get_it/get_it.dart';

import '../core/network/api_client.dart';
import '../core/security/biometric_auth_service.dart';
import '../core/settings/app_settings_cubit.dart';
import '../core/storage/token_storage.dart';
import '../features/auth/data/repositories/auth_repository_impl.dart';
import '../features/auth/domain/repositories/auth_repository.dart';
import '../features/auth/presentation/bloc/auth_bloc.dart';
import '../features/catalog/data/repositories/catalog_repository_impl.dart';
import '../features/catalog/domain/repositories/catalog_repository.dart';
import '../features/catalog/presentation/bloc/catalog_cubit.dart';
import '../features/listings/data/repositories/listings_repository_impl.dart';
import '../features/listings/domain/repositories/listings_repository.dart';
import '../features/listings/presentation/bloc/my_ads_cubit.dart';
import '../features/listings/presentation/bloc/search_bloc.dart';
import '../features/notifications/data/notifications_repository.dart';
import '../features/stores/data/repositories/stores_repository_impl.dart';
import '../features/stores/domain/repositories/stores_repository.dart';

final sl = GetIt.instance;

Future<void> setupDependencies() async {
  sl.registerLazySingleton<TokenStorage>(SecureTokenStorage.new);
  sl.registerLazySingleton<BiometricAuthService>(BiometricAuthService.new);
  sl.registerLazySingleton<ApiClient>(
    () => ApiClient(
      tokenStorage: sl<TokenStorage>(),
      onUnauthorized: () {
        if (sl.isRegistered<AuthBloc>()) {
          sl<AuthBloc>().add(const AuthLogoutRequested());
        }
      },
    ),
  );

  // Repositories
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(apiClient: sl(), tokenStorage: sl()),
  );
  sl.registerLazySingleton<CatalogRepository>(() => CatalogRepositoryImpl(sl()));
  sl.registerLazySingleton<ListingsRepository>(() => ListingsRepositoryImpl(sl()));
  sl.registerLazySingleton<StoresRepository>(() => StoresRepositoryImpl(sl()));
  sl.registerLazySingleton<NotificationsRepository>(() => NotificationsRepository(sl()));

  // Blocs / Cubits
  sl.registerLazySingleton<AppSettingsCubit>(
    () => AppSettingsCubit(biometricService: sl<BiometricAuthService>()),
  );
  sl.registerLazySingleton<AuthBloc>(() => AuthBloc(sl()));
  sl.registerLazySingleton<CatalogCubit>(() => CatalogCubit(sl()));
  sl.registerFactory<SearchBloc>(() => SearchBloc(sl()));
  sl.registerFactory<MyAdsCubit>(() => MyAdsCubit(sl()));
  sl.registerFactory<FavoritesCubit>(() => FavoritesCubit(sl()));
}
