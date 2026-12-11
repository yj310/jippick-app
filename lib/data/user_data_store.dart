import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'models/question.dart';
import 'sample/sample_data.dart';

/// 사용자가 만든 것을 기기에 두는 곳. 앱을 다시 켜도 남아요.
abstract interface class UserDataStore {
  /// 지금 값. 앱을 켤 때 한 번 읽어 둔 것.
  UserData get current;

  Future<void> write(UserData data);
}

/// 처음 켰을 때의 값. 예시 화면처럼 청운하우스 302호가 방문 후보에 있어요.
const initialUserData = UserData(savedIds: SampleData.initialSavedIds, questions: []);

class MemoryUserDataStore implements UserDataStore {
  MemoryUserDataStore([this.current = initialUserData]);

  @override
  UserData current;

  @override
  Future<void> write(UserData data) async => current = data;
}

class PrefsUserDataStore implements UserDataStore {
  PrefsUserDataStore._(this._prefs, this.current);

  static const _key = 'jippick.userData.v1';

  final SharedPreferences _prefs;

  @override
  UserData current;

  static Future<PrefsUserDataStore> load() async {
    final prefs = await SharedPreferences.getInstance();
    var data = initialUserData;
    final raw = prefs.getString(_key);
    if (raw != null) {
      try {
        data = UserData.fromJson((jsonDecode(raw) as Map).cast<String, Object?>());
      } on Object {
        // 읽을 수 없는 값이면 처음 값으로 시작해요.
      }
    }
    return PrefsUserDataStore._(prefs, data);
  }

  @override
  Future<void> write(UserData data) async {
    current = data;
    await _prefs.setString(_key, jsonEncode(data.toJson()));
  }
}
