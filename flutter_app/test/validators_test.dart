import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:janyatra/core/utils/validators.dart';

/// Runs a value through a chain of formatters the way the framework does, so we
/// are testing what the user can actually type, not what we hope they type.
String _format(List<TextInputFormatter> formatters, String input) {
  var value = TextEditingValue(
    text: input,
    selection: TextSelection.collapsed(offset: input.length),
  );
  for (final f in formatters) {
    value = f.formatEditUpdate(TextEditingValue.empty, value);
  }
  return value.text;
}

void main() {
  group('phone', () {
    // The reported bug: letters could be typed, and more than 10 digits.
    test('strips anything that is not a digit', () {
      expect(_format(Validators.phoneFormatters, 'abc98x1586'), '981586');
      expect(_format(Validators.phoneFormatters, '98-15-864'), '9815864');
      expect(_format(Validators.phoneFormatters, '+9779815864822'),
          '9779815864'); // digits only, then capped at 10
    });

    test('caps at 10 digits', () {
      expect(
        _format(Validators.phoneFormatters, '98158648229999').length,
        10,
      );
    });

    test('accepts a real Nepali mobile', () {
      expect(Validators.phone('9815864822'), isNull);
      expect(Validators.phone('9800000001'), isNull);
    });

    test('rejects the wrong length', () {
      expect(Validators.phone('981586482'), contains('10 digits'));
      expect(Validators.phone(''), isNotNull);
    });

    // A number that does not start with 9 is not a Nepali mobile, and the OTP
    // would simply never arrive — better to say so than to leave them waiting.
    test('rejects a number that does not start with 9', () {
      expect(Validators.phone('1234567890'), contains('start with 9'));
      expect(Validators.phone('0815864822'), contains('start with 9'));
    });
  });

  group('OTP', () {
    test('digits only, capped at 6', () {
      expect(_format(Validators.otpFormatters, 'a1b2c3d4e5'), '12345');
      expect(_format(Validators.otpFormatters, '1234567890').length, 6);
    });

    test('accepts a 6-digit code', () {
      expect(Validators.otp('888888'), isNull);
    });

    test('rejects a short or empty code', () {
      expect(Validators.otp('123'), contains('6 digits'));
      expect(Validators.otp(''), isNotNull);
    });
  });

  group('name', () {
    test('allows Latin, Devanagari, spaces and name punctuation', () {
      expect(_format(Validators.nameFormatters, 'Ram Bahadur'), 'Ram Bahadur');
      expect(_format(Validators.nameFormatters, 'सीता राई'), 'सीता राई');
      expect(_format(Validators.nameFormatters, "D'Souza-Rai"), "D'Souza-Rai");
    });

    test('strips digits and symbols — a name is not a serial number', () {
      expect(_format(Validators.nameFormatters, 'Ram123'), 'Ram');
      expect(_format(Validators.nameFormatters, 'Ram@#\$%'), 'Ram');
    });

    test('rejects a name that is only whitespace', () {
      expect(Validators.name('   '), isNotNull);
      expect(Validators.name('R'), contains('too short'));
      expect(Validators.name('Ram'), isNull);
    });
  });

  group('top-up amount', () {
    test('digits only — no letters, no decimal point', () {
      expect(_format(Validators.amountFormatters, '1a0b0'), '100');
      expect(_format(Validators.amountFormatters, '100.50'), '10050');
    });

    test('rejects an amount below the minimum', () {
      expect(Validators.amount('5'), contains('Minimum'));
      expect(Validators.amount('0'), contains('Minimum'));
    });

    // Without a ceiling, a fat-fingered extra zero tops up ₨50,00,000.
    test('rejects an amount above the maximum', () {
      expect(Validators.amount('999999'), contains('Maximum'));
    });

    test('accepts a sane amount', () {
      expect(Validators.amount('500'), isNull);
      expect(Validators.amount('10'), isNull);
    });

    test('rejects empty and non-numeric', () {
      expect(Validators.amount(''), isNotNull);
      expect(Validators.amount('abc'), isNotNull);
    });
  });

  group('card UID', () {
    test('hex only, uppercased, capped', () {
      expect(_format(Validators.cardUidFormatters, '04a1b2c3d4'), '04A1B2C3D4');
      expect(_format(Validators.cardUidFormatters, 'zz04a1XYb2'), '04A1B2');
      expect(
        _format(Validators.cardUidFormatters, '0' * 40).length,
        Validators.cardUidMax,
      );
    });

    test('rejects a UID that is too short', () {
      expect(Validators.cardUid('04A1'), contains('at least'));
      expect(Validators.cardUid(''), isNotNull);
    });

    test('accepts the demo card', () {
      expect(Validators.cardUid('04A1B2C3D4'), isNull);
    });
  });

  group('free text', () {
    // A complaint must not be able to paste a novel into the operator's queue,
    // but people must still be able to describe what happened in their words.
    test('caps length without restricting characters', () {
      final long = 'a' * 1000;
      expect(
        _format(Validators.noteFormatters, long).length,
        Validators.noteMaxLength,
      );
      expect(
        _format(Validators.noteFormatters, 'चालकले तेज गाडी चलाए!'),
        'चालकले तेज गाडी चलाए!',
      );
    });

    test('rejects a note that says nothing', () {
      expect(Validators.note(''), isNotNull);
      expect(Validators.note('  a '), isNotNull);
      expect(Validators.note('The driver was speeding'), isNull);
    });
  });
}
