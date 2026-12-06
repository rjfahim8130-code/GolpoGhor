// File: test/widget_test.dart
// ─────────────────────────────────────────────────────

import 'package:flutter_test/flutter_test.dart';
import 'package:golpoghor/core/constants/app_constants.dart';
import 'package:golpoghor/core/utils/public_code_utils.dart';

void main() {
  test('smoke — test framework works', () {
    expect(1 + 1, 2);
  });

  test('app constants — name and page size', () {
    expect(AppConstants.appName, isNotEmpty);
    expect(AppConstants.appNameEn, 'GolpoGhor');
    expect(AppConstants.feedPageSize, greaterThan(0));
    expect(AppConstants.commentMaxLength, greaterThan(0));
  });

  test('public code — generate and validate', () {
    final code = PublicCodeUtils.generate();
    expect(code.startsWith('GH-'), true);
    expect(PublicCodeUtils.isValid(code), true);
  });

  test('public code — normalize', () {
    expect(PublicCodeUtils.normalize('  gh-abc234  '), 'GH-ABC234');
    expect(PublicCodeUtils.normalize(null), '');
  });

  test('invite code — 8 chars', () {
    final code = PublicCodeUtils.generateInvite();
    expect(code.length, 8);
    expect(RegExp(r'^[A-Z0-9]{8}$').hasMatch(code), true);
  });
}