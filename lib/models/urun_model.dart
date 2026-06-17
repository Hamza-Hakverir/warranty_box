import 'package:flutter/material.dart';

class UrunModel {
  final int? id;
  final String ad;
  final String marka;
  final int kategoriId;
  final String satinAlmaTarihi; // yyyy-MM-dd formatında saklanır
  final int garantiSure;
  final String garantiBirim; // sadece: gun | ay | yil
  final String eklemeTarihi; // yyyy-MM-dd formatında saklanır

  UrunModel({
    this.id,
    required this.ad,
    required this.marka,
    required this.kategoriId,
    required this.satinAlmaTarihi,
    required this.garantiSure,
    required this.garantiBirim,
    required this.eklemeTarihi,
  });

  // Garanti bitiş tarihini Dart ile hesaplar — veritabanında saklanmaz
  DateTime get garantiBitisTarihi {
    final baslangic = DateTime.parse(satinAlmaTarihi);
    switch (garantiBirim) {
      case 'gun':
        return baslangic.add(Duration(days: garantiSure));
      case 'ay':
        return DateTime(
          baslangic.year,
          baslangic.month + garantiSure,
          baslangic.day,
        );
      case 'yil':
        return DateTime(
          baslangic.year + garantiSure,
          baslangic.month,
          baslangic.day,
        );
      default:
        return baslangic;
    }
  }

  // Bugünden kaç gün kaldığını hesaplar — veritabanında saklanmaz
  int get kalanGun {
    final bugun = DateTime.now();
    final bugunSadece = DateTime(bugun.year, bugun.month, bugun.day);
    return garantiBitisTarihi.difference(bugunSadece).inDays;
  }

  // Kalan güne göre renk döner — tüm sayfalarda bu getter kullanılır
  Color get durumRengi {
    if (kalanGun > 30) {
      return const Color(0xFF4CAF50); // Yeşil — Aktif
    } else if (kalanGun >= 1) {
      return const Color(0xFFFFC107); // Sarı — Yaklaşıyor
    } else {
      return const Color(0xFFF44336); // Kırmızı — Süresi Doldu
    }
  }

  // Durumu metin olarak döner
  String get durumMetni {
    if (kalanGun > 30) {
      return 'Aktif';
    } else if (kalanGun >= 1) {
      return 'Yaklaşıyor';
    } else {
      return 'Süresi Doldu';
    }
  }

  // Veritabanından gelen Map'i UrunModel nesnesine dönüştürür
  factory UrunModel.fromMap(Map<String, dynamic> map) {
    return UrunModel(
      id: map['id'] as int?,
      ad: map['ad'] as String,
      marka: map['marka'] as String,
      kategoriId: map['kategori_id'] as int,
      satinAlmaTarihi: map['satin_alma_tarihi'] as String,
      garantiSure: map['garanti_sure'] as int,
      garantiBirim: map['garanti_birim'] as String,
      eklemeTarihi: map['eklenme_tarihi'] as String,
    );
  }

  // UrunModel nesnesini veritabanına yazılacak Map'e dönüştürür
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'ad': ad,
      'marka': marka,
      'kategori_id': kategoriId,
      'satin_alma_tarihi': satinAlmaTarihi,
      'garanti_sure': garantiSure,
      'garanti_birim': garantiBirim,
      'eklenme_tarihi': eklemeTarihi,
    };
  }
}
