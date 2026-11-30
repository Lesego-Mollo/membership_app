import 'dart:convert';

import 'package:flutter/services.dart';

import '../../core/constants/asset_paths.dart';
import '../../domain/models/membership.dart';
import '../../domain/models/user.dart';

/// Reads the JSON files that ship inside the app.
class AssetDataSource {
  const AssetDataSource(this._bundle);

  /// The bundle is passed in (instead of always using `rootBundle`)
  /// so tests can supply their own.
  final AssetBundle _bundle;

  Future<List<User>> loadUsers() async {
    final items = await _loadList(AssetPaths.users);
    return items
        .map((item) => User.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<List<Membership>> loadMemberships() async {
    final items = await _loadList(AssetPaths.memberships);
    return items
        .map((item) => Membership.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<List<dynamic>> _loadList(String path) async {
    final text = await _bundle.loadString(path);
    return jsonDecode(text) as List<dynamic>;
  }
}
