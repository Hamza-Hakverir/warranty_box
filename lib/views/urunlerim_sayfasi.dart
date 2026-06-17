import 'package:flutter/material.dart';
import '../database/db_helper.dart';
import '../models/urun_model.dart';
import '../models/kategori_model.dart';
import '../widgets/urun_karti.dart';
import 'urun_detay_sayfasi.dart';
import 'urun_ekle_duzenle_sayfasi.dart';

class UrunlerimSayfasi extends StatefulWidget {
  // Kategori filtresi opsiyonel — kategoriler sayfasından gelince dolu gelir
  final int? filtreKategoriId;
  final String? filtreKategoriAdi;

  const UrunlerimSayfasi({
    super.key,
    this.filtreKategoriId,
    this.filtreKategoriAdi,
  });

  @override
  State<UrunlerimSayfasi> createState() => _UrunlerimSayfasiState();
}

class _UrunlerimSayfasiState extends State<UrunlerimSayfasi> {
  final DbHelper _dbHelper = DbHelper();
  final TextEditingController _aramaController = TextEditingController();

  List<UrunModel> _urunler = [];
  Map<int, KategoriModel> _kategoriler = {};
  bool _yukleniyor = true;

  // Sıralama seçenekleri
  String _siralamaAlani = 'eklenme_tarihi';
  String _siralamaYonu = 'DESC';
  String _siralamaEtiketi = 'Son Eklenen';

  @override
  void initState() {
    super.initState();
    _verileriYukle();
  }

  @override
  void dispose() {
    _aramaController.dispose();
    super.dispose();
  }

  Future<void> _verileriYukle({String aramaMetni = ''}) async {
    setState(() => _yukleniyor = true);

    List<UrunModel> urunler;

    // Kategori filtresi varsa o kategorinin ürünlerini getir
    if (widget.filtreKategoriId != null) {
      urunler = await _dbHelper.kategoriUrunleriniGetir(
        widget.filtreKategoriId!,
      );
    } else {
      // SQL LIKE ile arama + ORDER BY ile sıralama
      urunler = await _dbHelper.tumUrunleriGetir(
        aramaMetni: aramaMetni,
        siralamaAlani: _siralamaAlani,
        siralamaYonu: _siralamaYonu,
      );
    }

    final tumKategoriler = await _dbHelper.tumKategorileriGetir();
    final kategoriMap = {for (var k in tumKategoriler) k.id!: k};

    setState(() {
      _urunler = urunler;
      _kategoriler = kategoriMap;
      _yukleniyor = false;
    });
  }

  void _aramaDegisti(String deger) {
    _verileriYukle(aramaMetni: deger);
  }

  void _siralamaSecenekleriniGoster() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Sıralama Seçenekleri',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              _SiralamaSecenegi(
                etiket: 'Son Eklenen',
                secili: _siralamaEtiketi == 'Son Eklenen',
                onTap: () {
                  setState(() {
                    _siralamaAlani = 'eklenme_tarihi';
                    _siralamaYonu = 'DESC';
                    _siralamaEtiketi = 'Son Eklenen';
                  });
                  Navigator.pop(context);
                  _verileriYukle(aramaMetni: _aramaController.text);
                },
              ),
              _SiralamaSecenegi(
                etiket: 'Alfabetik (A-Z)',
                secili: _siralamaEtiketi == 'Alfabetik (A-Z)',
                onTap: () {
                  setState(() {
                    _siralamaAlani = 'ad';
                    _siralamaYonu = 'ASC';
                    _siralamaEtiketi = 'Alfabetik (A-Z)';
                  });
                  Navigator.pop(context);
                  _verileriYukle(aramaMetni: _aramaController.text);
                },
              ),
              _SiralamaSecenegi(
                etiket: 'Kategoriye Göre',
                secili: _siralamaEtiketi == 'Kategoriye Göre',
                onTap: () {
                  setState(() {
                    _siralamaAlani = 'kategori_id';
                    _siralamaYonu = 'ASC';
                    _siralamaEtiketi = 'Kategoriye Göre';
                  });
                  Navigator.pop(context);
                  _verileriYukle(aramaMetni: _aramaController.text);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool kategoriFiltresi = widget.filtreKategoriId != null;

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(
          kategoriFiltresi
              ? (widget.filtreKategoriAdi ?? 'Ürünler')
              : 'Ürünlerim',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: Colors.grey[200]),
        ),
        actions: [
          // Sıralama butonu — sadece filtre yoksa göster
          if (!kategoriFiltresi)
            IconButton(
              icon: const Icon(Icons.sort_rounded),
              tooltip: 'Sırala: $_siralamaEtiketi',
              onPressed: _siralamaSecenekleriniGoster,
            ),
        ],
      ),
      body: Column(
        children: [
          // ── Arama Çubuğu ────────────────────────────────────────────
          if (!kategoriFiltresi)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: TextField(
                controller: _aramaController,
                onChanged: _aramaDegisti,
                decoration: InputDecoration(
                  hintText: 'Ürün adı veya marka ara...',
                  prefixIcon: const Icon(Icons.search, color: Colors.grey),
                  suffixIcon: _aramaController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, color: Colors.grey),
                          onPressed: () {
                            _aramaController.clear();
                            _verileriYukle();
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(vertical: 0),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey[300]!),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey[300]!),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Colors.blue),
                  ),
                ),
              ),
            ),

          // ── Ürün Listesi ─────────────────────────────────────────────
          Expanded(
            child: _yukleniyor
                ? const Center(child: CircularProgressIndicator())
                : _urunler.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.search_off_rounded,
                              size: 60,
                              color: Colors.grey[400],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Ürün bulunamadı',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey[500],
                              ),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: () => _verileriYukle(
                          aramaMetni: _aramaController.text,
                        ),
                        child: ListView.builder(
                          padding: const EdgeInsets.only(top: 8, bottom: 80),
                          itemCount: _urunler.length,
                          itemBuilder: (context, index) {
                            final urun = _urunler[index];
                            return UrunKarti(
                              urun: urun,
                              kategori: _kategoriler[urun.kategoriId],
                              onTap: () async {
                                await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => UrunDetaySayfasi(
                                      urunId: urun.id!,
                                    ),
                                  ),
                                );
                                _verileriYukle(
                                  aramaMetni: _aramaController.text,
                                );
                              },
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
      floatingActionButton: !kategoriFiltresi
          ? FloatingActionButton(
              heroTag: 'fab_urunlerim',
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const UrunEkleDuzenleSayfasi(),
                  ),
                );
                _verileriYukle(aramaMetni: _aramaController.text);
              },
              backgroundColor: Colors.blue,
              child: const Icon(Icons.add, color: Colors.white),
            )
          : null,
    );
  }
}

// ── Sıralama Seçeneği Widget'ı ─────────────────────────────────────────────

class _SiralamaSecenegi extends StatelessWidget {
  final String etiket;
  final bool secili;
  final VoidCallback onTap;

  const _SiralamaSecenegi({
    required this.etiket,
    required this.secili,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(etiket),
      trailing: secili ? const Icon(Icons.check, color: Colors.blue) : null,
      onTap: onTap,
    );
  }
}
