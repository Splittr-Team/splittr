import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sky_network/sky_network.dart';
import 'package:splittr/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:splittr/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:splittr/features/auth/data/repositories/auth_repository_impl.dart';

class MockAuthRemoteDataSource extends Mock implements AuthRemoteDataSource {}

class MockAuthLocalDataSource extends Mock implements AuthLocalDataSource {}

class MockApiCallHandler extends Mock implements ApiCallHandler {}

void main() {
  late MockAuthRemoteDataSource mockRemoteDataSource;
  late MockAuthLocalDataSource mockLocalDataSource;
  late MockApiCallHandler mockApiCallHandler;
  late AuthRepositoryImpl repository;

  setUp(() {
    mockRemoteDataSource = MockAuthRemoteDataSource();
    mockLocalDataSource = MockAuthLocalDataSource();
    mockApiCallHandler = MockApiCallHandler();
    repository = AuthRepositoryImpl(
      mockRemoteDataSource,
      mockLocalDataSource,
      mockApiCallHandler,
    );
  });

  group('logout', () {
    test('clears local cache when remote logout succeeds', () async {
      when(() => mockRemoteDataSource.logout()).thenAnswer((_) async {});
      when(() => mockLocalDataSource.clearAll()).thenAnswer((_) async {});

      final result = await repository.logout();

      expect(result.isRight(), true);
      verify(() => mockRemoteDataSource.logout()).called(1);
      verify(() => mockLocalDataSource.clearAll()).called(1);
    });

    test('does not clear local cache when remote logout fails', () async {
      when(() => mockRemoteDataSource.logout()).thenThrow(
        Exception('Logout failed'),
      );

      final result = await repository.logout();

      expect(result.isLeft(), true);
      verify(() => mockRemoteDataSource.logout()).called(1);
      verifyNever(() => mockLocalDataSource.clearAll());
    });
  });
}
