import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../security/biometric_auth_service.dart';

class AppSettingsState extends Equatable {
  const AppSettingsState({
    this.locale = const Locale('bn'),
    this.themeMode = ThemeMode.light,
    this.biometricEnabled = false,
  });

  final Locale locale;
  final ThemeMode themeMode;
  final bool biometricEnabled;

  AppSettingsState copyWith({
    Locale? locale,
    ThemeMode? themeMode,
    bool? biometricEnabled,
  }) {
    return AppSettingsState(
      locale: locale ?? this.locale,
      themeMode: themeMode ?? this.themeMode,
      biometricEnabled: biometricEnabled ?? this.biometricEnabled,
    );
  }

  @override
  List<Object?> get props => [locale.languageCode, themeMode, biometricEnabled];
}

class AppSettingsCubit extends Cubit<AppSettingsState> {
  AppSettingsCubit({BiometricAuthService? biometricService})
      : _biometricService = biometricService,
        super(const AppSettingsState());

  final BiometricAuthService? _biometricService;

  static const _localeKey = 'app_locale';
  static const _themeKey = 'app_theme';

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final lang = prefs.getString(_localeKey) ?? 'bn';
    final theme = prefs.getString(_themeKey) ?? 'light';
    final bio = _biometricService != null ? await _biometricService.isEnabled() : false;
    emit(
      AppSettingsState(
        locale: Locale(lang),
        themeMode: theme == 'dark' ? ThemeMode.dark : ThemeMode.light,
        biometricEnabled: bio,
      ),
    );
  }

  Future<void> setLocale(String langCode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_localeKey, langCode);
    emit(state.copyWith(locale: Locale(langCode)));
  }

  Future<void> toggleTheme() async {
    final next =
        state.themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themeKey, next == ThemeMode.dark ? 'dark' : 'light');
    emit(state.copyWith(themeMode: next));
  }

  Future<void> setBiometricEnabled(bool enabled) async {
    if (_biometricService != null) {
      await _biometricService.setEnabled(enabled);
    }
    emit(state.copyWith(biometricEnabled: enabled));
  }
}
