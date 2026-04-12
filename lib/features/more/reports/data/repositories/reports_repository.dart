import '../../../../auth/data/repositories/auth_repository.dart';
import '../datasources/reports_remote_data_source.dart';
import '../models/report_model.dart';

class ReportsRepository {
  ReportsRepository(AuthRepository authRepository)
    : _remote = ReportsRemoteDataSource(() => authRepository.token);

  final ReportsRemoteDataSource _remote;

  Future<void> submitReport({
    required int reportedUserId,
    required String reason,
    String? details,
  }) {
    return _remote.submitReport(
      reportedUserId: reportedUserId,
      reason: reason,
      details: details,
    );
  }

  Future<List<ReportModel>> getMyReports() async {
    final items = await _remote.getMyReports();
    return items.map(ReportModel.fromJson).toList();
  }
}
