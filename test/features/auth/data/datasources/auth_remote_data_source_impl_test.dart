import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:mocktail/mocktail.dart';
import 'package:splittr/features/auth/data/datasources/auth_api_client.dart';
import 'package:splittr/features/auth/data/datasources/auth_remote_data_source_impl.dart';

class MockFirebaseAuth extends Mock implements FirebaseAuth {}

class MockAuthApiClient extends Mock implements AuthApiClient {}

class MockGoogleSignIn extends Mock implements GoogleSignIn {}

class MockGoogleSignInAccount extends Mock implements GoogleSignInAccount {}

class MockGoogleSignInAuthentication extends Mock
    implements GoogleSignInAuthentication {}

class MockUser extends Mock implements User {}

void main() {
  late MockFirebaseAuth mockFirebaseAuth;
  late MockAuthApiClient mockAuthApiClient;
  late MockGoogleSignIn mockGoogleSignIn;
  late AuthRemoteDataSourceImpl dataSource;

  setUp(() {
    mockFirebaseAuth = MockFirebaseAuth();
    mockAuthApiClient = MockAuthApiClient();
    mockGoogleSignIn = MockGoogleSignIn();
    dataSource = AuthRemoteDataSourceImpl(
      mockFirebaseAuth,
      mockAuthApiClient,
      mockGoogleSignIn,
    );
  });

  group('logout', () {
    test('signs out of both FirebaseAuth and GoogleSignIn', () async {
      when(() => mockFirebaseAuth.signOut()).thenAnswer((_) async {});
      when(() => mockGoogleSignIn.signOut()).thenAnswer((_) async => null);

      await dataSource.logout();

      verify(() => mockFirebaseAuth.signOut()).called(1);
      verify(() => mockGoogleSignIn.signOut()).called(1);
    });

    test('still attempts GoogleSignIn signOut if FirebaseAuth signOut succeeds',
        () async {
      when(() => mockFirebaseAuth.signOut()).thenAnswer((_) async {});
      when(() => mockGoogleSignIn.signOut())
          .thenThrow(Exception('Google error'));

      await dataSource.logout();

      verify(() => mockFirebaseAuth.signOut()).called(1);
      verify(() => mockGoogleSignIn.signOut()).called(1);
    });
  });

  group('deleteAccount', () {
    test('signs out of GoogleSignIn when deleting account', () async {
      final mockUser = MockUser();
      when(() => mockAuthApiClient.deleteMe()).thenAnswer((_) async {});
      when(() => mockFirebaseAuth.currentUser).thenReturn(mockUser);
      when(mockUser.delete).thenAnswer((_) async {});
      when(() => mockGoogleSignIn.signOut()).thenAnswer((_) async => null);

      await dataSource.deleteAccount();

      verify(() => mockAuthApiClient.deleteMe()).called(1);
      verify(mockUser.delete).called(1);
      verify(() => mockGoogleSignIn.signOut()).called(1);
    });
  });
}
