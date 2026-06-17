import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/kategori_model.dart';
import '../models/urun_model.dart';
import '../models/urun_notu_model.dart';

class DbHelper {
  // Singleton pattern: uygulama boyunca tek bir DbHelper nesnesi olur
  static final DbHelper _instance = DbHelper._internal();
  factory DbHelper() => _instance;
  DbHelper._internal();

  // Veritabanı nesnesi — sadece bir kez oluşturulur
  static Database? _db;

  Future<Database> get db async {
    _db ??= await _veritabaniAc();
    return _db!;
  }

  // ─── Veritabanını Aç ─────────────────────────────────────────────────────

  Future<Database> _veritabaniAc() async {
    final yol = join(await getDatabasesPath(), 'warranty_box.db');
    return await openDatabase(
      yol,
      version: 2,
      onCreate: _tabloOlustur,
      onUpgrade: (db, oldVersion, newVersion) async {
        // Versiyon 1→2: örnek ürün seed data'sı ekle
        await db.execute('PRAGMA foreign_keys = ON');
        if (oldVersion < 2) {
          final urunSonuc = await db.rawQuery(
            'SELECT COUNT(*) as sayi FROM urunler',
          );
          final urunSayi = urunSonuc.first['sayi'] as int;
          if (urunSayi == 0) {
            await _urunSeedDataEkle(db);
          }
        }
      },
      onOpen: (db) async {
        // Her bağlantı açıldığında foreign key desteğini etkinleştir
        // Bu olmadan ON DELETE CASCADE çalışmaz!
        await db.execute('PRAGMA foreign_keys = ON');

        // Güvenlik önlemi: kategoriler tablosu boşsa seed data ekle.
        // Bu durum; uygulamanın eski bir sürümünden kalan ya da seed
        // data eklenmeden oluşturulan bir veritabanında ortaya çıkabilir.
        final sonuc = await db.rawQuery(
          'SELECT COUNT(*) as sayi FROM kategoriler',
        );
        final sayi = sonuc.first['sayi'] as int;
        if (sayi == 0) {
          await _kategoriSeedDataEkle(db);
        }

        // Ürün seed data: hiç ürün yoksa örnek veriler ekle
        final urunSonuc = await db.rawQuery(
          'SELECT COUNT(*) as sayi FROM urunler',
        );
        final urunSayi = urunSonuc.first['sayi'] as int;
        if (urunSayi == 0) {
          await _urunSeedDataEkle(db);
        }
      },
    );
  }

  // ─── Tabloları Oluştur & Seed Data ───────────────────────────────────────

  Future<void> _tabloOlustur(Database db, int version) async {
    // PRAGMA burada da çalıştırılır (ilk açılışta onOpen'dan önce gelir)
    await db.execute('PRAGMA foreign_keys = ON');

    // Kategoriler tablosu
    await db.execute('''
      CREATE TABLE kategoriler (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        ad TEXT NOT NULL,
        ikon_adi TEXT NOT NULL,
        renk_kodu TEXT NOT NULL
      )
    ''');

    // Ürünler tablosu
    await db.execute('''
      CREATE TABLE urunler (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        ad TEXT NOT NULL,
        marka TEXT NOT NULL,
        kategori_id INTEGER NOT NULL,
        satin_alma_tarihi TEXT NOT NULL,
        garanti_sure INTEGER NOT NULL,
        garanti_birim TEXT NOT NULL,
        eklenme_tarihi TEXT NOT NULL,
        FOREIGN KEY (kategori_id) REFERENCES kategoriler(id)
      )
    ''');

    // Ürün notları tablosu
    await db.execute('''
      CREATE TABLE urun_notlari (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        urun_id INTEGER NOT NULL,
        not_icerigi TEXT NOT NULL,
        eklenme_tarihi TEXT NOT NULL,
        FOREIGN KEY (urun_id) REFERENCES urunler(id) ON DELETE CASCADE
      )
    ''');

    // Seed data: 6 sabit kategori
    await _kategoriSeedDataEkle(db);
    // Seed data: örnek ürünler
    await _urunSeedDataEkle(db);
  }

  Future<void> _kategoriSeedDataEkle(Database db) async {
    final kategoriler = [
      {'ad': 'Elektronik', 'ikon_adi': 'devices', 'renk_kodu': '2196F3'},
      {'ad': 'Beyaz Eşya', 'ikon_adi': 'kitchen', 'renk_kodu': '607D8B'},
      {'ad': 'Giyim ve Ayakkabı', 'ikon_adi': 'checkroom', 'renk_kodu': '9C27B0'},
      {'ad': 'Mobilya', 'ikon_adi': 'chair', 'renk_kodu': '795548'},
      {'ad': 'Küçük Aletler', 'ikon_adi': 'build', 'renk_kodu': 'FF9800'},
      {'ad': 'Diğer', 'ikon_adi': 'category', 'renk_kodu': '9E9E9E'},
    ];

    for (final kategori in kategoriler) {
      await db.insert('kategoriler', kategori);
    }
  }

  // 13 örnek ürün — farklı kategoriler, farklı garanti durumları
  Future<void> _urunSeedDataEkle(Database db) async {
    // Kategori ID'leri: 1=Elektronik, 2=Beyaz Eşya, 3=Giyim/Ayakkabı
    //                   4=Mobilya, 5=Küçük Aletler, 6=Diğer
    final urunler = [
      // ── Süresi Dolmuş ─────────────────────────────────────────────
      // iPhone 15 Pro → 2024-01-15 + 2yıl = 2026-01-15 (DOLDU)
      {
        'ad': 'iPhone 15 Pro', 'marka': 'Apple', 'kategori_id': 1,
        'satin_alma_tarihi': '2024-01-15', 'garanti_sure': 2,
        'garanti_birim': 'yil', 'eklenme_tarihi': '2024-01-15',
      },
      // Kış Montu → 2025-06-20 + 6ay = 2025-12-20 (DOLDU)
      {
        'ad': 'Kış Montu', 'marka': 'The North Face', 'kategori_id': 3,
        'satin_alma_tarihi': '2025-06-20', 'garanti_sure': 6,
        'garanti_birim': 'ay', 'eklenme_tarihi': '2025-06-20',
      },
      // ── 30 Gün İçinde Dolacak ──────────────────────────────────────
      // Wi-Fi Router → 2025-06-25 + 1yıl = 2026-06-25 (~12 gün kaldı)
      {
        'ad': 'Wi-Fi Router', 'marka': 'TP-Link', 'kategori_id': 1,
        'satin_alma_tarihi': '2025-06-25', 'garanti_sure': 1,
        'garanti_birim': 'yil', 'eklenme_tarihi': '2025-06-25',
      },
      // Tıraş Makinesi → 2025-06-20 + 1yıl = 2026-06-20 (~7 gün kaldı)
      {
        'ad': 'Elektrikli Tıraş Makinesi', 'marka': 'Braun', 'kategori_id': 5,
        'satin_alma_tarihi': '2025-06-20', 'garanti_sure': 1,
        'garanti_birim': 'yil', 'eklenme_tarihi': '2025-06-20',
      },
      // ── Aktif Garantiler ───────────────────────────────────────────
      // Samsung Galaxy S24 → 2025-03-10 + 2yıl = 2027-03-10
      {
        'ad': 'Samsung Galaxy S24', 'marka': 'Samsung', 'kategori_id': 1,
        'satin_alma_tarihi': '2025-03-10', 'garanti_sure': 2,
        'garanti_birim': 'yil', 'eklenme_tarihi': '2025-03-10',
      },
      // MacBook Air M3 → 2025-11-20 + 1yıl = 2026-11-20
      {
        'ad': 'MacBook Pro 14"', 'marka': 'Apple', 'kategori_id': 1,
        'satin_alma_tarihi': '2025-11-20', 'garanti_sure': 1,
        'garanti_birim': 'yil', 'eklenme_tarihi': '2025-11-20',
      },
      // Buzdolabı → 2023-08-01 + 3yıl = 2026-08-01 (~49 gün)
      {
        'ad': 'NoFrost Buzdolabı', 'marka': 'Arçelik', 'kategori_id': 2,
        'satin_alma_tarihi': '2023-08-01', 'garanti_sure': 3,
        'garanti_birim': 'yil', 'eklenme_tarihi': '2023-08-01',
      },
      // Çamaşır Makinesi → 2024-05-15 + 3yıl = 2027-05-15
      {
        'ad': 'Çamaşır Makinesi', 'marka': 'Bosch', 'kategori_id': 2,
        'satin_alma_tarihi': '2024-05-15', 'garanti_sure': 3,
        'garanti_birim': 'yil', 'eklenme_tarihi': '2024-05-15',
      },
      // Koşu Ayakkabısı → 2025-09-01 + 1yıl = 2026-09-01
      {
        'ad': 'Koşu Ayakkabısı', 'marka': 'Nike', 'kategori_id': 3,
        'satin_alma_tarihi': '2025-09-01', 'garanti_sure': 1,
        'garanti_birim': 'yil', 'eklenme_tarihi': '2025-09-01',
      },
      // Yemek Odası Masası → 2024-12-10 + 2yıl = 2026-12-10
      {
        'ad': 'Yemek Odası Masası', 'marka': 'İstikbal', 'kategori_id': 4,
        'satin_alma_tarihi': '2024-12-10', 'garanti_sure': 2,
        'garanti_birim': 'yil', 'eklenme_tarihi': '2024-12-10',
      },
      // Çalışma Sandalyesi → 2025-06-15 + 2yıl = 2027-06-15
      {
        'ad': 'Çalışma Sandalyesi', 'marka': 'IKEA', 'kategori_id': 4,
        'satin_alma_tarihi': '2025-06-15', 'garanti_sure': 2,
        'garanti_birim': 'yil', 'eklenme_tarihi': '2025-06-15',
      },
      // Airfryer → 2025-08-20 + 2yıl = 2027-08-20
      {
        'ad': 'Airfryer', 'marka': 'Tefal', 'kategori_id': 5,
        'satin_alma_tarihi': '2025-08-20', 'garanti_sure': 2,
        'garanti_birim': 'yil', 'eklenme_tarihi': '2025-08-20',
      },
      // Akıllı Saat → 2026-06-05 + 1yıl = 2027-06-05
      {
        'ad': 'Akıllı Saat', 'marka': 'Garmin', 'kategori_id': 6,
        'satin_alma_tarihi': '2026-06-05', 'garanti_sure': 1,
        'garanti_birim': 'yil', 'eklenme_tarihi': '2026-06-05',
      },
    ];

    for (final urun in urunler) {
      await db.insert('urunler', urun);
    }
  }

  // ─── KATEGORİ İŞLEMLERİ (Sadece okuma) ──────────────────────────────────

  Future<List<KategoriModel>> tumKategorileriGetir() async {
    final veritabani = await db;
    final sonuc = await veritabani.query('kategoriler', orderBy: 'id ASC');
    return sonuc.map((map) => KategoriModel.fromMap(map)).toList();
  }

  Future<KategoriModel?> kategoriGetirById(int id) async {
    final veritabani = await db;
    final sonuc = await veritabani.query(
      'kategoriler',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (sonuc.isEmpty) return null;
    return KategoriModel.fromMap(sonuc.first);
  }

  // Bir kategorideki toplam ürün sayısı
  Future<int> kategoriUrunSayisi(int kategoriId) async {
    final veritabani = await db;
    final sonuc = await veritabani.rawQuery(
      'SELECT COUNT(*) as sayi FROM urunler WHERE kategori_id = ?',
      [kategoriId],
    );
    return sonuc.first['sayi'] as int;
  }

  // ─── ÜRÜN İŞLEMLERİ (Tam CRUD) ───────────────────────────────────────────

  // Yeni ürün ekle
  Future<int> urunEkle(UrunModel urun) async {
    final veritabani = await db;
    final map = urun.toMap();
    map.remove('id'); // id null ise sorun çıkarır, SQLite kendisi atar
    return await veritabani.insert('urunler', map);
  }

  // Tüm ürünleri getir — SQL ile arama ve sıralama
  Future<List<UrunModel>> tumUrunleriGetir({
    String aramaMetni = '',
    String siralamaAlani = 'eklenme_tarihi',
    String siralamaYonu = 'DESC',
  }) async {
    final veritabani = await db;
    List<Map<String, dynamic>> sonuc;

    if (aramaMetni.isEmpty) {
      sonuc = await veritabani.query(
        'urunler',
        orderBy: '$siralamaAlani $siralamaYonu',
      );
    } else {
      // SQL LIKE ile arama — Dart'ta değil veritabanında yapılır
      sonuc = await veritabani.query(
        'urunler',
        where: 'ad LIKE ? OR marka LIKE ?',
        whereArgs: ['%$aramaMetni%', '%$aramaMetni%'],
        orderBy: '$siralamaAlani $siralamaYonu',
      );
    }

    return sonuc.map((map) => UrunModel.fromMap(map)).toList();
  }

  // Kategoriye göre ürünleri getir
  Future<List<UrunModel>> kategoriUrunleriniGetir(int kategoriId) async {
    final veritabani = await db;
    final sonuc = await veritabani.query(
      'urunler',
      where: 'kategori_id = ?',
      whereArgs: [kategoriId],
      orderBy: 'eklenme_tarihi DESC',
    );
    return sonuc.map((map) => UrunModel.fromMap(map)).toList();
  }

  // Tek bir ürünü id ile getir
  Future<UrunModel?> urunGetirById(int id) async {
    final veritabani = await db;
    final sonuc = await veritabani.query(
      'urunler',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (sonuc.isEmpty) return null;
    return UrunModel.fromMap(sonuc.first);
  }

  // Son eklenen ürünleri getir (Ana Sayfa için)
  Future<List<UrunModel>> sonEklenenUrunler({int limit = 5}) async {
    final veritabani = await db;
    final sonuc = await veritabani.query(
      'urunler',
      orderBy: 'eklenme_tarihi DESC',
      limit: limit,
    );
    return sonuc.map((map) => UrunModel.fromMap(map)).toList();
  }

  // Ürünü güncelle
  Future<int> urunGuncelle(UrunModel urun) async {
    final veritabani = await db;
    return await veritabani.update(
      'urunler',
      urun.toMap(),
      where: 'id = ?',
      whereArgs: [urun.id],
    );
  }

  // Ürünü sil — ON DELETE CASCADE sayesinde notları da silinir
  Future<int> urunSil(int id) async {
    final veritabani = await db;
    return await veritabani.delete(
      'urunler',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Toplam ürün sayısı (Ana Sayfa özet kartı için)
  Future<int> toplamUrunSayisi() async {
    final veritabani = await db;
    final sonuc = await veritabani.rawQuery(
      'SELECT COUNT(*) as sayi FROM urunler',
    );
    return sonuc.first['sayi'] as int;
  }

  // ─── ÜRÜN NOTU İŞLEMLERİ (Tam CRUD) ─────────────────────────────────────

  // Nota ekle
  Future<int> notEkle(UrunNotuModel not) async {
    final veritabani = await db;
    final map = not.toMap();
    map.remove('id');
    return await veritabani.insert('urun_notlari', map);
  }

  // Bir ürüne ait tüm notları getir
  Future<List<UrunNotuModel>> urunNotlariniGetir(int urunId) async {
    final veritabani = await db;
    final sonuc = await veritabani.query(
      'urun_notlari',
      where: 'urun_id = ?',
      whereArgs: [urunId],
      orderBy: 'eklenme_tarihi DESC',
    );
    return sonuc.map((map) => UrunNotuModel.fromMap(map)).toList();
  }

  // Notu güncelle
  Future<int> notGuncelle(UrunNotuModel not) async {
    final veritabani = await db;
    return await veritabani.update(
      'urun_notlari',
      not.toMap(),
      where: 'id = ?',
      whereArgs: [not.id],
    );
  }

  // Notu sil
  Future<int> notSil(int id) async {
    final veritabani = await db;
    return await veritabani.delete(
      'urun_notlari',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
