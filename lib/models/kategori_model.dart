class KategoriModel {
  final int? id;
  final String ad;
  final String ikonAdi;
  final String renkKodu;

  KategoriModel({
    this.id,
    required this.ad,
    required this.ikonAdi,
    required this.renkKodu,
  });

  // Veritabanından gelen Map'i KategoriModel nesnesine dönüştürür
  factory KategoriModel.fromMap(Map<String, dynamic> map) {
    return KategoriModel(
      id: map['id'] as int?,
      ad: map['ad'] as String,
      ikonAdi: map['ikon_adi'] as String,
      renkKodu: map['renk_kodu'] as String,
    );
  }

  // KategoriModel nesnesini veritabanına yazılacak Map'e dönüştürür
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'ad': ad,
      'ikon_adi': ikonAdi,
      'renk_kodu': renkKodu,
    };
  }
}
