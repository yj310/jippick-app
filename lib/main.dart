import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'data/providers.dart';
import 'data/sample/sample_data.dart';
import 'data/user_data_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // 담은 질문, 메모, 물어봤는지, 방문 후보를 기기에서 읽어 와요.
  final store = await PrefsUserDataStore.load(initial: SampleSet.demo.userData);
  runApp(ProviderScope(overrides: [userDataStoreProvider.overrideWithValue(store)], child: const JippickApp()));
}
