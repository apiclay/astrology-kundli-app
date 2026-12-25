/// Preset city coordinates for 1-tap birth place selection.
class CityPreset {
  const CityPreset({
    required this.name,
    required this.lat,
    required this.lon,
  });

  final String name;
  final double lat;
  final double lon;

  static const List<CityPreset> defaults = [
    CityPreset(name: 'New Delhi, India', lat: 28.6139, lon: 77.2090),
    CityPreset(name: 'Mumbai, India', lat: 19.0760, lon: 72.8777),
    CityPreset(name: 'Bengaluru, India', lat: 12.9716, lon: 77.5946),
    CityPreset(name: 'Varanasi, India', lat: 25.3176, lon: 82.9739),
    CityPreset(name: 'Jaipur, India', lat: 26.9124, lon: 75.7873),
    CityPreset(name: 'London, UK', lat: 51.5072, lon: -0.1276),
    CityPreset(name: 'New York, USA', lat: 40.7128, lon: -74.0060),
    CityPreset(name: 'San Francisco, USA', lat: 37.7749, lon: -122.4194),
  ];
}

/// Immutable Vedic birth profile used across all 40 ApiClay Astrology routes.
class BirthProfile {
  const BirthProfile({
    required this.name,
    required this.gender,
    required this.dob,
    required this.tob,
    required this.lat,
    required this.lon,
    required this.cityName,
    this.language = 'en',
  });

  final String name;
  final String gender;
  final String dob; // DD/MM/YYYY
  final String tob; // HH:MM (24-hour)
  final double lat;
  final double lon;
  final String cityName;
  final String language; // 'en' or 'hi'

  static const BirthProfile samplePrimary = BirthProfile(
    name: 'Aarav Sharma',
    gender: 'male',
    dob: '15/08/1990',
    tob: '10:30',
    lat: 28.6139,
    lon: 77.2090,
    cityName: 'New Delhi, India',
    language: 'en',
  );

  static const BirthProfile samplePartner = BirthProfile(
    name: 'Meera Iyer',
    gender: 'female',
    dob: '22/03/1992',
    tob: '14:45',
    lat: 19.0760,
    lon: 72.8777,
    cityName: 'Mumbai, India',
    language: 'en',
  );

  BirthProfile copyWith({
    String? name,
    String? gender,
    String? dob,
    String? tob,
    double? lat,
    double? lon,
    String? cityName,
    String? language,
  }) {
    return BirthProfile(
      name: name ?? this.name,
      gender: gender ?? this.gender,
      dob: dob ?? this.dob,
      tob: tob ?? this.tob,
      lat: lat ?? this.lat,
      lon: lon ?? this.lon,
      cityName: cityName ?? this.cityName,
      language: language ?? this.language,
    );
  }

  /// Standard JSON body payload accepted by ApiClay `@astrology` POST endpoints.
  Map<String, dynamic> toApiPayload() => {
        'name': name,
        'gender': gender,
        'dob': dob,
        'tob': tob,
        'lat': lat,
        'lon': lon,
        'language': language,
      };

  Map<String, dynamic> toJson() => {
        'name': name,
        'gender': gender,
        'dob': dob,
        'tob': tob,
        'lat': lat,
        'lon': lon,
        'cityName': cityName,
        'language': language,
      };

  factory BirthProfile.fromJson(Map<String, dynamic> json) {
    return BirthProfile(
      name: (json['name'] as String? ?? samplePrimary.name).trim(),
      gender: (json['gender'] as String? ?? 'male').trim(),
      dob: (json['dob'] as String? ?? samplePrimary.dob).trim(),
      tob: (json['tob'] as String? ?? samplePrimary.tob).trim(),
      lat: (json['lat'] as num?)?.toDouble() ?? samplePrimary.lat,
      lon: (json['lon'] as num?)?.toDouble() ?? samplePrimary.lon,
      cityName: (json['cityName'] as String? ?? samplePrimary.cityName).trim(),
      language: (json['language'] as String? ?? 'en').trim(),
    );
  }
}
