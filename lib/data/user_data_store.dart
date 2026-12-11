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

/// Figma 예시 화면의 처음 값. 청운하우스 302호만 방문 후보에 있어요. 테스트의 기본값이에요.
final initialUserData = SampleSet.figma.userData;

class MemoryUserDataStore implements UserDataStore {
  MemoryUserDataStore([UserData? initial]) : current = initial ?? initialUserData;

  @override
  UserData current;

  @override
  Future<void> write(UserData data) async => current = data;
}

class PrefsUserDataStore implements UserDataStore {
  PrefsUserDataStore._(this._prefs, this.current);

  /// v2: 예시 데이터를 늘리면서 처음 값이 바뀌었어요.
  static const _key = 'jippick.userData.v2';

  final SharedPreferences _prefs;

  @override
  UserData current;

  /// 저장된 것이 없으면 [initial]로 시작해요.
  static Future<PrefsUserDataStore> load({required UserData initial}) async {
    final prefs = await SharedPreferences.getInstance();
    var data = initial;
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
