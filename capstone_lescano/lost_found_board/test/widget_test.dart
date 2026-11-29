import 'package:flutter_test/flutter_test.dart';
import 'package:lost_found_board/models/lost_found_item.dart';

void main() {
  test('Lost and Found item data is converted correctly', () {
    final item = LostFoundItem(
      id: '1',
      title: 'Black Wallet',
      description: 'Lost near the school library.',
      contact: 'student.test@example.com',
      imageUrl: 'https://example.com/wallet.jpg',
      type: ItemType.lost,
      ownerId: 'test-user',
    );

    final data = item.toMap();

    expect(data['title'], 'Black Wallet');
    expect(data['type'], 'lost');
    expect(data['isClaimed'], false);
    expect(data['ownerId'], 'test-user');

    final restoredItem = LostFoundItem.fromMap('1', data);

    expect(restoredItem.title, item.title);
    expect(restoredItem.type, ItemType.lost);
    expect(restoredItem.ownerId, 'test-user');
  });
}
