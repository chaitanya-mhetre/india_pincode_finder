import 'package:flutter_test/flutter_test.dart';
import 'package:india_pincode_finder/india_pincode_finder.dart';

void main() {
  group('PincodeData', () {
    test('fromJson builds fields from map', () {
      final d = PincodeData.fromJson(411001, {
        'district': 'Pune',
        'block': 'Pune City',
        'state': 'Maharashtra',
      });
      expect(d.pincode, 411001);
      expect(d.district, 'Pune');
      expect(d.block, 'Pune City');
      expect(d.state, 'Maharashtra');
    });

    test('missing fields default to empty string', () {
      final d = PincodeData.fromJson(110006, {
        'district': 'North Delhi',
        'state': 'Delhi',
      });
      expect(d.block, '');
    });

    test('toJson round-trips the data fields', () {
      final d = PincodeData.fromJson(411001, {
        'district': 'Pune',
        'block': 'Pune City',
        'state': 'Maharashtra',
      });
      expect(d.toJson(), {
        'district': 'Pune',
        'block': 'Pune City',
        'state': 'Maharashtra',
      });
    });

    test('equality is value-based', () {
      final a = PincodeData.fromJson(411001, {
        'district': 'Pune', 'block': 'Pune City', 'state': 'Maharashtra',
      });
      final b = PincodeData.fromJson(411001, {
        'district': 'Pune', 'block': 'Pune City', 'state': 'Maharashtra',
      });
      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
    });

    test('toString includes pincode and state', () {
      final d = PincodeData.fromJson(411001, {
        'district': 'Pune', 'block': 'Pune City', 'state': 'Maharashtra',
      });
      expect(d.toString(), contains('411001'));
      expect(d.toString(), contains('Maharashtra'));
    });
  });
}
