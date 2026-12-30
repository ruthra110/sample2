import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AccessibilityPreferences {
  const AccessibilityPreferences({
    this.textScaleFactor = 1.25,
    this.highContrast = false,
    this.voiceAssistanceEnabled = true,
  });

  static const textScaleChoices = [1.0, 1.15, 1.25];

  final double textScaleFactor;
  final bool highContrast;
  final bool voiceAssistanceEnabled;

  factory AccessibilityPreferences.fromJson(Object? value) {
    if (value is! Map<String, dynamic>) {
      throw const FormatException('Saved accessibility settings are invalid.');
    }

    final scaleValue = value['textScaleFactor'];
    final highContrast = value['highContrast'];
    final voiceAssistanceEnabled = value['voiceAssistanceEnabled'];
    if (scaleValue is! num ||
        !textScaleChoices.contains(scaleValue.toDouble()) ||
        highContrast is! bool ||
        voiceAssistanceEnabled is! bool) {
      throw const FormatException('Saved accessibility settings are invalid.');
    }

    return AccessibilityPreferences(
      textScaleFactor: scaleValue.toDouble(),
      highContrast: highContrast,
      voiceAssistanceEnabled: voiceAssistanceEnabled,
    );
  }

  AccessibilityPreferences copyWith({
    double? textScaleFactor,
    bool? highContrast,
    bool? voiceAssistanceEnabled,
  }) {
    return AccessibilityPreferences(
      textScaleFactor: textScaleFactor ?? this.textScaleFactor,
      highContrast: highContrast ?? this.highContrast,
      voiceAssistanceEnabled:
          voiceAssistanceEnabled ?? this.voiceAssistanceEnabled,
    );
  }

  Map<String, Object> toJson() => {
    'textScaleFactor': textScaleFactor,
    'highContrast': highContrast,
    'voiceAssistanceEnabled': voiceAssistanceEnabled,
  };
}

class AccessibilityPreferencesStorage {
  static const _settingsKey = 'sleep_pilot.accessibility_settings.v1';

  Future<AccessibilityPreferences> load() async {
    final preferences = await SharedPreferences.getInstance();
    final json = preferences.getString(_settingsKey);
    if (json == null) return const AccessibilityPreferences();

    return AccessibilityPreferences.fromJson(jsonDecode(json));
  }

  Future<void> save(AccessibilityPreferences settings) async {
    final preferences = await SharedPreferences.getInstance();
    final saved = await preferences.setString(
      _settingsKey,
      jsonEncode(settings.toJson()),
    );
    if (!saved) {
      throw StateError('Accessibility settings could not be saved.');
    }
  }
}

class AccessibilityPreferencesController extends ChangeNotifier {
  AccessibilityPreferencesController({AccessibilityPreferencesStorage? storage})
    : _storage = storage ?? AccessibilityPreferencesStorage();

  final AccessibilityPreferencesStorage _storage;
  AccessibilityPreferences _preferences = const AccessibilityPreferences();
  String? loadError;

  AccessibilityPreferences get preferences => _preferences;

  Future<void> load() async {
    try {
      _preferences = await _storage.load();
      loadError = null;
    } on PlatformException catch (error) {
      loadError =
          'Accessibility preferences could not be loaded: '
          '${error.message ?? error.code}';
    } on FormatException catch (error) {
      loadError = 'Accessibility preferences could not be loaded: $error';
    }
    notifyListeners();
  }

  Future<void> update(AccessibilityPreferences preferences) async {
    await _storage.save(preferences);
    _preferences = preferences;
    loadError = null;
    notifyListeners();
  }
}

class AccessibilityPreferencesScope
    extends InheritedNotifier<AccessibilityPreferencesController> {
  const AccessibilityPreferencesScope({
    super.key,
    required AccessibilityPreferencesController controller,
    required super.child,
  }) : super(notifier: controller);

  static AccessibilityPreferencesController of(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<AccessibilityPreferencesScope>();
    if (scope == null) {
      throw FlutterError(
        'AccessibilityPreferencesScope is missing from this context.',
      );
    }
    return scope.notifier!;
  }
}
