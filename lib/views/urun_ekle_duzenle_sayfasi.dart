import 'package:flutter/material.dart';
import '../database/db_helper.dart';
import '../models/urun_model.dart';
import '../models/urun_notu_model.dart';
import '../models/kategori_model.dart';

class UrunEkleDuzenleSayfasi extends StatefulWidget {
  // null → yeni ekleme modu | dolu → düzenleme modu
  final UrunModel? urun;

  const UrunEkleDuzenleSayfasi({super.key, this.urun});

  @override
  State<UrunEkleDuzenleSayfasi> createState() =>
      _UrunEkleDuzenleSayfasiState();
}

class _UrunEkleDuzenleSayfasiState extends State<UrunEkleDuzenleSayfasi> {
  final _formKey = GlobalKey<FormState>();
  final DbHelper _dbHelper = DbHelper();

  // Form kontrolcüleri
  final _adController = TextEditingController();
  final _markaController = TextEditingController();
  final _garantiSureController = TextEditingController();
  final _notController = TextEditingController(); // İsteğe bağlı not alanı

  List<KategoriModel> _kategoriler = [];
  KategoriModel? _seciliKategori;
  DateTime? _satinAlmaTarihi;
  String _garantiBirim = 'ay'; // varsayılan: ay

  bool _kaydediliyor = false;
  bool get _duzenlemeModunda => widget.urun != null;

  @override
  void initState() {
    super.initState();
    _kategorileriYukle();
  }

  @override
  void dispose() {
    _adController.dispose();
    _markaController.dispose();
    _garantiSureController.dispose();
    _notController.dispose();
    super.dispose();
  }

  Future<void> _kategorileriYukle() async {
    final kategoriler = await _dbHelper.tumKategorileriGetir();
    setState(() {
      _kategoriler = kategoriler;

      // Düzenleme modunda mevcut verileri forma yükle
      if (_duzenlemeModunda) {
        final urun = widget.urun!;
        _adController.text = urun.ad;
        _markaController.text = urun.marka;
        _garantiSureController.text = urun.garantiSure.toString();
        _garantiBirim = urun.garantiBirim;
        _satinAlmaTarihi = DateTime.parse(urun.satinAlmaTarihi);
        _seciliKategori = kategoriler.firstWhere(
          (k) => k.id == urun.kategoriId,
          orElse: () => kategoriler.first,
        );
      }
    });
  }

  // Garanti bitiş tarihi önizlemesini hesaplar
  DateTime? get _garantiBitisTarihi {
    if (_satinAlmaTarihi == null) return null;
    final sure = int.tryParse(_garantiSureController.text);
    if (sure == null || sure <= 0) return null;

    switch (_garantiBirim) {
      case 'gun':
        return _satinAlmaTarihi!.add(Duration(days: sure));
      case 'ay':
        return DateTime(
          _satinAlmaTarihi!.year,
          _satinAlmaTarihi!.month + sure,
          _satinAlmaTarihi!.day,
        );
      case 'yil':
        return DateTime(
          _satinAlmaTarihi!.year + sure,
          _satinAlmaTarihi!.month,
          _satinAlmaTarihi!.day,
        );
      default:
        return null;
    }
  }

  Future<void> _tarihSec() async {
    final secilen = await showDatePicker(
      context: context,
      initialDate: _satinAlmaTarihi ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(), // Bugünden ileri tarih seçilemez
      helpText: 'Satın Alma Tarihi Seçin',
      cancelText: 'İptal',
      confirmText: 'Tamam',
    );

    if (secilen != null) {
      setState(() => _satinAlmaTarihi = secilen);
    }
  }

  Future<void> _kaydet() async {
    if (!_formKey.currentState!.validate()) return;
    if (_satinAlmaTarihi == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lütfen satın alma tarihini seçin'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    if (_seciliKategori == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lütfen kategori seçin'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _kaydediliyor = true);

    try {
      final bugun = DateTime.now();
      final eklemeTarihi =
          '${bugun.year}-${bugun.month.toString().padLeft(2, '0')}-${bugun.day.toString().padLeft(2, '0')}';

      final satinAlmaStr =
          '${_satinAlmaTarihi!.year}-${_satinAlmaTarihi!.month.toString().padLeft(2, '0')}-${_satinAlmaTarihi!.day.toString().padLeft(2, '0')}';

      final yeniUrun = UrunModel(
        id: widget.urun?.id,
        ad: _adController.text.trim(),
        marka: _markaController.text.trim(),
        kategoriId: _seciliKategori!.id!,
        satinAlmaTarihi: satinAlmaStr,
        garantiSure: int.parse(_garantiSureController.text),
        garantiBirim: _garantiBirim,
        eklemeTarihi: _duzenlemeModunda
            ? widget.urun!.eklemeTarihi
            : eklemeTarihi,
      );

      int? yeniUrunId;
      if (_duzenlemeModunda) {
        await _dbHelper.urunGuncelle(yeniUrun);
        yeniUrunId = yeniUrun.id;
      } else {
        yeniUrunId = await _dbHelper.urunEkle(yeniUrun);
      }

      // Eğer not alanı doluysa notu kaydet
      final notMetni = _notController.text.trim();
      if (notMetni.isNotEmpty && yeniUrunId != null) {
        await _dbHelper.notEkle(
          UrunNotuModel(
            urunId: yeniUrunId,
            notIcerigi: notMetni,
            eklemeTarihi: eklemeTarihi,
          ),
        );
      }

      if (mounted) Navigator.pop(context);
    } catch (e) {
      // Hata olursa butonu tekrar aktif et ve hata mesajı göster
      if (mounted) {
        setState(() => _kaydediliyor = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Kayıt sırasında hata oluştu: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(
          _duzenlemeModunda ? 'Ürünü Düzenle' : 'Yeni Ürün Ekle',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: Colors.grey[200]),
        ),
      ),
      body: _kategoriler.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // ── Ürün Adı ──────────────────────────────────────────
                  _FormBasligi(baslik: 'Ürün Adı'),
                  TextFormField(
                    controller: _adController,
                    decoration: _inputDecoration('Örn: MacBook Pro 14"'),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) {
                        return 'Ürün adı boş bırakılamaz';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // ── Marka ─────────────────────────────────────────────
                  _FormBasligi(baslik: 'Marka'),
                  TextFormField(
                    controller: _markaController,
                    decoration: _inputDecoration('Örn: Apple'),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) {
                        return 'Marka boş bırakılamaz';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // ── Kategori ──────────────────────────────────────────
                  _FormBasligi(baslik: 'Kategori'),
                  DropdownButtonFormField<KategoriModel>(
                    value: _seciliKategori,
                    decoration: _inputDecoration('Kategori seçin'),
                    items: _kategoriler
                        .map(
                          (k) => DropdownMenuItem(
                            value: k,
                            child: Text(k.ad),
                          ),
                        )
                        .toList(),
                    onChanged: (v) => setState(() => _seciliKategori = v),
                    validator: (v) =>
                        v == null ? 'Lütfen kategori seçin' : null,
                  ),
                  const SizedBox(height: 16),

                  // ── Satın Alma Tarihi ──────────────────────────────────
                  _FormBasligi(baslik: 'Satın Alma Tarihi'),
                  GestureDetector(
                    onTap: _tarihSec,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 15,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(color: Colors.grey[300]!),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.calendar_today,
                            color: Colors.grey[600],
                            size: 18,
                          ),
                          const SizedBox(width: 10),
                          Text(
                            _satinAlmaTarihi == null
                                ? 'Tarih seçin'
                                : '${_satinAlmaTarihi!.day.toString().padLeft(2, '0')}.${_satinAlmaTarihi!.month.toString().padLeft(2, '0')}.${_satinAlmaTarihi!.year}',
                            style: TextStyle(
                              fontSize: 15,
                              color: _satinAlmaTarihi == null
                                  ? Colors.grey[500]
                                  : Colors.black87,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // ── Garanti Süresi ve Birimi ───────────────────────────
                  _FormBasligi(baslik: 'Garanti Süresi'),
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: TextFormField(
                          controller: _garantiSureController,
                          keyboardType: TextInputType.number,
                          decoration: _inputDecoration('Örn: 2'),
                          onChanged: (_) => setState(() {}),
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) {
                              return 'Süre boş bırakılamaz';
                            }
                            final sayi = int.tryParse(v);
                            if (sayi == null || sayi <= 0) {
                              return 'Geçerli bir süre girin';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 3,
                        child: DropdownButtonFormField<String>(
                          value: _garantiBirim,
                          decoration: _inputDecoration('Birim'),
                          items: const [
                            DropdownMenuItem(
                              value: 'gun',
                              child: Text('Gün'),
                            ),
                            DropdownMenuItem(
                              value: 'ay',
                              child: Text('Ay'),
                            ),
                            DropdownMenuItem(
                              value: 'yil',
                              child: Text('Yıl'),
                            ),
                          ],
                          onChanged: (v) {
                            if (v != null) setState(() => _garantiBirim = v);
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // ── Garanti Bitiş Tarihi Önizleme ─────────────────────
                  if (_garantiBitisTarihi != null)
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.blue.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.blue.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.info_outline,
                            color: Colors.blue,
                            size: 18,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Garanti bitiş tarihi: ${_garantiBitisTarihi!.day.toString().padLeft(2, '0')}.${_garantiBitisTarihi!.month.toString().padLeft(2, '0')}.${_garantiBitisTarihi!.year}',
                              style: const TextStyle(
                                color: Colors.blue,
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                  const SizedBox(height: 20),

                  // ── Not Alanı (İsteğe Bağlı) ──────────────────────────
                  _FormBasligi(baslik: 'Not (İsteğe Bağlı)'),
                  TextFormField(
                    controller: _notController,
                    maxLines: 3,
                    decoration: _inputDecoration(
                      'Fatura no, seri no veya hatırlatıcı not...',
                    ),
                    // validator yok — boş geçilebilir
                  ),

                  const SizedBox(height: 32),

                  // ── Kaydet Butonu ──────────────────────────────────────
                  SizedBox(
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _kaydediliyor ? null : _kaydet,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        elevation: 0,
                      ),
                      child: _kaydediliyor
                          ? const CircularProgressIndicator(color: Colors.white)
                          : Text(
                              _duzenlemeModunda ? 'Güncelle' : 'Kaydet',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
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
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.red),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.red),
      ),
    );
  }
}

class _FormBasligi extends StatelessWidget {
  final String baslik;
  const _FormBasligi({required this.baslik});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        baslik,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: Colors.black54,
        ),
      ),
    );
  }
}
