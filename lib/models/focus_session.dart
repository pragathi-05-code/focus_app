class FocusSession {
  final String subject;
  final int minutes;
  final DateTime endedAt;

  FocusSession({
    required this.subject,
    required this.minutes,
    required this.endedAt,
  });

  Map<String, dynamic> toMap() => {
        'subject': subject,
        'minutes': minutes,
        'endedAt': endedAt,
      };
}