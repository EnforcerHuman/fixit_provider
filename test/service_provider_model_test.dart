import 'package:fixit_provider/features/authentication/data/model/location.dart';
import 'package:fixit_provider/features/authentication/data/model/service_provider_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final Map<String, dynamic> record = <String, dynamic>{
    'id': 'prov-1',
    'name': 'Stephen',
    'email': 'stephen@example.com',
    'phoneNumber': '+919000000000',
    'location': <String, dynamic>{
      'latitude': 9.9816,
      'longitude': 76.2999,
      'address': 'Ernakulam, Kerala',
    },
    'serviceTypes': 'Plumbing',
    'rating': 4.5,
    'profileImage': 'images/provider.jpg',
    'certificate': null,
    'license': null,
    'hourlyPay': '200',
    'registrationDate': '2024-07-19T23:48:02.801',
    'isVerified': true,
    'experience': '5 years',
    'workingFrom': '08:52',
    'workingTo': '14:54',
    'skills': 'taps, pipes',
    'businessAddress': 'MG Road, Kochi',
    'info': 'Available on weekdays',
    'serviceArea': 'Ernakulam',
  };

  test('a provider record survives a round trip through json', () {
    final ServiceProvider provider = ServiceProvider.fromJson(record);
    final Map<String, dynamic> json = provider.toJson();

    expect(json['id'], 'prov-1');
    expect(json['hourlyPay'], '200');
    expect(json['workingFrom'], '08:52');
    expect(json['workingTo'], '14:54');
    expect(json['isVerified'], isTrue);
    expect(ServiceProvider.fromJson(json).toJson(), json);
  });

  test('the location survives a round trip through json', () {
    final Location location = Location.fromJson(<String, dynamic>{
      'latitude': 9.9816,
      'longitude': 76.2999,
      'address': 'Ernakulam, Kerala',
    });

    expect(location.toJson(), <String, dynamic>{
      'latitude': 9.9816,
      'longitude': 76.2999,
      'address': 'Ernakulam, Kerala',
    });
  });

  test('copyWith leaves the verification flag alone unless it is asked to',
      () {
    final ServiceProvider provider = ServiceProvider.fromJson(record);
    final ServiceProvider edited = provider.copyWith(hourlyPay: '250');

    expect(edited.hourlyPay, '250');
    expect(edited.isVerified, isTrue);
    expect(edited.workingFrom, '08:52');
  });
}
