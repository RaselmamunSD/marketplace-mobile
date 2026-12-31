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
    'emits loading then hybrid search results',
    build: () {
      when(
        () => repo.search(
          query: 'iphone',
          lang: 'en',
          deliveryOnly: false,
          mode: 'hybrid',
        ),
      ).thenAnswer(
        (_) async => SearchResult(items: [sample], total: 1, mode: 'hybrid_rrf'),
      );
      return SearchBloc(repo);
    },
    act: (bloc) => bloc.add(const SearchRequested(query: 'iphone', lang: 'en')),
    expect: () => [
      const SearchState(
        loading: true,
        activeMode: 'hybrid',
        lastQuery: SearchRequested(query: 'iphone', lang: 'en'),
      ),
      SearchState(
        items: [sample],
        total: 1,
        activeMode: 'hybrid_rrf',
        lastQuery: const SearchRequested(query: 'iphone', lang: 'en'),
      ),
    ],
  );

  blocTest<SearchBloc, SearchState>(
    'emits image similarity results for ImageSearchRequested',
    build: () {
      when(
        () => repo.searchByImage(
          '/tmp/sample.jpg',
          categoryId: 'c1',
          limit: 12,
        ),
      ).thenAnswer(
        (_) async => SearchResult(items: [sample], total: 1, mode: 'image_similarity'),
      );
      return SearchBloc(repo);
    },
    act: (bloc) => bloc.add(const ImageSearchRequested(filePath: '/tmp/sample.jpg', categoryId: 'c1')),
    expect: () => [
      const SearchState(
        loading: true,
        activeMode: 'image_similarity',
        isImageSearch: true,
      ),
      SearchState(
        items: [sample],
        total: 1,
        activeMode: 'image_similarity',
        isImageSearch: true,
      ),
    ],
  );
}
