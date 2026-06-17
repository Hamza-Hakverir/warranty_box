import 'package:flutter/material.dart';
import '../models/kategori_model.dart';

class KategoriKarti extends StatelessWidget {
  final KategoriModel kategori;
  final int toplamUrun;
  final int aktifGaranti;
  final VoidCallback onTap;

  const KategoriKarti({
    super.key,
    required this.kategori,
    required this.toplamUrun,
    required this.aktifGaranti,
    required this.onTap,
  });

  // Renk kodunu Color nesnesine dönüştürür
  Color get _renk {
    return Color(int.parse('FF${kategori.renkKodu}', radix: 16));
  }

  // İkon adını IconData'ya dönüştürür
  IconData get _ikon {
    switch (kategori.ikonAdi) {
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

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Kategori ikonu — sol
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: _renk.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(_ikon, color: _renk, size: 30),
              ),
              const SizedBox(width: 16),

              // Kategori adı — orta
              Expanded(
                child: Text(
                  kategori.ad,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              // İstatistikler — sağ
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '$toplamUrun ürün',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey[700],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF4CAF50).withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '$aktifGaranti aktif',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF4CAF50),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
