import 'package:flutter/material.dart';

class DurumRozeti extends StatelessWidget {
  final int kalanGun;

  const DurumRozeti({super.key, required this.kalanGun});

  // Kalan güne göre arka plan rengini döner
  Color _arkaPlanRengi() {
    if (kalanGun > 30) {
      return const Color(0xFF4CAF50); // Yeşil
    } else if (kalanGun >= 1) {
      return const Color(0xFFFFC107); // Sarı
    } else {
      return const Color(0xFFF44336); // Kırmızı
    }
  }

  // Kalan güne göre etiket metnini döner
  String _etiketMetni() {
    if (kalanGun > 30) {
      return 'Aktif';
    } else if (kalanGun >= 1) {
      return 'Yaklaşıyor';
    } else {
      return 'Süresi Doldu';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: _arkaPlanRengi(),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        _etiketMetni(),
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
