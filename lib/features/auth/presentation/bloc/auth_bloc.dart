import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';

sealed class AuthEvent extends Equatable {
  const AuthEvent();
  @override
  List<Object?> get props => [];
}

class AuthSessionChecked extends AuthEvent {
  const AuthSessionChecked();
}

class AuthLoginRequested extends AuthEvent {
  const AuthLoginRequested({
    required this.identifier,
    required this.password,
    this.totpCode,
  });
  final String identifier;
  final String password;
  final String? totpCode;
  @override
  List<Object?> get props => [identifier, password, totpCode];
}

class AuthRegisterRequested extends AuthEvent {
  const AuthRegisterRequested({
    required this.fullName,
    this.email,
    this.phone,
    required this.password,
    required this.preferredLang,
  });
  final String fullName;
  final String? email;
  final String? phone;
  final String password;
  final String preferredLang;
}

class AuthOtpVerifyRequested extends AuthEvent {
  const AuthOtpVerifyRequested({required this.phone, required this.code});
  final String phone;
  final String code;
}

class AuthProfileUpdated extends AuthEvent {
  const AuthProfileUpdated(this.user);
  final UserEntity user;
}

class AuthLogoutRequested extends AuthEvent {
  const AuthLogoutRequested({this.allDevices = false});
  final bool allDevices;
}

class AuthDeleteAccountRequested extends AuthEvent {
  const AuthDeleteAccountRequested();
}

class AuthState extends Equatable {
  const AuthState({
    this.user,
    this.loading = false,
    this.error,
    this.errorCode,
  });

  final UserEntity? user;
  final bool loading;
  final String? error;
  final String? errorCode;

  bool get isAuthenticated => user != null;

  @override
  List<Object?> get props => [user, loading, error, errorCode];
}

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc(this._repo) : super(const AuthState()) {
    on<AuthSessionChecked>(_onCheck);
    on<AuthLoginRequested>(_onLogin);
    on<AuthRegisterRequested>(_onRegister);
    on<AuthOtpVerifyRequested>(_onOtpVerify);
    on<AuthProfileUpdated>((e, emit) => emit(AuthState(user: e.user)));
    on<AuthLogoutRequested>(_onLogout);
    on<AuthDeleteAccountRequested>(_onDelete);
  }

  final AuthRepository _repo;

  Future<void> _onCheck(AuthSessionChecked event, Emitter<AuthState> emit) async {
    final user = await _repo.restoreSession();
    emit(AuthState(user: user));
  }

  Future<void> _onLogin(AuthLoginRequested event, Emitter<AuthState> emit) async {
    emit(const AuthState(loading: true));
    try {
      final user = await _repo.login(
        identifier: event.identifier,
        password: event.password,
        totpCode: event.totpCode,
      );
      emit(AuthState(user: user));
    } catch (e) {
      emit(AuthState(error: e.toString()));
    }
  }

  Future<void> _onRegister(AuthRegisterRequested event, Emitter<AuthState> emit) async {
    emit(const AuthState(loading: true));
    try {
      final user = await _repo.register(
        fullName: event.fullName,
        email: event.email,
        phone: event.phone,
        password: event.password,
        preferredLang: event.preferredLang,
      );
      emit(AuthState(user: user));
    } catch (e) {
      emit(AuthState(error: e.toString()));
    }
  }

  Future<void> _onOtpVerify(AuthOtpVerifyRequested event, Emitter<AuthState> emit) async {
    emit(const AuthState(loading: true));
    try {
      final user = await _repo.verifyOtp(phone: event.phone, code: event.code);
      emit(AuthState(user: user));
    } catch (e) {
      emit(AuthState(error: e.toString()));
    }
  }

  Future<void> _onLogout(AuthLogoutRequested event, Emitter<AuthState> emit) async {
    if (event.allDevices) {
      await _repo.logoutAll();
    } else {
      await _repo.logout();
    }
    emit(const AuthState());
  }

  Future<void> _onDelete(AuthDeleteAccountRequested event, Emitter<AuthState> emit) async {
    await _repo.deleteAccount();
    emit(const AuthState());
  }
}
