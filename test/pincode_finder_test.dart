import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:india_pincode_finder/india_pincode_finder.dart';

const _assetKey = 'packages/india_pincode_finder/assets/pincode.json';

const _fixture = {
  '411001': {'district': 'Pune', 'block': 'Pune City', 'state': 'Maharashtra'},
  '110006': {'district': 'North Delhi', 'block': 'NA', 'state': 'Delhi'},
};

void _installFixture() {
  final bytes = Uint8List.fromList(utf8.encode(jsonEncode(_fixture)));
  TestWidgetsFlutterBinding.ensureInitialized();
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMessageHandler('flutter/assets', (ByteData? message) async {
    final key = utf8.decode(message!.buffer.asUint8List());
    if (key == _assetKey) {
      return ByteData.view(bytes.buffer);
    }
    return null;
  });
}

void main() {
  setUp(() {
    _installFixture();
    IndiaPincodeFinder.clearCache();
  });

  test('lookup before init throws StateError', () {
    expect(() => IndiaPincodeFinder.pinToAddress(411001),
        throwsA(isA<StateError>()));
  });

  test('not found returns null after init', () async {
    await IndiaPincodeFinder.init();
    expect(IndiaPincodeFinder.pinToAddress(999999), isNull);
    expect(IndiaPincodeFinder.pinToState(999999), isNull);
    expect(IndiaPincodeFinder.pinToDistrict(999999), isNull);
    expect(IndiaPincodeFinder.pinToTaluka(999999), isNull);
  });

  test('out-of-range pincode returns null', () async {
    await IndiaPincodeFinder.init();
    expect(IndiaPincodeFinder.pinToAddress(99999), isNull);  // 5 digits
    expect(IndiaPincodeFinder.pinToAddress(1000000), isNull); // 7 digits
  });

  test('known pincode returns full typed record', () async {
    await IndiaPincodeFinder.init();
    final addr = IndiaPincodeFinder.pinToAddress(411001);
    expect(addr, isNotNull);
    expect(addr!.district, 'Pune');
    expect(addr.block, 'Pune City');
    expect(addr.state, 'Maharashtra');
    expect(addr.pincode, 411001);
  });

  test('scalar getters return matching fields', () async {
    await IndiaPincodeFinder.init();
    expect(IndiaPincodeFinder.pinToState(411001), 'Maharashtra');
    expect(IndiaPincodeFinder.pinToDistrict(411001), 'Pune');
    expect(IndiaPincodeFinder.pinToTaluka(411001), 'Pune City');
  });

  test('NA block is returned verbatim, not null', () async {
    await IndiaPincodeFinder.init();
    expect(IndiaPincodeFinder.pinToTaluka(110006), 'NA');
  });

  test('init is idempotent and sets isInitialized', () async {
    expect(IndiaPincodeFinder.isInitialized, isFalse);
    await IndiaPincodeFinder.init();
    await IndiaPincodeFinder.init(); // no throw, no reload error
    expect(IndiaPincodeFinder.isInitialized, isTrue);
  });

  test('clearCache resets initialized state', () async {
    await IndiaPincodeFinder.init();
    IndiaPincodeFinder.clearCache();
    expect(IndiaPincodeFinder.isInitialized, isFalse);
    expect(() => IndiaPincodeFinder.pinToAddress(411001),
        throwsA(isA<StateError>()));
  });

  test('concurrent init calls resolve and load once', () async {
    await Future.wait([
      IndiaPincodeFinder.init(),
      IndiaPincodeFinder.init(),
      IndiaPincodeFinder.init(),
    ]);
    expect(IndiaPincodeFinder.isInitialized, isTrue);
    expect(IndiaPincodeFinder.pinToState(411001), 'Maharashtra');
  });
}
