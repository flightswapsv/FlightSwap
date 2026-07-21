import '../../../../auth/data/repositories/auth_repository.dart';
import '../datasources/reports_remote_data_source.dart';
import '../models/report_model.dart';

typedef ReportPage = ({
  List<ReportModel> items,
  int currentPage,
  int lastPage,
  int total,
});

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
      total: result.total,
    );
  }

  Future<int> getReportsCount() async {
    final result = await getMyReports(page: 1);
    if (result.total > 0) return result.total;
    return result.items.length;
  }
}
