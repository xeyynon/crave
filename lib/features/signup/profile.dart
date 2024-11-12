import 'dart:convert';

import 'package:flutter/widgets.dart';

import '../../core/storage/local_store.dart';
import '../../data/campus.dart';

/// What sign-up keeps. There is deliberately no password field: the
/// password is never stored anywhere.
@immutable
class SavedProfile {
  const SavedProfile({
    required this.name,
    required this.email,
    required this.rollNumber,
    required this.hostel,
  });

  final String name;
  final String email;
  final String rollNumber;
  final String hostel;

  String get firstName => name.trim().split(RegExp(r'\s+')).first;

  Map<String, Object?> toJson() => {
    'name': name,
    'email': email,
    'rollNumber': rollNumber,
    'hostel': hostel,
  };

  static SavedProfile fromJson(Map<String, Object?> j) {
    final hostel = j['hostel']! as String;
    if (!Hostels.all.contains(hostel)) {
      throw FormatException('unknown hostel $hostel');
    }
    return SavedProfile(
      name: j['name']! as String,
      email: j['email']! as String,
      rollNumber: j['rollNumber']! as String,
      hostel: hostel,
    );
  }
}

/// Holds the saved sign-up details, if any, and keeps them in the store.
class ProfileController extends ChangeNotifier {
  ProfileController({this._store}) {
    final raw = _store?.read(StoreKeys.profile);
    if (raw == null) return;
    try {
      _profile = SavedProfile.fromJson(
        (jsonDecode(raw) as Map).cast<String, Object?>(),
      );
    } catch (e) {
      debugPrint('Ignoring unreadable saved profile: $e');
    }
  }

  final LocalStore? _store;
  SavedProfile? _profile;

  SavedProfile? get profile => _profile;

  Future<void> save(SavedProfile profile) async {
    _profile = profile;
    notifyListeners();
    await _store?.write(StoreKeys.profile, jsonEncode(profile.toJson()));
  }

  /// Removes the details from this browser.
  Future<void> forget() async {
    _profile = null;
    notifyListeners();
    await _store?.delete(StoreKeys.profile);
  }
}

class ProfileScope extends InheritedNotifier<ProfileController> {
  const ProfileScope({
    super.key,
    required ProfileController profile,
    required super.child,
  }) : super(notifier: profile);

  static ProfileController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<ProfileScope>();
    assert(scope != null, 'No ProfileScope above this widget');
    return scope!.notifier!;
  }
}
