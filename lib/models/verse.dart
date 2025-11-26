// lib/models/verse.dart
class Verse {
  final int? id;
  final String? emotion;
  final String text;
  final String reference;
  final String? videoUrl;

  Verse({
    this.id,
    this.emotion,
    required this.text,
    required this.reference,
    this.videoUrl,
  });

  factory Verse.fromMap(Map<String, dynamic> map) {
    return Verse(
      id: map['id'] as int?,
      emotion: map['emotion'] as String?,
      text: map['text'] as String,
      reference: map['reference'] as String,
      videoUrl: map['video_url'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'emotion': emotion,
      'text': text,
      'reference': reference,
      'video_url': videoUrl,
    };
  }
}
