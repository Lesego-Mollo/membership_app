import '../../domain/models/membership.dart';
import '../../domain/repositories/membership_repository.dart';
import '../datasources/asset_data_source.dart';

/// Loads tiers from `memberships.json`. They never change while the app
/// runs, load them once and keep them in memory.
class MembershipRepositoryImpl implements MembershipRepository {
  MembershipRepositoryImpl({required this._assets});

  final AssetDataSource _assets;
  List<Membership>? _cache;

  @override
  Future<List<Membership>> getMemberships() async {
    return _cache ??= await _assets.loadMemberships();
  }

  @override
  Future<Membership?> findById(String id) async {
    final memberships = await getMemberships();
    for (final membership in memberships) {
      if (membership.id == id) return membership;
    }
    return null;
  }
}
