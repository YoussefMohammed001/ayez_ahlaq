import 'package:ayez_ahlaq/core/helpers/greeting_label.dart';
import 'package:ayez_ahlaq/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

DateTime _at(int hour) => DateTime(2026, 11, 12, hour);

void main() {
  setUpAll(() => S.load(const Locale('ar')));

  test('the morning hours say good morning', () {
    expect(GreetingLabel.at(_at(5)), S().greeting);
    expect(GreetingLabel.at(_at(11)), S().greeting);
  });

  test('from noon until evening it changes to the afternoon greeting', () {
    expect(GreetingLabel.at(_at(12)), S().greetingAfternoon);
    expect(GreetingLabel.at(_at(17)), S().greetingAfternoon);
  });

  test('the evening and the night say good evening', () {
    expect(GreetingLabel.at(_at(18)), S().greetingEvening);
    expect(GreetingLabel.at(_at(23)), S().greetingEvening);
    expect(GreetingLabel.at(_at(0)), S().greetingEvening);
    expect(GreetingLabel.at(_at(4)), S().greetingEvening);
  });

  test('the three greetings are different', () {
    expect({
      S().greeting,
      S().greetingAfternoon,
      S().greetingEvening,
    }, hasLength(3));
  });
}
