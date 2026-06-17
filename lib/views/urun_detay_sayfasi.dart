import 'package:flutter/material.dart';
import '../database/db_helper.dart';
import '../models/urun_model.dart';
import '../models/kategori_model.dart';
import '../models/urun_notu_model.dart';
import '../widgets/durum_rozeti.dart';
import 'urun_ekle_duzenle_sayfasi.dart';

class UrunDetaySayfasi extends StatefulWidget {
  final int urunId;

  const UrunDetaySayfasi({super.key, required this.urunId});

  @override
  State<UrunDetaySayfasi> createState() => _UrunDetaySayfasiState();
}

class _UrunDetaySayfasiState extends State<UrunDetaySayfasi> {
  final DbHelper _dbHelper = DbHelper();

  UrunModel? _urun;
  KategoriModel? _kategori;
  List<UrunNotuModel> _notlar = [];
  bool _yukleniyor = true;

  @override
  void initState() {
    super.initState();
    _verileriYukle();
  }

  Future<void> _verileriYukle() async {
    setState(() => _yukleniyor = true);

    final urun = await _dbHelper.urunGetirById(widget.urunId);
    if (urun == null) {
      if (mounted) Navigator.pop(context);
      return;
    }

    final kategori = await _dbHelper.kategoriGetirById(urun.kategoriId);
    final notlar = await _dbHelper.urunNotlariniGetir(urun.id!);

    setState(() {
      _urun = urun;
      _kategori = kategori;
      _notlar = notlar;
      _yukleniyor = false;
    });
  }

  // Renk kodunu Color'a dönüştür
  Color _kategoriRengi() {
    if (_kategori == null) return Colors.grey;
    return Color(int.parse('FF${_kategori!.renkKodu}', radix: 16));
  }

  // Garanti progress bar yüzdesi (ne kadar geçti)
  double _garantiYuzdesi() {
    if (_urun == null) return 0;
    final baslangic = DateTime.parse(_urun!.satinAlmaTarihi);
    final bitis = _urun!.garantiBitisTarihi;
    final bugun = DateTime.now();

    final toplamGun = bitis.difference(baslangic).inDays;
    if (toplamGun <= 0) return 1.0;

    final gecenGun = bugun.difference(baslangic).inDays;
    return (gecenGun / toplamGun).clamp(0.0, 1.0);
  }

  // Garanti birimini Türkçe yaz
  String _birimMetni(String birim, int sure) {
    switch (birim) {
      case 'gun':
        return '$sure Gün';
      case 'ay':
        return '$sure Ay';
      case 'yil':
        return '$sure Yıl';
      default:
        return '$sure $birim';
    }
  }

  // Tarihi gün.ay.yıl formatında göster
  String _tarihFormatla(String tarih) {
    final dt = DateTime.parse(tarih);
    return '${dt.day.toString().padLeft(2, '0')}.${dt.month.toString().padLeft(2, '0')}.${dt.year}';
  }

  // ── Ürün Silme ────────────────────────────────────────────────────────────

  Future<void> _urunSil() async {
    final onaylandi = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ürünü Sil'),
        content: Text(
          '"${_urun!.ad}" ürününü silmek istediğinizden emin misiniz?\nBu ürüne ait tüm notlar da silinecektir.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('İptal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Sil'),
          ),
        ],
      ),
    );

    if (onaylandi == true) {
      await _dbHelper.urunSil(_urun!.id!);
      if (mounted) Navigator.pop(context);
    }
  }

  // ── Not Ekleme / Düzenleme BottomSheet ───────────────────────────────────

  void _notBottomSheetGoster({UrunNotuModel? mevcutNot}) {
    final controller = TextEditingController(
      text: mevcutNot?.notIcerigi ?? '',
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 20,
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                mevcutNot == null ? 'Not Ekle' : 'Notu Düzenle',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: controller,
                maxLines: 4,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: 'Notunuzu buraya yazın...',
                  filled: true,
                  fillColor: Colors.grey[100],
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () async {
                    final icerik = controller.text.trim();

                    // Boş not eklenemez
                    if (icerik.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Not içeriği boş bırakılamaz'),
                          backgroundColor: Colors.red,
                        ),
                      );
                      return;
                    }

                    final bugun = DateTime.now();
                    final tarihStr =
                        '${bugun.year}-${bugun.month.toString().padLeft(2, '0')}-${bugun.day.toString().padLeft(2, '0')}';

                    if (mevcutNot == null) {
                      // Yeni not ekle
                      await _dbHelper.notEkle(
                        UrunNotuModel(
                          urunId: _urun!.id!,
                          notIcerigi: icerik,
                          eklemeTarihi: tarihStr,
                        ),
                      );
                    } else {
                      // Mevcut notu güncelle
                      await _dbHelper.notGuncelle(
                        UrunNotuModel(
                          id: mevcutNot.id,
                          urunId: mevcutNot.urunId,
                          notIcerigi: icerik,
                          eklemeTarihi: mevcutNot.eklemeTarihi,
                        ),
                      );
                    }

                    if (context.mounted) {
                      Navigator.pop(context);
                      _verileriYukle();
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    mevcutNot == null ? 'Kaydet' : 'Güncelle',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ── Not Silme ─────────────────────────────────────────────────────────────

  Future<void> _notSil(UrunNotuModel not) async {
    final onaylandi = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Notu Sil'),
        content: const Text('Bu notu silmek istediğinizden emin misiniz?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('İptal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Sil'),
          ),
        ],
      ),
    );

    if (onaylandi == true) {
      await _dbHelper.notSil(not.id!);
      _verileriYukle();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_yukleniyor) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final urun = _urun!;
    final yuzdesi = _garantiYuzdesi();

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(
          urun.ad,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          overflow: TextOverflow.ellipsis,
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: Colors.grey[200]),
        ),
        actions: [
          // Düzenle butonu
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => UrunEkleDuzenleSayfasi(urun: urun),
                ),
              );
              _verileriYukle();
            },
          ),
          // Sil butonu
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.red),
            onPressed: _urunSil,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ── Kalan Gün Kartı ─────────────────────────────────────────
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          urun.marka,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _kategori?.ad ?? 'Kategori',
                          style: TextStyle(
                            fontSize: 13,
                            color: _kategoriRengi(),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    DurumRozeti(kalanGun: urun.kalanGun),
                  ],
                ),
                const SizedBox(height: 20),

                // Kalan gün — büyük ve renkli
                Center(
                  child: Column(
                    children: [
                      Text(
                        urun.kalanGun < 0
                            ? '${urun.kalanGun.abs()}'
                            : '${urun.kalanGun}',
                        style: TextStyle(
                          fontSize: 64,
                          fontWeight: FontWeight.bold,
                          color: urun.durumRengi,
                          height: 1,
                        ),
                      ),
                      Text(
                        urun.kalanGun < 0
                            ? 'gün geçti'
                            : urun.kalanGun == 0
                                ? 'Bugün bitiyor!'
                                : 'gün kaldı',
                        style: TextStyle(
                          fontSize: 16,
                          color: urun.durumRengi,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Progress bar
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: yuzdesi,
                    backgroundColor: Colors.grey[200],
                    valueColor: AlwaysStoppedAnimation<Color>(urun.durumRengi),
                    minHeight: 10,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Garantinin %${(yuzdesi * 100).toStringAsFixed(0)}\'i kullanıldı',
                  style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // ── Ürün Bilgileri ───────────────────────────────────────────
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Ürün Bilgileri',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                ),
                const Divider(height: 20),
                _BilgiSatiri(
                  etiket: 'Satın Alma Tarihi',
                  deger: _tarihFormatla(urun.satinAlmaTarihi),
                ),
                _BilgiSatiri(
                  etiket: 'Garanti Süresi',
                  deger: _birimMetni(urun.garantiBirim, urun.garantiSure),
                ),
                _BilgiSatiri(
                  etiket: 'Garanti Bitiş',
                  deger: _tarihFormatla(
                    '${urun.garantiBitisTarihi.year}-${urun.garantiBitisTarihi.month.toString().padLeft(2, '0')}-${urun.garantiBitisTarihi.day.toString().padLeft(2, '0')}',
                  ),
                ),
                _BilgiSatiri(
                  etiket: 'Eklenme Tarihi',
                  deger: _tarihFormatla(urun.eklemeTarihi),
                  sonSatir: true,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // ── Notlar Bölümü ────────────────────────────────────────────
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Notlar',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
              TextButton.icon(
                onPressed: () => _notBottomSheetGoster(),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Not Ekle'),
                style: TextButton.styleFrom(foregroundColor: Colors.blue),
              ),
            ],
          ),
          const SizedBox(height: 8),

          if (_notlar.isEmpty)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(
                  'Henüz not eklenmedi',
                  style: TextStyle(color: Colors.grey[500], fontSize: 14),
                ),
              ),
            )
          else
            ..._notlar.map(
              (not) => Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 6,
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(not.notIcerigi, style: const TextStyle(fontSize: 14)),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _tarihFormatla(not.eklemeTarihi),
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey[500],
                          ),
                        ),
                        Row(
                          children: [
                            GestureDetector(
                              onTap: () =>
                                  _notBottomSheetGoster(mevcutNot: not),
                              child: Text(
                                'Düzenle',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.blue[600],
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            GestureDetector(
                              onTap: () => _notSil(not),
                              child: const Text(
                                'Sil',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.red,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

          const SizedBox(height: 40),
        ],
      ),
    );
  }
}

// ── Bilgi Satırı Widget'ı ──────────────────────────────────────────────────

class _BilgiSatiri extends StatelessWidget {
  final String etiket;
  final String deger;
  final bool sonSatir;

  const _BilgiSatiri({
    required this.etiket,
    required this.deger,
    this.sonSatir = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              etiket,
              style: TextStyle(fontSize: 14, color: Colors.grey[600]),
            ),
            Text(
              deger,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        if (!sonSatir)
          Divider(height: 16, color: Colors.grey[100]),
      ],
    );
  }
}
