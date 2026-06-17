import 'package:flutter/material.dart';
import '../database/db_helper.dart';
import '../models/urun_model.dart';
import '../models/kategori_model.dart';
import '../widgets/urun_karti.dart';
import 'urun_detay_sayfasi.dart';

class AnaSayfa extends StatefulWidget {
  const AnaSayfa({super.key});

  @override
  State<AnaSayfa> createState() => _AnaSayfaState();
}

class _AnaSayfaState extends State<AnaSayfa> {
  final DbHelper _dbHelper = DbHelper();

  int _toplamUrun = 0;
  int _aktifGaranti = 0;
  int _buAyDolacak = 0;
  List<UrunModel> _dikkatGerektiren = [];
  List<UrunModel> _sonEklenenler = [];
  Map<int, KategoriModel> _kategoriler = {};
  bool _yukleniyor = true;

  @override
  void initState() {
    super.initState();
    _verileriYukle();
  }

  Future<void> _verileriYukle() async {
    setState(() => _yukleniyor = true);

    // Tüm ürünleri ve kategorileri çek
    final tumUrunler = await _dbHelper.tumUrunleriGetir();
    final tumKategoriler = await _dbHelper.tumKategorileriGetir();

    // Kategorileri id → model şeklinde Map'e al (hızlı erişim için)
    final kategoriMap = {for (var k in tumKategoriler) k.id!: k};

    // İstatistikleri hesapla
    final bugun = DateTime.now();
    final buAySonu = DateTime(bugun.year, bugun.month + 1, 0);

    int aktif = 0;
    int buAy = 0;
    List<UrunModel> dikkat = [];

    for (final urun in tumUrunler) {
      // Aktif garanti = garantisi henüz bitmemiş (kalanGun > 0)
      // Not: 30 günden az kalanlar sarı (Yaklaşıyor) gösterilse de
      // garantileri hâlâ geçerlidir, bu yüzden "aktif" sayılır.
      if (urun.kalanGun > 0) aktif++;

      // Bu ay içinde dolacak (0-30 gün veya bu ay sona erecek)
      if (urun.kalanGun >= 0 &&
          urun.garantiBitisTarihi.isBefore(buAySonu.add(const Duration(days: 1)))) {
        buAy++;
      }

      // 30 gün içinde dolacak veya dolmuş
      if (urun.kalanGun <= 30) {
        dikkat.add(urun);
      }
    }

    // Dikkat gerektirenleri kalan güne göre sırala (en yakın önce)
    dikkat.sort((a, b) => a.kalanGun.compareTo(b.kalanGun));

    final sonEklenenler = await _dbHelper.sonEklenenUrunler(limit: 5);

    setState(() {
      _toplamUrun = tumUrunler.length;
      _aktifGaranti = aktif;
      _buAyDolacak = buAy;
      _dikkatGerektiren = dikkat;
      _sonEklenenler = sonEklenenler;
      _kategoriler = kategoriMap;
      _yukleniyor = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          'WarrantyBox',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: Colors.grey[200]),
        ),
      ),
      body: _yukleniyor
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _verileriYukle,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // ── Özet Kartlar ──────────────────────────────────────
                  _OzetKartlarSatiri(
                    toplamUrun: _toplamUrun,
                    aktifGaranti: _aktifGaranti,
                    buAyDolacak: _buAyDolacak,
                  ),
                  const SizedBox(height: 24),

                  // ── Dikkat Gerektiren Ürünler ──────────────────────────
                  if (_dikkatGerektiren.isNotEmpty) ...[
                    _BolumBasligi(
                      baslik: 'Dikkat Gerektiren Ürünler',
                      ikon: Icons.warning_amber_rounded,
                      ikonRengi: const Color(0xFFFFC107),
                    ),
                    const SizedBox(height: 8),
                    ..._dikkatGerektiren.map(
                      (urun) => UrunKarti(
                        urun: urun,
                        kategori: _kategoriler[urun.kategoriId],
                        onTap: () => _detayaGit(urun),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],

                  // ── Son Eklenenler ─────────────────────────────────────
                  if (_sonEklenenler.isNotEmpty) ...[
                    _BolumBasligi(
                      baslik: 'Son Eklenenler',
                      ikon: Icons.access_time_rounded,
                      ikonRengi: Colors.blue,
                    ),
                    const SizedBox(height: 8),
                    ..._sonEklenenler.map(
                      (urun) => UrunKarti(
                        urun: urun,
                        kategori: _kategoriler[urun.kategoriId],
                        onTap: () => _detayaGit(urun),
                      ),
                    ),
                  ],

                  // ── Hiç ürün yok mesajı ────────────────────────────────
                  if (_toplamUrun == 0)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 60),
                        child: Column(
                          children: [
                            Icon(
                              Icons.inventory_2_outlined,
                              size: 64,
                              color: Colors.grey[400],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Henüz ürün eklenmedi',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey[500],
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Sağ alttaki + butonuna basarak\nürün ekleyebilirsiniz',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey[400],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                  const SizedBox(height: 80),
                ],
              ),
            ),
    );
  }

  void _detayaGit(UrunModel urun) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => UrunDetaySayfasi(urunId: urun.id!),
      ),
    );
    _verileriYukle(); // Detaydan dönünce yenile
  }
}

// ── Özet Kartlar Satırı ────────────────────────────────────────────────────

class _OzetKartlarSatiri extends StatelessWidget {
  final int toplamUrun;
  final int aktifGaranti;
  final int buAyDolacak;

  const _OzetKartlarSatiri({
    required this.toplamUrun,
    required this.aktifGaranti,
    required this.buAyDolacak,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _OzetKart(
            baslik: 'Toplam Ürün',
            deger: '$toplamUrun',
            ikon: Icons.inventory_2,
            renk: Colors.blue,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _OzetKart(
            baslik: 'Aktif Garanti',
            deger: '$aktifGaranti',
            ikon: Icons.verified_user,
            renk: const Color(0xFF4CAF50),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _OzetKart(
            baslik: 'Bu Ay Dolacak',
            deger: '$buAyDolacak',
            ikon: Icons.event_busy,
            renk: const Color(0xFFF44336),
          ),
        ),
      ],
    );
  }
}

class _OzetKart extends StatelessWidget {
  final String baslik;
  final String deger;
  final IconData ikon;
  final Color renk;

  const _OzetKart({
    required this.baslik,
    required this.deger,
    required this.ikon,
    required this.renk,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(ikon, color: renk, size: 26),
          const SizedBox(height: 8),
          Text(
            deger,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: renk,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            baslik,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 10, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }
}

// ── Bölüm Başlığı ─────────────────────────────────────────────────────────

class _BolumBasligi extends StatelessWidget {
  final String baslik;
  final IconData ikon;
  final Color ikonRengi;

  const _BolumBasligi({
    required this.baslik,
    required this.ikon,
    required this.ikonRengi,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(ikon, color: ikonRengi, size: 20),
        const SizedBox(width: 8),
        Text(
          baslik,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}
