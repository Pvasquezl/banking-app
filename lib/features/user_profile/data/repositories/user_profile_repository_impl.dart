import '../../domain/entities/user_profile.dart';
import '../../domain/repositories/user_profile_repository.dart';
import '../data_sources/user_profile_data_source.dart';
import '../models/user_profile_model.dart';

class UserProfileRepositoryImpl implements UserProfileRepository {
  const UserProfileRepositoryImpl(this._dataSource, this._storageBucket);

  final UserProfileDataSource _dataSource;

  /// Bucket de Firebase Storage del proyecto, contra el que se valida la fotografía.
  final String? _storageBucket;

  @override
  Stream<UserProfileSnapshot> watchProfile(String uid) => _dataSource
      .watch(uid)
      .map((raw) => profileFromSnapshot(raw, storageBucket: _storageBucket));
}
