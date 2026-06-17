# 📦 WarrantyBox

**EFC304 — Mobil Uygulama Tasarımı ve Geliştirme | Final Projesi**

> Ürünlerinizin garanti sürelerini takip eden, tamamen **offline** çalışan Flutter uygulaması.

---

## 👥 Proje Ekibi

| İsim | Öğrenci No |
|------|-----------|
| Hamza Hakverir | 23040301096 |
| Yunus Emre Edizer | 23040301042 |

---

## 📱 Uygulama Hakkında

**WarrantyBox**, sahip olduğunuz ürünlerin garanti bilgilerini SQLite veritabanında saklayan, internet bağlantısı gerektirmeyen bir mobil garanti takip uygulamasıdır.

### Özellikler

- ✅ Ürün ekleme, düzenleme ve silme (tam CRUD)
- 🔍 SQL `LIKE` komutuyla anlık arama
- 📊 SQL `ORDER BY` ile sıralama (son eklenen / alfabetik / kategoriye göre)
- 🗂️ 6 sabit kategori ile ürün sınıflandırma
- ⏰ Garanti bitiş tarihi ve kalan gün hesaplama (Dart ile, veritabanında saklanmaz)
- 🟢 Garanti durumu rozeti: **Aktif** / **Yaklaşıyor** / **Süresi Doldu**
- 📝 Ürün bazlı not ekleme, düzenleme ve silme
- 🗑️ Ürün silinince notların otomatik silinmesi (`ON DELETE CASCADE`)
- 📋 Ana sayfada istatistik kartları ve dikkat gerektiren ürünler
- ⚠️ Form validasyonu ve boş alan kontrolleri
- 💬 Silme onay dialogları

---

## 🛠️ Kullanılan Teknolojiler

| Teknoloji | Açıklama |
|-----------|----------|
| **Flutter** | UI framework |
| **Dart** | Programlama dili |
| **SQLite** | Yerel veritabanı |
| **sqflite** `^2.4.3` | Flutter SQLite paketi |
| **path** `^1.9.1` | Dosya yolu yönetimi |

> 🚫 Firebase, Hive, internet bağlantısı veya başka harici paket kullanılmadı.

---

## 📁 Proje Yapısı

```
lib/
├── main.dart                        # Uygulama giriş noktası, tema ve navigasyon
│
├── models/
│   ├── urun_model.dart              # Ürün veri modeli (getter: kalanGun, durumRengi)
│   ├── kategori_model.dart          # Kategori veri modeli
│   └── urun_notu_model.dart         # Ürün notu veri modeli
│
├── database/
│   └── db_helper.dart               # SQLite — Singleton, CRUD, seed data
│
├── views/
│   ├── ana_sayfa.dart               # Ana Sayfa (istatistikler, dikkat gerektiren ürünler)
│   ├── urunlerim_sayfasi.dart       # Ürün listesi (arama, sıralama, filtreleme)
│   ├── kategoriler_sayfasi.dart     # Kategori listesi
│   ├── urun_detay_sayfasi.dart      # Ürün detayı, notlar, progress bar
│   └── urun_ekle_duzenle_sayfasi.dart  # Ürün ekleme ve düzenleme formu
│
└── widgets/
    ├── urun_karti.dart              # Ürün kartı widget'ı (Ana Sayfa + Ürünlerim'de kullanılır)
    ├── kategori_karti.dart          # Kategori kartı widget'ı
    └── durum_rozeti.dart            # Garanti durum rozeti widget'ı (Aktif/Yaklaşıyor/Süresi Doldu)
```

---

## 🗃️ Veritabanı Yapısı

### `kategoriler` tablosu
| Sütun | Tip | Açıklama |
|-------|-----|----------|
| `id` | INTEGER PK | Otomatik artan |
| `ad` | TEXT | Kategori adı |
| `ikon_adi` | TEXT | Material ikon adı |
| `renk_kodu` | TEXT | HEX renk kodu |

### `urunler` tablosu
| Sütun | Tip | Açıklama |
|-------|-----|----------|
| `id` | INTEGER PK | Otomatik artan |
| `ad` | TEXT | Ürün adı |
| `marka` | TEXT | Marka |
| `kategori_id` | INTEGER FK | → kategoriler.id |
| `satin_alma_tarihi` | TEXT | yyyy-MM-dd formatı |
| `garanti_sure` | INTEGER | Süre değeri |
| `garanti_birim` | TEXT | `gun` / `ay` / `yil` |
| `eklenme_tarihi` | TEXT | yyyy-MM-dd formatı |

### `urun_notlari` tablosu
| Sütun | Tip | Açıklama |
|-------|-----|----------|
| `id` | INTEGER PK | Otomatik artan |
| `urun_id` | INTEGER FK | → urunler.id **ON DELETE CASCADE** |
| `not_icerigi` | TEXT | Not metni |
| `eklenme_tarihi` | TEXT | yyyy-MM-dd formatı |

---

## 🚀 Kurulum ve Çalıştırma

### Gereksinimler
- Flutter SDK (3.x veya üzeri)
- Android emülatör veya fiziksel cihaz

### Adımlar

```bash
# Repoyu klonla
git clone https://github.com/Hamza-Hakverir/warranty_box.git

# Klasöre gir
cd warranty_box

# Bağımlılıkları yükle
flutter pub get

# Uygulamayı çalıştır
flutter run
```

> İlk çalıştırmada uygulama otomatik olarak örnek ürünler ve kategorilerle başlar.

---

## 🎨 Tasarım

- **Material 3** tasarım sistemi
- Merkezi tema yönetimi (`main.dart` içinde `ThemeData`)
- 3 renk durumu: 🟢 Aktif (yeşil) — 🟡 Yaklaşıyor (sarı) — 🔴 Süresi Doldu (kırmızı)
- `IndexedStack` ile sekmeler arası geçiş (sayfa yeniden oluşturulmaz)

---

## ⚙️ Teknik Detaylar

- **Singleton Pattern**: `DbHelper` sınıfı uygulama boyunca tek bir örnek kullanır
- **Hesaplanan alanlar**: Garanti bitiş tarihi ve kalan gün veritabanında saklanmaz, her seferinde Dart kodu ile hesaplanır
- **CASCADE silme**: Ürün silindiğinde `PRAGMA foreign_keys = ON` ile notları otomatik silinir
- **SQL sorguları**: Arama `LIKE`, sıralama `ORDER BY` — Dart tarafında veri işleme yapılmaz
- **Yeniden kullanılabilir widget'lar**: `DurumRozeti`, `UrunKarti`, `KategoriKarti` birden fazla sayfada kullanılır
