import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/validators.dart';

void main() {
  group('validateName', () {
    test('returns an error when the name is empty', () {
      expect(validateName(''), 'Please enter your name');
    });

    test('returns an error when the name has fewer than 3 characters', () {
      expect(validateName('Al'), 'Name must have at least 3 characters');
    });

    test('returns null when the name is valid', () {
      expect(validateName('Ali'), isNull);
    });

    test('accepts names with surrounding whitespace', () {
      expect(validateName('  Ali  '), isNull);
    });
  });

  group('validateEmail', () {
    test('returns an error when the email is empty', () {
      expect(validateEmail(''), 'Please enter your email');
    });

    test('returns an error when the email format is invalid', () {
      expect(validateEmail('invalid-email'), 'Enter a valid email address');
    });

    test('returns null when the email is valid', () {
      expect(validateEmail('ali@example.com'), isNull);
    });
  });

  group('validatePhone', () {
    test('returns an error when the phone number is empty', () {
      expect(validatePhone(''), 'Please enter your phone number');
    });

    test('returns an error when the phone number has fewer than 10 digits', () {
      expect(validatePhone('123456789'), 'Use 10 or 11 digits, numbers only');
    });

    test('returns an error when the phone number contains non-digits', () {
      expect(validatePhone('01234abcde'), 'Use 10 or 11 digits, numbers only');
    });

    test('returns null when the phone number has 10 digits', () {
      expect(validatePhone('0123456789'), isNull);
    });
  });

  group('validateCheckIn', () {
    test('returns an error when no check-in date is selected', () {
      expect(validateCheckIn(null), 'Choose a check-in date');
    });

    test('returns null when a check-in date is selected', () {
      expect(validateCheckIn(DateTime(2026, 12, 1)), isNull);
    });
  });

  group('validateAgreement', () {
    test('returns an error when the policy is not accepted', () {
      expect(validateAgreement(false), 'Please accept the hotel policy');
    });

    test('returns null when the policy is accepted', () {
      expect(validateAgreement(true), isNull);
    });
  });
}
