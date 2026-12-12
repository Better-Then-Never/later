import 'package:flutter_test/flutter_test.dart';
import 'package:later/data/models/geo_position.dart';
import 'package:later/features/map/directions.dart';

void main() {
  const spot = GeoPosition(52.2297, 21.0122);

  test('a place for any maps app, named after the capsule', () {
    expect(
      '${Directions.place(spot, label: 'Picnic (old park)')}',
      'geo:52.2297,21.0122?q=52.2297%2C21.0122(Picnic%20%20old%20park)',
    );
    expect(
      '${Directions.place(spot)}',
      'geo:52.2297,21.0122?q=52.2297%2C21.0122',
    );
  });

  test('a walking route in the iPhone\'s own Maps', () {
    expect(
      '${Directions.appleWalk(spot)}',
      'https://maps.apple.com/?daddr=52.2297%2C21.0122&dirflg=w',
    );
  });

  test('walking directions on Google Maps when no app takes a place', () {
    final uri = Directions.walk(spot);
    expect(uri.host, 'www.google.com');
    expect(uri.queryParameters['destination'], '52.2297,21.0122');
    expect(uri.queryParameters['travelmode'], 'walking');
  });
}
