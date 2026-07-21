import 'package:flight_swap/features/auth/data/repositories/auth_repository.dart';
import '../datasources/notification_remote_data_source.dart';

class NotificationListRepository {
  NotificationListRepository(AuthRepository authRepository)
      : _remote = NotificationRemoteDataSource(() => authRepository.token);

  final NotificationRemoteDataSource _remote;

  Future<NotificationPagedResult> getNotifications({
    int page = 1,
    int perPage = 20,
  }) {
    return _remote.getNotifications(page: page, perPage: perPage);
  }

  Future<void> markAsRead(int notificationId) {
    return _remote.markAsRead(notificationId);
  }
}
