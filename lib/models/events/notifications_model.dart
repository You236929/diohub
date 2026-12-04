/// The `subject.type` values used by GitHub's notifications REST API.
enum SubjectType {
  ISSUE,
  PULL_REQUEST,
  DISCUSSION,
  COMMIT,
  RELEASE,
  REPOSITORY_VULNERABILITY_ALERT,
  UNKNOWN;

  static SubjectType parse(final String? raw) {
    switch (raw) {
      case 'Issue':
        return SubjectType.ISSUE;
      case 'PullRequest':
        return SubjectType.PULL_REQUEST;
      case 'Discussion':
        return SubjectType.DISCUSSION;
      case 'Commit':
        return SubjectType.COMMIT;
      case 'Release':
        return SubjectType.RELEASE;
      case 'RepositoryVulnerabilityAlert':
        return SubjectType.REPOSITORY_VULNERABILITY_ALERT;
      default:
        return SubjectType.UNKNOWN;
    }
  }
}

/// Reference to the repository a notification belongs to.
class NotificationRepository {
  const NotificationRepository({
    this.id,
    this.fullName,
    this.name,
    this.ownerLogin,
    this.private,
    this.url,
  });

  factory NotificationRepository.fromJson(final Map<String, dynamic> json) {
    final Map<String, dynamic> owner =
        (json['owner'] as Map<String, dynamic>?) ?? <String, dynamic>{};
    return NotificationRepository(
      id: (json['id'] as num?)?.toInt(),
      fullName: json['full_name'] as String?,
      name: json['name'] as String?,
      ownerLogin: owner['login'] as String?,
      private: json['private'] as bool?,
      url: json['url'] as String?,
    );
  }

  final int? id;
  final String? fullName;
  final String? name;
  final String? ownerLogin;
  final bool? private;
  final String? url;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'full_name': fullName,
        'name': name,
        'owner': <String, dynamic>{'login': ownerLogin},
        'private': private,
        'url': url,
      };
}

/// The `subject` object of a notification.
class NotificationSubject {
  const NotificationSubject({
    this.title,
    this.url,
    this.latestCommentUrl,
    this.type,
  });

  factory NotificationSubject.fromJson(final Map<String, dynamic> json) =>
      NotificationSubject(
        title: json['title'] as String?,
        url: json['url'] as String?,
        latestCommentUrl: json['latest_comment_url'] as String?,
        type: SubjectType.parse(json['type'] as String?),
      );

  final String? title;
  final String? url;
  final String? latestCommentUrl;
  final SubjectType? type;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'title': title,
        'url': url,
        'latest_comment_url': latestCommentUrl,
        'type': type?.name,
      };
}

/// A single row of `GET /notifications`.
class NotificationModel {
  NotificationModel({
    this.id,
    this.unread,
    this.reason,
    this.updatedAt,
    this.lastReadAt,
    this.subject,
    this.repository,
    this.url,
  });

  factory NotificationModel.fromJson(final Map<String, dynamic> json) {
    final Map<String, dynamic>? subject =
        json['subject'] as Map<String, dynamic>?;
    final Map<String, dynamic>? repository =
        json['repository'] as Map<String, dynamic>?;
    return NotificationModel(
      id: json['id'] as String?,
      unread: json['unread'] as bool?,
      reason: json['reason'] as String?,
      updatedAt: _parseDate(json['updated_at']),
      lastReadAt: _parseDate(json['last_read_at']),
      subject:
          subject == null ? null : NotificationSubject.fromJson(subject),
      repository: repository == null
          ? null
          : NotificationRepository.fromJson(repository),
      url: json['url'] as String?,
    );
  }

  static DateTime? _parseDate(final dynamic value) =>
      value is String ? DateTime.tryParse(value) : null;

  final String? id;

  /// Mutable: the UI flips it locally after marking a thread as read.
  bool? unread;

  final String? reason;
  final DateTime? updatedAt;
  final DateTime? lastReadAt;
  final NotificationSubject? subject;
  final NotificationRepository? repository;
  final String? url;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'unread': unread,
        'reason': reason,
        'updated_at': updatedAt?.toIso8601String(),
        'last_read_at': lastReadAt?.toIso8601String(),
        'subject': subject?.toJson(),
        'repository': repository?.toJson(),
        'url': url,
      };
}
