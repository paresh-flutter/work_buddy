import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

part 'notification_event.dart';
part 'notification_state.dart';

class NotificationBloc extends Bloc<NotificationEvent, NotificationState> {
  NotificationBloc() : super(NotificationInitial()) {
    on<SendNotificationEvent>(_onSendNotification);
    on<GetNotificationsEvent>(_onGetNotifications);
    on<MarkAsReadEvent>(_onMarkAsRead);
  }

  Future<void> _onSendNotification(
    SendNotificationEvent event,
    Emitter<NotificationState> emit,
  ) async {
    emit(NotificationLoading());
    
    try {
      // Mock notification sending
      await Future.delayed(const Duration(seconds: 1));
      emit(NotificationSent());
    } catch (e) {
      emit(NotificationError(e.toString()));
    }
  }

  Future<void> _onGetNotifications(
    GetNotificationsEvent event,
    Emitter<NotificationState> emit,
  ) async {
    emit(NotificationLoading());
    
    try {
      // Mock notifications
      final notifications = [
        {
          'id': '1',
          'title': 'New Task Assigned',
          'body': 'You have been assigned a new task',
          'timestamp': DateTime.now().subtract(const Duration(hours: 1)),
          'isRead': false,
        },
        {
          'id': '2',
          'title': 'Leave Request Approved',
          'body': 'Your leave request has been approved',
          'timestamp': DateTime.now().subtract(const Duration(hours: 2)),
          'isRead': true,
        },
      ];
      
      emit(NotificationLoaded(notifications));
    } catch (e) {
      emit(NotificationError(e.toString()));
    }
  }

  Future<void> _onMarkAsRead(
    MarkAsReadEvent event,
    Emitter<NotificationState> emit,
  ) async {
    try {
      // Mock marking as read
      await Future.delayed(const Duration(milliseconds: 500));
      emit(NotificationMarkedAsRead(event.notificationId));
    } catch (e) {
      emit(NotificationError(e.toString()));
    }
  }
}
