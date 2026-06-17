class UrunNotuModel {
  final int? id;
  final int urunId;
  final String notIcerigi;
  final String eklemeTarihi; // yyyy-MM-dd formatında saklanır

  UrunNotuModel({
    this.id,
    required this.urunId,
    required this.notIcerigi,
    required this.eklemeTarihi,
  });

  // Veritabanından gelen Map'i UrunNotuModel nesnesine dönüştürür
  factory UrunNotuModel.fromMap(Map<String, dynamic> map) {
    return UrunNotuModel(
      id: map['id'] as int?,
      urunId: map['urun_id'] as int,
      notIcerigi: map['not_icerigi'] as String,
      eklemeTarihi: map['eklenme_tarihi'] as String,
    );
  }

  // UrunNotuModel nesnesini veritabanına yazılacak Map'e dönüştürür
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'urun_id': urunId,
      'not_icerigi': notIcerigi,
      'eklenme_tarihi': eklemeTarihi,
    };
  }
}
