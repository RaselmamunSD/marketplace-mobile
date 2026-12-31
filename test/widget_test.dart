import 'package:aponbazar_mobile/features/listings/domain/entities/listing_entity.dart';
import 'package:aponbazar_mobile/features/listings/presentation/widgets/listing_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('ListingCard renders title, price, and area', (tester) async {
    const ad = ListingEntity(
      id: 'l1',
      sellerId: 'u1',
      categoryId: 'c1',
      slug: 'macbook-air',
      title: 'MacBook Air M2',
      description: 'Lightly used laptop.',
      priceBdt: 95000,
      priceType: 'negotiable',
      condition: 'used',
      status: 'active',
      areaLabel: 'Mirpur 10, Dhaka',
      createdAt: '2026-12-30T12:00:00Z',
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(width: 200, child: ListingCard(listing: ad, locale: 'en')),
        ),
      ),
    );

    expect(find.text('MacBook Air M2'), findsOneWidget);
    expect(find.text('৳ 95,000'), findsOneWidget);
    expect(find.text('Mirpur 10, Dhaka'), findsOneWidget);
  });
}
