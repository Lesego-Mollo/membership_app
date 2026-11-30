import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'data/datasources/asset_data_source.dart';
import 'data/datasources/local_store.dart';
import 'data/repositories/membership_repository_impl.dart';
import 'data/repositories/user_repository_impl.dart';

/// Entry point. This is the one place where the real classes are created
/// and connected ("wired") together.
Future<void> main() async {
  // Needed before using plugins such as SharedPreferences in main().
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();
  final assets = AssetDataSource(rootBundle);
  final store = LocalStore(prefs);

  runApp(
    MembershipApp(
      userRepository: UserRepositoryImpl(assets: assets, store: store),
      membershipRepository: MembershipRepositoryImpl(assets: assets),
    ),
  );
}
