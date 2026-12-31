import 'package:aponbazar_mobile/features/stores/domain/entities/store_entity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('StoreEntity, StoreBranchEntity, and StoreReviewEntity parse JSON cleanly', () {
    final store = StoreEntity.fromJson({
      'id': 's1',
      'slug': 'dhaka-gadgets-hub',
      'name': 'Dhaka Gadgets Hub',
      'business_type': 'electronics_shop',
      'is_verified': true,
      'followers_count': 42,
      'rating_avg': 4.8,
      'reviews_count': 12,
    });
    expect(store.name, 'Dhaka Gadgets Hub');
    expect(store.isVerified, isTrue);
    expect(store.ratingAvg, 4.8);

    final branch = StoreBranchEntity.fromJson({
      'id': 'b1',
      'name': 'Mirpur Branch',
      'address': 'Mirpur 10, Dhaka',
      'is_primary': true,
    });
    expect(branch.isPrimary, isTrue);

    final review = StoreReviewEntity.fromJson({
      'id': 'r1',
      'rating': 5,
      'comment': 'Genuine product!',
      'owner_reply': 'Thank you!',
      'created_at': '2026-12-31T10:00:00Z',
    });
    expect(review.rating, 5);
    expect(review.ownerReply, 'Thank you!');
  });
}
