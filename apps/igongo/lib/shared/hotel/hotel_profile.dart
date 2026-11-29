// The hotel's public profile the guest apps read from the server's public
// settings (the "hotel" section the super admin edits). The Home footer uses it
// for the address, the front desk number and the guest Wi-Fi line.

/// The hotel details guests see. Empty strings mean "not set by the super admin".
class HotelProfile {
  /// Creates a profile from its fields.
  const HotelProfile({
    required this.address,
    required this.phone,
    required this.wifiNetwork,
    required this.wifiPassword,
  });

  /// The profile used until the server answers, or when it cannot be reached.
  /// Every field is empty, so the footer hides the lines that need a value.
  static const HotelProfile empty = HotelProfile(address: '', phone: '', wifiNetwork: '', wifiPassword: '');

  /// The hotel's street address.
  final String address;

  /// The front desk phone number as the super admin typed it.
  final String phone;

  /// The guest Wi-Fi network name ("" hides the Wi-Fi line).
  final String wifiNetwork;

  /// The guest Wi-Fi password ("" for an open network).
  final String wifiPassword;

  /// Reads the hotel section of the public settings. Missing or non-text values become "".
  factory HotelProfile.fromJson(Map<String, dynamic> json) {
    // Step 1: read a text field, treating anything else as not set.
    String text(String key) => json[key] is String ? json[key] as String : '';
    // Step 2: build the profile from the section's fields.
    return HotelProfile(
      address: text('address'),
      phone: text('phone'),
      wifiNetwork: text('wifiNetwork'),
      wifiPassword: text('wifiPassword'),
    );
  }

  /// True when the super admin has set a Wi-Fi network, so the footer shows the line.
  bool get hasWifi => wifiNetwork.trim().isNotEmpty;
}
