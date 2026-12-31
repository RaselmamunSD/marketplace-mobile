import 'package:aponbazar_mobile/features/listings/domain/entities/listing_entity.dart';
import 'package:aponbazar_mobile/features/listings/domain/repositories/listings_repository.dart';
import 'package:aponbazar_mobile/features/listings/presentation/bloc/search_bloc.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockListingsRepository extends Mock implements ListingsRepository {}

void main() {
  late MockListingsRepository repo;
  setUp(() => repo = MockListingsRepository());

  final sample = ListingEntity(
    id: 'l1',
    sellerId: 'u1',
    categoryId: 'c1',
    slug: 'iphone-15-pro',
    title: 'iPhone 15 Pro',
    description: 'Clean phone in Dhaka.',
    priceBdt: 108000,
    priceType: 'negotiable',
    condition: 'used',
    status: 'active',
    createdAt: '2026-12-30T12:00:00Z',
  );

  blocTest<SearchBloc, SearchState>(
    'emits loading then search results',
    build: () {
      when(
        () => repo.search(
          query: 'iphone',
          lang: 'en',
          deliveryOnly: false,
        ),
      ).thenAnswer(
        (_) async => SearchResult(items: [sample], total: 1),
      );
      return SearchBloc(repo);
    },
    act: (bloc) => bloc.add(const SearchRequested(query: 'iphone', lang: 'en')),
    expect: () => [
      const SearchState(
        loading: true,
        lastQuery: SearchRequested(query: 'iphone', lang: 'en'),
      ),
      SearchState(
        items: [sample],
        total: 1,
        lastQuery: const SearchRequested(query: 'iphone', lang: 'en'),
      ),
    ],
  );
}
