// Model data untuk peserta patungan.

/// Merepresentasikan satu orang peserta dalam sesi patungan.
class Participant {
  final String id;
  final String name;

  const Participant({
    required this.id,
    required this.name,
  });

  /// Mengonversi objek Participant ke Map untuk disimpan di Hive.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
    };
  }

  /// Membuat objek Participant dari Map yang dibaca dari Hive.
  factory Participant.fromMap(Map<String, dynamic> map) {
    return Participant(
      id: map['id'] as String,
      name: map['name'] as String,
    );
  }
}
