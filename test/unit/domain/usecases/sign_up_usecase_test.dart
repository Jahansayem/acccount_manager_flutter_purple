import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:account_manager/domain/entities/user_entity.dart';
import 'package:account_manager/domain/repositories/auth_repository.dart';
import 'package:account_manager/domain/usecases/sign_up_usecase.dart';

import 'sign_up_usecase_test.mocks.dart';

@GenerateMocks([AuthRepository])
void main() {
  group('SignUpUseCase', () {
    late MockAuthRepository mockAuthRepository;
    late SignUpUseCase signUpUseCase;

    setUp(() {
      mockAuthRepository = MockAuthRepository();
      signUpUseCase = SignUpUseCase(mockAuthRepository);
    });

    const testEmail = 'test@example.com';
    const testPassword = 'password123';
    const testName = 'Test User';
    const testUser = UserEntity(
      id: 'test-id',
      email: testEmail,
      name: testName,
    );

    group('successful sign up', () {
      test('should return user entity when sign up is successful', () async {
        // Arrange
        when(mockAuthRepository.signUp(
          email: anyNamed('email'),
          password: anyNamed('password'),
          name: anyNamed('name'),
        )).thenAnswer((_) async => testUser);

        // Act
        final result = await signUpUseCase(
          email: testEmail,
          password: testPassword,
          name: testName,
        );

        // Assert
        expect(result, testUser);
        verify(mockAuthRepository.signUp(
          email: testEmail,
          password: testPassword,
          name: testName,
        )).called(1);
      });

      test('should normalize email to lowercase and trim whitespace', () async {
        // Arrange
        const emailWithWhitespace = '  TEST@EXAMPLE.COM  ';
        when(mockAuthRepository.signUp(
          email: anyNamed('email'),
          password: anyNamed('password'),
          name: anyNamed('name'),
        )).thenAnswer((_) async => testUser);

        // Act
        await signUpUseCase(
          email: emailWithWhitespace,
          password: testPassword,
        );

        // Assert
        verify(mockAuthRepository.signUp(
          email: 'test@example.com',
          password: testPassword,
          name: null,
        )).called(1);
      });

      test('should trim name whitespace', () async {
        // Arrange
        const nameWithWhitespace = '  Test User  ';
        when(mockAuthRepository.signUp(
          email: anyNamed('email'),
          password: anyNamed('password'),
          name: anyNamed('name'),
        )).thenAnswer((_) async => testUser);

        // Act
        await signUpUseCase(
          email: testEmail,
          password: testPassword,
          name: nameWithWhitespace,
        );

        // Assert
        verify(mockAuthRepository.signUp(
          email: testEmail,
          password: testPassword,
          name: 'Test User',
        )).called(1);
      });
    });

    group('input validation', () {
      test('should throw ArgumentError when email is empty', () async {
        // Act & Assert
        expect(
          () => signUpUseCase(
            email: '',
            password: testPassword,
          ),
          throwsA(isA<ArgumentError>().having(
            (e) => e.message,
            'message',
            'Email cannot be empty',
          )),
        );
        verifyNever(mockAuthRepository.signUp(
          email: anyNamed('email'),
          password: anyNamed('password'),
          name: anyNamed('name'),
        ));
      });

      test('should throw ArgumentError when email is only whitespace', () async {
        // Act & Assert
        expect(
          () => signUpUseCase(
            email: '   ',
            password: testPassword,
          ),
          throwsA(isA<ArgumentError>().having(
            (e) => e.message,
            'message',
            'Email cannot be empty',
          )),
        );
      });

      test('should throw ArgumentError when email format is invalid', () async {
        // Act & Assert
        expect(
          () => signUpUseCase(
            email: 'invalid-email',
            password: testPassword,
          ),
          throwsA(isA<ArgumentError>().having(
            (e) => e.message,
            'message',
            'Invalid email format',
          )),
        );
      });

      test('should throw ArgumentError when password is too short', () async {
        // Act & Assert
        expect(
          () => signUpUseCase(
            email: testEmail,
            password: '12345',
          ),
          throwsA(isA<ArgumentError>().having(
            (e) => e.message,
            'message',
            'Password must be at least 6 characters long',
          )),
        );
      });
    });

    group('repository errors', () {
      test('should propagate AuthException from repository', () async {
        // Arrange
        const authException = AuthException('Sign up failed', 'SIGNUP_ERROR');
        when(mockAuthRepository.signUp(
          email: anyNamed('email'),
          password: anyNamed('password'),
          name: anyNamed('name'),
        )).thenThrow(authException);

        // Act & Assert
        expect(
          () => signUpUseCase(
            email: testEmail,
            password: testPassword,
          ),
          throwsA(authException),
        );
      });
    });
  });
}

