import '../../../../auth/data/repositories/auth_repository.dart';
import '../datasources/reports_remote_data_source.dart';
import '../models/report_model.dart';

typedef ReportPage = ({List<ReportModel> items, int currentPage, int lastPage});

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

  Future<ReportPage> getMyReports({int page = 1}) async {
    final result = await _remote.getMyReports(page: page);
    return (
      items: result.items.map(ReportModel.fromJson).toList(),
      currentPage: result.currentPage,
      lastPage: result.lastPage,
    );
  }
}
