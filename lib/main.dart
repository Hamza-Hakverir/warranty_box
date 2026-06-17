import 'package:flutter/material.dart';
import 'views/ana_sayfa.dart';
import 'views/urunlerim_sayfasi.dart';
import 'views/kategoriler_sayfasi.dart';
import 'views/urun_ekle_duzenle_sayfasi.dart';

void main() {
  runApp(const WarrantyBoxApp());
}

class WarrantyBoxApp extends StatelessWidget {
  const WarrantyBoxApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'WarrantyBox',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        fontFamily: 'Roboto',
        scaffoldBackgroundColor: Colors.grey[50],
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black87,
          elevation: 0,
          centerTitle: false,
        ),
        cardTheme: CardThemeData(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),
      home: const AnaEkran(),
    );
  }
}

class AnaEkran extends StatefulWidget {
  const AnaEkran({super.key});

  @override
  State<AnaEkran> createState() => _AnaEkranState();
}

class _AnaEkranState extends State<AnaEkran> {
  int _aktifSekme = 0;

  // Ürünlerim sayfasına ürün eklenince bu sayaç artırılır.
  // ValueKey değişince Flutter, UrunlerimSayfasi'nı sıfırdan oluşturur
  // ve initState → _verileriYukle() çağrılır. Böylece liste yenilenir.
  int _urunlerimYenilemeSayaci = 0;

  // Getter: her çağrıda güncel key ile UrunlerimSayfasi döner
  List<Widget> get _sayfalar => [
    const AnaSayfa(),
    UrunlerimSayfasi(key: ValueKey(_urunlerimYenilemeSayaci)),
    const KategorilerSayfasi(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _aktifSekme, children: _sayfalar),

      // Alt Navigasyon Çubuğu — 3 sekme
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _aktifSekme,
        onTap: (index) => setState(() => _aktifSekme = index),
        selectedItemColor: Colors.blue,
        unselectedItemColor: Colors.grey,
        backgroundColor: Colors.white,
        elevation: 8,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Ana Sayfa',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.inventory_2_outlined),
            activeIcon: Icon(Icons.inventory_2),
            label: 'Ürünlerim',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.grid_view_outlined),
            activeIcon: Icon(Icons.grid_view),
            label: 'Kategoriler',
          ),
        ],
      ),

      // FAB — Ürün Ekle sayfasını açar, Ürünlerim sekmesindeyken görünür
      floatingActionButton: _aktifSekme == 1
          ? null // Ürünlerim sayfasının kendi FAB'ı var
          : FloatingActionButton(
              heroTag: 'fab_ana_ekran',
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const UrunEkleDuzenleSayfasi(),
                  ),
                );
                // Ürünlerim sekmesine geç ve listeyi yenile.
                // Sayacı artırarak UrunlerimSayfasi'nın key'ini değiştiriyoruz;
                // Flutter yeni key'i görünce sayfayı sıfırdan oluşturur
                // ve initState içindeki _verileriYukle() tekrar çalışır.
                setState(() {
                  _aktifSekme = 1;
                  _urunlerimYenilemeSayaci++;
                });
              },
              backgroundColor: Colors.blue,
              child: const Icon(Icons.add, color: Colors.white),
            ),
    );
  }
}
