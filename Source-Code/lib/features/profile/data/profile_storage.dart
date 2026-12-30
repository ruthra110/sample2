import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class UserProfile {
  const UserProfile({
    required this.name,
    required this.age,
    required this.email,
    required this.phoneNumber,
    this.photoBase64,
  });

  const UserProfile.empty()
    : name = '',
      age = '',
      email = '',
      phoneNumber = '',
      photoBase64 = null;

  final String name;
  final String age;
  final String email;
  final String phoneNumber;
  final String? photoBase64;

  factory UserProfile.fromJson(Object? value) {
    if (value is! Map<String, dynamic>) {
      throw const FormatException('Saved profile must be a JSON object.');
    }

    String readString(String key) {
      final field = value[key];
      if (field is! String) {
        throw FormatException('Saved profile field "$key" is invalid.');
      }
      return field;
    }

    final photo = value['photoBase64'];
    if (photo != null && photo is! String) {
      throw const FormatException('Saved profile photo is invalid.');
    }
    if (photo is String) {
      base64Decode(photo);
    }

    return UserProfile(
      name: readString('name'),
      age: readString('age'),
      email: readString('email'),
      phoneNumber: readString('phoneNumber'),
      photoBase64: photo as String?,
    );
  }

  Map<String, Object?> toJson() => {
    'name': name,
    'age': age,
    'email': email,
    'phoneNumber': phoneNumber,
    'photoBase64': photoBase64,
  };

  UserProfile copyWith({
    String? name,
    String? age,
    String? email,
    String? phoneNumber,
    String? photoBase64,
  }) {
    return UserProfile(
      name: name ?? this.name,
      age: age ?? this.age,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      photoBase64: photoBase64 ?? this.photoBase64,
    );
  }
}

class ProfileStorage {
  static const _profileKey = 'sleep_pilot.profile.v1';

  Future<UserProfile> load() async {
    final preferences = await SharedPreferences.getInstance();
    final json = preferences.getString(_profileKey);
    if (json == null) return const UserProfile.empty();

    return UserProfile.fromJson(jsonDecode(json));
  }

  Future<void> save(UserProfile profile) async {
    final preferences = await SharedPreferences.getInstance();
    final saved = await preferences.setString(
      _profileKey,
      jsonEncode(profile.toJson()),
    );
    if (!saved) {
      throw StateError('The profile could not be saved on this device.');
    }
  }
}
