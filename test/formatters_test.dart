import 'package:aponbazar_mobile/core/utils/formatters.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('formatBdt formats English and contact-for-price', () {
    expect(formatBdt(108000, locale: 'en'), '৳ 108,000');
    expect(formatBdt(null, locale: 'en', contactLabel: 'Call'), 'Call');
  });

  test('resolveMediaUrl handles relative and absolute URLs', () {
    expect(resolveMediaUrl('https://cdn.example.com/a.webp'), 'https://cdn.example.com/a.webp');
    expect(resolveMediaUrl('/media/x.webp'), contains('/media/x.webp'));
    expect(resolveMediaUrl(null), '');
  });
}
