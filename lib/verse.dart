class Verse {
  final int? id;
  final String text;
  final String reference;

  Verse({this.id, required this.text, required this.reference});

  // Convert DB row → Verse object
  factory Verse.fromMap(Map<String, dynamic> map) {
    return Verse(
      id: map['id'] as int?,
      text: map['text'] as String,
      reference: map['reference'] as String,
    );
  }

  // Convert Verse → DB row
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'text': text,
      'reference': reference,
    };
  }
}
