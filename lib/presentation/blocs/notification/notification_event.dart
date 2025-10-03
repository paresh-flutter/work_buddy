part of 'notification_bloc.dart';

abstract class NotificationEvent extends Equatable {
  const NotificationEvent();

  @override
  List<Object> get props => [];
}

class SendNotificationEvent extends NotificationEvent {
  final String title;
  final String body;
  final String userId;

  const SendNotificationEvent({
    required this.title,
    required this.body,
    required this.userId,
  });

  @override
  List<Object> get props => [title, body, userId];
}

class GetNotificationsEvent extends NotificationEvent {
  final String userId;

  const GetNotificationsEvent(this.userId);

  @override
  List<Object> get props => [userId];
}

class MarkAsReadEvent extends NotificationEvent {
  final String notificationId;

  const MarkAsReadEvent(this.notificationId);

  @override
  List<Object> get props => [notificationId];
}
