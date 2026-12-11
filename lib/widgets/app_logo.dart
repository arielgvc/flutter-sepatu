import 'package:flutter/material.dart';

import '../main.dart';
import 'shoe_art.dart';

/// Logo aplikasi: kotak membulat berisi sepatu + nama aplikasi.
class AppLogo extends StatelessWidget {
  final double size;
  final bool light; // true = untuk latar berwarna (logo putih)

  const AppLogo({super.key, this.size = 96, this.light = false});

  @override
  Widget build(BuildContext context) {
    final textColor = light ? Colors.white : MyApp.dark;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          padding: EdgeInsets.all(size * 0.12),
          decoration: BoxDecoration(
            color: light ? Colors.white : MyApp.primary,
            borderRadius: BorderRadius.circular(size * 0.3),
            boxShadow: const [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 16,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: Center(
            child: Transform.rotate(
              angle: -0.12,
              child: ShoeArt(
                color: light ? MyApp.primary : Colors.white,
                soleColor: light ? MyApp.dark : MyApp.peach,
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Toko Sepatu',
          style: TextStyle(
            fontSize: size * 0.28,
            fontWeight: FontWeight.w800,
            color: textColor,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          'Langkah nyaman, gaya maksimal',
          style: TextStyle(
            fontSize: size * 0.13,
            color: textColor.withOpacity(0.85),
          ),
        ),
      ],
    );
  }
}
