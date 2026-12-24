import 'package:flutter_test/flutter_test.dart';
import 'package:later/features/snow/snow_season.dart';

void main() {
  test('snow falls from 1 December to the end of February', () {
    expect(isSnowSeason(DateTime(2026, 11, 30, 23, 59)), isFalse);
    expect(isSnowSeason(DateTime(2026, 12, 1)), isTrue);
    expect(isSnowSeason(DateTime(2026, 12, 31, 23, 59)), isTrue);
    expect(isSnowSeason(DateTime(2027, 1, 1)), isTrue);
    expect(isSnowSeason(DateTime(2027, 2, 28, 23, 59)), isTrue);
    expect(isSnowSeason(DateTime(2027, 3, 1)), isFalse);
    expect(isSnowSeason(DateTime(2027, 7, 15)), isFalse);
  });

  test('a leap year has one more day of it', () {
    expect(isSnowSeason(DateTime(2028, 2, 29, 23, 59)), isTrue);
    expect(isSnowSeason(DateTime(2028, 3, 1)), isFalse);
  });
}
