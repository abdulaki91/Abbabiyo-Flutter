import 'package:abbabiyo/core/network/media_url.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const base = 'https://abbabiyobackflut.abdulaki.com';
  String resolve(String url) => resolveMediaUrl(url, apiBaseUrl: base);

  test('moves uploads from an old backend domain to the current one', () {
    expect(
      resolve('https://abbabiyo-backend.abdulaki.com/uploads/image-1.jpg'),
      '$base/uploads/image-1.jpg',
    );
    expect(
      resolve('http://10.0.2.2:6000/uploads/profilePicture-2.png?v=3'),
      '$base/uploads/profilePicture-2.png?v=3',
    );
  });

  test('resolves relative upload paths', () {
    expect(resolve('/uploads/a.jpg'), '$base/uploads/a.jpg');
    expect(resolve('uploads/a.jpg'), '$base/uploads/a.jpg');
    expect(
      resolveMediaUrl('/uploads/a.jpg', apiBaseUrl: '$base/'),
      '$base/uploads/a.jpg',
    );
  });

  test('leaves other URLs and empty values alone', () {
    const external = 'https://images.example.com/photo.jpg';
    expect(resolve(external), external);
    expect(resolve(''), '');
    expect(resolve('   '), '');
  });
}
