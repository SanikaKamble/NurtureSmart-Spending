class Challenge {
  final String id;
  final String title;
  final String description;
  final int points;
  final int durationDays;
  final String category;
  final DateTime createdAt;

  Challenge({
    required this.id,
    required this.title,
    required this.description,
    required this.points,
    required this.durationDays,
    required this.category,
    required this.createdAt,
  });

  factory Challenge.fromJson(Map<String, dynamic> json) {
    return Challenge(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      points: json['points'] as int,
      durationDays: json['duration_days'] as int,
      category: json['category'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
}

class UserChallenge {
  final String id;
  final String userId;
  final String challengeId;
  final String status; // 'active', 'completed', 'failed'
  final int progress;
  final int target;
  final DateTime startedAt;
  final DateTime? completedAt;
  final Challenge? challenge;

  UserChallenge({
    required this.id,
    required this.userId,
    required this.challengeId,
    required this.status,
    required this.progress,
    required this.target,
    required this.startedAt,
    this.completedAt,
    this.challenge,
  });

  factory UserChallenge.fromJson(Map<String, dynamic> json) {
    return UserChallenge(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      challengeId: json['challenge_id'] as String,
      status: json['status'] as String,
      progress: json['progress'] as int,
      target: json['target'] as int,
      startedAt: DateTime.parse(json['started_at'] as String),
      completedAt: json['completed_at'] != null
          ? DateTime.parse(json['completed_at'] as String)
          : null,
      challenge: json['challenges'] != null
          ? Challenge.fromJson(json['challenges'] as Map<String, dynamic>)
          : null,
    );
  }
}

