/// Target selector for transactional or campaign SMS delivery.
class ZenbaseSmsTarget {
  /// Single destination phone number.
  final String? phone;

  /// Multiple destination phone numbers.
  final List<String>? phones;

  /// Single tenant user UUID (`auth_users.id`).
  final String? userId;

  /// Multiple tenant user UUIDs.
  final List<String>? userIds;

  /// Target all active tenant users with a phone number.
  final bool allUsers;

  /// Creates a [ZenbaseSmsTarget].
  const ZenbaseSmsTarget({
    this.phone,
    this.phones,
    this.userId,
    this.userIds,
    this.allUsers = false,
  });

  /// Serializes this target into the JSON structure expected by `/api/v1/sms/*`.
  Map<String, dynamic> toJson() => {
        if (phone != null) 'phone': phone,
        if (phones != null) 'phones': phones,
        if (userId != null) 'user_id': userId,
        if (userIds != null) 'user_ids': userIds,
        if (allUsers) 'all_users': true,
      };
}

/// Summary of an asynchronous bulk SMS campaign.
class ZenbaseSmsCampaign {
  /// Campaign UUID.
  final String id;

  /// Campaign display name.
  final String name;

  /// Message purpose (`transactional` or `marketing`).
  final String purpose;

  /// Effective Sender ID used for delivery.
  final String senderId;

  /// Campaign lifecycle status.
  final String status;

  /// Total targeted recipients.
  final int recipientsCount;

  /// Successfully delivered recipients.
  final int sentCount;

  /// Failed recipients.
  final int failedCount;

  /// Skipped/suppressed recipients.
  final int skippedCount;

  /// Credits billed so far.
  final int creditsCharged;

  /// Creates a [ZenbaseSmsCampaign].
  const ZenbaseSmsCampaign({
    required this.id,
    required this.name,
    required this.purpose,
    required this.senderId,
    required this.status,
    required this.recipientsCount,
    required this.sentCount,
    required this.failedCount,
    required this.skippedCount,
    required this.creditsCharged,
  });

  /// Parses a [ZenbaseSmsCampaign] from JSON.
  factory ZenbaseSmsCampaign.fromJson(Map<String, dynamic> json) {
    return ZenbaseSmsCampaign(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      purpose: (json['purpose'] ?? 'marketing').toString(),
      senderId: (json['sender_id'] ?? '').toString(),
      status: (json['status'] ?? 'queued').toString(),
      recipientsCount: (json['recipients_count'] as num?)?.toInt() ?? 0,
      sentCount: (json['sent_count'] as num?)?.toInt() ?? 0,
      failedCount: (json['failed_count'] as num?)?.toInt() ?? 0,
      skippedCount: (json['skipped_count'] as num?)?.toInt() ?? 0,
      creditsCharged: (json['credits_charged'] as num?)?.toInt() ?? 0,
    );
  }
}

/// Opt-out / STOP suppression entry.
class ZenbaseSmsSuppression {
  /// Record UUID.
  final String id;

  /// Normalized E.164 phone number.
  final String phone;

  /// Optional opt-out reason.
  final String? reason;

  /// Creates a [ZenbaseSmsSuppression].
  const ZenbaseSmsSuppression({
    required this.id,
    required this.phone,
    this.reason,
  });

  /// Parses a [ZenbaseSmsSuppression] from JSON.
  factory ZenbaseSmsSuppression.fromJson(Map<String, dynamic> json) {
    return ZenbaseSmsSuppression(
      id: (json['id'] ?? '').toString(),
      phone: (json['phone'] ?? '').toString(),
      reason: json['reason'] as String?,
    );
  }
}
