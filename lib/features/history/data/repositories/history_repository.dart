import '../../../auth/data/repositories/auth_repository.dart';
import '../datasources/history_remote_data_source.dart';
import '../models/history_model.dart';

class HistoryRepository {
  HistoryRepository(this.authRepository)
    : _remote = HistoryRemoteDataSource(() => authRepository.token);

  final AuthRepository authRepository;
  final HistoryRemoteDataSource _remote;

  Future<List<HistoryModel>> getHistoryTrips() async {
    final result = await _remote.getHistoryTrips();
    return result
        .map((e) => HistoryModel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }
}
