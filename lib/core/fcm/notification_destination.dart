import 'dart:convert';

sealed class NotificationDestination {
  const NotificationDestination();

  static NotificationDestination? fromData(
    Map<String, dynamic> data, {
    String? title,
  }) {
    int? id(String key) {
      final value = int.tryParse('${data[key] ?? ''}');
      return value != null && value > 0 ? value : null;
    }

    final registrationId = id('registrationId');
    final postingId = id('postingId');
    final kind = data['type']?.toString().trim().toUpperCase();
    final notificationTitle = (data['title'] ?? title)?.toString().trim();
    if (kind == 'PASS_CERTIFICATION_APPROVED') {
      return registrationId == null ? null : CardNotification(registrationId);
    }
    if (kind == 'PASS_CERTIFICATION_REJECTED') {
      return registrationId == null
          ? null
          : RejectionNotification(registrationId);
    }
    if (notificationTitle == '합격 인증 승인') {
      return registrationId == null ? null : CardNotification(registrationId);
    }
    if (notificationTitle == '합격 인증 반려') {
      return registrationId == null
          ? null
          : RejectionNotification(registrationId);
    }
    if (registrationId != null) {
      return CertificationNotification(registrationId);
    }
    return postingId == null
        ? null
        : PostingNotification(postingId, id('stageId'));
  }

  static NotificationDestination? fromPayload(String? payload) {
    if (payload == null) return null;
    final postingId = int.tryParse(payload);
    if (postingId != null && postingId > 0) {
      return PostingNotification(postingId, null);
    }
    try {
      final data = jsonDecode(payload);
      return data is Map<String, dynamic> ? fromData(data) : null;
    } on FormatException {
      return null;
    }
  }
}

final class PostingNotification extends NotificationDestination {
  const PostingNotification(this.postingId, this.stageId);
  final int postingId;
  final int? stageId;
}

final class CardNotification extends NotificationDestination {
  const CardNotification(this.registrationId);
  final int registrationId;
}

final class RejectionNotification extends NotificationDestination {
  const RejectionNotification(this.registrationId);
  final int registrationId;
}

/// 등록 ID만 담긴 알림은 서버의 최신 인증 상태로 이동 경로를 결정한다.
final class CertificationNotification extends NotificationDestination {
  const CertificationNotification(this.registrationId);
  final int registrationId;
}
