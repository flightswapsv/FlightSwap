import '../../../auth/data/repositories/auth_repository.dart';
import '../../../flight/data/models/flight_model.dart';
import '../datasources/history_remote_data_source.dart';

class HistoryRepository {
  HistoryRepository(this.authRepository)
    : _remote = HistoryRemoteDataSource(() => authRepository.token);

  final AuthRepository authRepository;
  final HistoryRemoteDataSource _remote;

  Future<List<FlightModel>> getHistoryTrips() async {
    final result = await _remote.getHistoryTrips();
    return result
        .map((e) => FlightModel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }
}
