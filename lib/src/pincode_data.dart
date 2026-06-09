/// Immutable address record for a single Indian PIN code.
class PincodeData {
  /// The 6-digit PIN code this record describes.
  final int pincode;

  /// District name (e.g. `Pune`).
  final String district;

  /// Taluka / block name (e.g. `Pune City`). May be `"NA"` in source data.
  final String block;

  /// State name (e.g. `Maharashtra`).
  final String state;

  const PincodeData({
    required this.pincode,
    required this.district,
    required this.block,
    required this.state,
  });

  /// Builds a [PincodeData] from a raw JSON map for [pincode].
  ///
  /// Missing string fields default to the empty string.
  factory PincodeData.fromJson(int pincode, Map<String, dynamic> json) {
    return PincodeData(
      pincode: pincode,
      district: (json['district'] as String?) ?? '',
      block: (json['block'] as String?) ?? '',
      state: (json['state'] as String?) ?? '',
    );
  }

  /// Serializes the address fields (excludes [pincode], matching source shape).
  Map<String, dynamic> toJson() => {
        'district': district,
        'block': block,
        'state': state,
      };

  @override
  String toString() =>
      'PincodeData(pincode: $pincode, district: $district, '
      'block: $block, state: $state)';

  @override
  bool operator ==(Object other) =>
      other is PincodeData &&
      other.pincode == pincode &&
      other.district == district &&
      other.block == block &&
      other.state == state;

  @override
  int get hashCode => Object.hash(pincode, district, block, state);
}
