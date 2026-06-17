import 'package:flutter/material.dart';
import '../database/db_helper.dart';
import '../models/kategori_model.dart';
import '../widgets/kategori_karti.dart';
import 'urunlerim_sayfasi.dart';

class KategorilerSayfasi extends StatefulWidget {
  const KategorilerSayfasi({super.key});

  @override
  State<KategorilerSayfasi> createState() => _KategorilerSayfasiState();
}

class _KategorilerSayfasiState extends State<KategorilerSayfasi> {
  final DbHelper _dbHelper = DbHelper();

  List<KategoriModel> _kategoriler = [];
  // Her kategorinin toplamUrun ve aktifGaranti sayısı
  Map<int, int> _toplamUrunler = {};
  Map<int, int> _aktifGarantiler = {};
  bool _yukleniyor = true;

  @override
  void initState() {
    super.initState();
    _verileriYukle();
  }

  Future<void> _verileriYukle() async {
    setState(() => _yukleniyor = true);

    final kategoriler = await _dbHelper.tumKategorileriGetir();
    final tumUrunler = await _dbHelper.tumUrunleriGetir();

    // Her kategori için ürün sayısını ve aktif garanti sayısını hesapla
    final Map<int, int> toplamUrunler = {};
    final Map<int, int> aktifGarantiler = {};

    for (final kategori in kategoriler) {
      final id = kategori.id!;
      toplamUrunler[id] = 0;
      aktifGarantiler[id] = 0;
    }

    for (final urun in tumUrunler) {
      toplamUrunler[urun.kategoriId] =
          (toplamUrunler[urun.kategoriId] ?? 0) + 1;
      if (urun.kalanGun > 0) {
        aktifGarantiler[urun.kategoriId] =
            (aktifGarantiler[urun.kategoriId] ?? 0) + 1;
      }
    }

    setState(() {
      _kategoriler = kategoriler;
      _toplamUrunler = toplamUrunler;
      _aktifGarantiler = aktifGarantiler;
      _yukleniyor = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          'Kategoriler',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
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
              child: ListView.builder(
                padding: const EdgeInsets.only(top: 12, bottom: 20),
                itemCount: _kategoriler.length,
                itemBuilder: (context, index) {
                  final kategori = _kategoriler[index];
                  final id = kategori.id!;

                  return KategoriKarti(
                    kategori: kategori,
                    toplamUrun: _toplamUrunler[id] ?? 0,
                    aktifGaranti: _aktifGarantiler[id] ?? 0,
                    onTap: () async {
                      // Kategoriye tıklayınca filtrelenmiş ürün listesi aç
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => UrunlerimSayfasi(
                            filtreKategoriId: id,
                            filtreKategoriAdi: kategori.ad,
                          ),
                        ),
                      );
                      _verileriYukle(); // Dönünce yenile
                    },
                  );
                },
              ),
            ),
    );
  }
}
