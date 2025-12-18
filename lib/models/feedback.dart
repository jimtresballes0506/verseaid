class Feedback {
  final int? id;
  final String feedbackText;
  final DateTime timestamp;

  Feedback({this.id, required this.feedbackText, required this.timestamp});

  
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'feedbackText': feedbackText,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  
  factory Feedback.fromMap(Map<String, dynamic> map) {
    return Feedback(
      id: map['id'],
      feedbackText: map['feedbackText'],
      timestamp: DateTime.parse(map['timestamp']),
    );
  }
}
