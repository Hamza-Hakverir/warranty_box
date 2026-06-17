import 'package:flutter/material.dart';
import '../models/urun_model.dart';
import '../models/kategori_model.dart';
import 'durum_rozeti.dart';

class UrunKarti extends StatelessWidget {
  final UrunModel urun;
  final KategoriModel? kategori;
  final VoidCallback onTap;

  const UrunKarti({
    super.key,
    required this.urun,
    required this.kategori,
    required this.onTap,
  });

  // Renk kodunu Color nesnesine dönüştürür (veritabanında "2196F3" formatında)
  Color _kategoriRengi() {
    if (kategori == null) return Colors.grey;
    return Color(int.parse('FF${kategori!.renkKodu}', radix: 16));
  }

  // İkon adını IconData'ya dönüştürür
  IconData _kategoriIkonu() {
    switch (kategori?.ikonAdi) {
      case 'devices':
        return Icons.devices;
      case 'kitchen':
        return Icons.kitchen;
      case 'checkroom':
        return Icons.checkroom;
      case 'chair':
        return Icons.chair;
      case 'build':
        return Icons.build;
      case 'category':
        return Icons.category;
      default:
        return Icons.inventory_2;
    }
  }

  // Kalan günü okunabilir formatta gösterir
  String _kalanGunMetni() {
    final gun = urun.kalanGun;
    if (gun < 0) {
      return '${gun.abs()} gün geçti';
    } else if (gun == 0) {
      return 'Bugün bitiyor';
    } else {
      return '$gun gün kaldı';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              // Kategori ikonu — sol taraf
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: _kategoriRengi().withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(_kategoriIkonu(), color: _kategoriRengi(), size: 26),
              ),
              const SizedBox(width: 14),

              // Ürün bilgileri — orta
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      urun.ad,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      urun.marka,
                      style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _kalanGunMetni(),
                      style: TextStyle(
                        fontSize: 12,
                        color: urun.durumRengi,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),

              // Durum rozeti — sağ taraf
              DurumRozeti(kalanGun: urun.kalanGun),
            ],
          ),
        ),
      ),
    );
  }
}
