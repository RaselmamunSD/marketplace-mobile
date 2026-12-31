import 'package:aponbazar_mobile/core/errors/app_exception.dart';
import 'package:aponbazar_mobile/features/auth/domain/entities/user_entity.dart';
import 'package:aponbazar_mobile/features/auth/domain/repositories/auth_repository.dart';
import 'package:aponbazar_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository repo;

  setUp(() => repo = MockAuthRepository());

  const user = UserEntity(id: 'u1', fullName: 'Rahim', phone: '+8801700000001');

  blocTest<AuthBloc, AuthState>(
    'emits loading then authenticated user on login success',
    build: () {
      when(() => repo.login(identifier: '01700000001', password: 'secret'))
          .thenAnswer((_) async => user);
      return AuthBloc(repo);
    },
    act: (bloc) => bloc.add(
      const AuthLoginRequested(identifier: '01700000001', password: 'secret'),
    ),
    expect: () => const [
      AuthState(loading: true),
      AuthState(user: user),
    ],
  );

  blocTest<AuthBloc, AuthState>(
    'emits loading then error on invalid credentials',
    build: () {
      when(() => repo.login(identifier: 'bad', password: 'wrong')).thenThrow(
        const AppException(code: 'AUTH_INVALID', message: 'Invalid credentials.'),
      );
      return AuthBloc(repo);
    },
    act: (bloc) => bloc.add(
      const AuthLoginRequested(identifier: 'bad', password: 'wrong'),
    ),
    expect: () => const [
      AuthState(loading: true),
      AuthState(error: 'Invalid credentials.'),
    ],
  );
}
