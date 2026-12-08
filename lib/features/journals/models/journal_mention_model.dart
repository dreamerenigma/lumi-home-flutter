class JournalMention {
  final String userId;
  final String displayName;
  final String username;
  final int start;
  final int end;

  const JournalMention({
    required this.userId,
    required this.displayName,
    required this.username,
    required this.start,
    required this.end,
  });

  factory JournalMention.fromMap(Map<String, dynamic> data) {
    return JournalMention(
      userId: data['userId']?.toString() ?? '',
      displayName: data['displayName']?.toString() ?? '',
      username: data['username']?.toString() ?? '',
      start: (data['start'] as num?)?.toInt() ?? 0,
      end: (data['end'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'displayName': displayName,
      'username': username,
      'start': start,
      'end': end,
    };
  }
}
