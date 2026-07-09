import '../../../auth/data/repositories/auth_repository.dart';
import '../../../flight/data/models/flight_model.dart';
import '../datasources/favorite_remote_data_source.dart';

class FavoriteRepository {
  FavoriteRepository(this.authRepository)
    : _remote = FavoriteRemoteDataSource(() => authRepository.token);

  final AuthRepository authRepository;
  final FavoriteRemoteDataSource _remote;

  Future<List<FlightModel>> getFavoriteTrips() async {
    final result = await _remote.getFavoriteTrips();
    return result
        .map((e) => FlightModel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }
}
