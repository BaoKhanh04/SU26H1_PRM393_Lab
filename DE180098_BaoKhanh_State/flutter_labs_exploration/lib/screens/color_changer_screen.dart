import 'dart:math';
import 'package:flutter/material.dart';

class ColorChangerScreen extends StatefulWidget {
  const ColorChangerScreen({super.key});

  @override
  State<ColorChangerScreen> createState() => _ColorChangerScreenState();
}

class _ColorChangerScreenState extends State<ColorChangerScreen> {
  Color _backgroundColor = const Color(0xFFF1F5F9); // slate 100
  String _colorName = 'Default Slate';
  final Random _random = Random();

  void _setColor(Color color, String name) {
    setState(() {
      _backgroundColor = color;
      _colorName = name;
    });
  }

  void _generateRandomColor() {
    final int r = _random.nextInt(256);
    final int g = _random.nextInt(256);
    final int b = _random.nextInt(256);
    final Color randomColor = Color.fromARGB(255, r, g, b);
    
    setState(() {
      _backgroundColor = randomColor;
      _colorName = 'Custom (RGB: $r, $g, $b)';
    });
  }

  String _getHexCode(Color color) {
    return '#${color.value.toRadixString(16).substring(2).toUpperCase()}';
  }

  @override
  Widget build(BuildContext context) {
    // Dynamic contrast styling based on background luminance
    final double luminance = _backgroundColor.computeLuminance();
    final Color textColor = luminance > 0.5 ? const Color(0xFF0F172A) : Colors.white;
    final Color cardColor = luminance > 0.5 ? Colors.black.withOpacity(0.06) : Colors.white.withOpacity(0.12);
    final Color borderColor = luminance > 0.5 ? Colors.black.withOpacity(0.1) : Colors.white.withOpacity(0.2);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Color Changer',
          style: TextStyle(fontWeight: FontWeight.bold, color: textColor),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: textColor),
      ),
      // AnimatedContainer gives smooth background transitions when states change
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 500),
        color: _backgroundColor,
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Color Information HUD Card
                  Container(
                    width: double.infinity,
                    constraints: const BoxConstraints(maxWidth: 360),
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: borderColor, width: 1.5),
                    ),
                    child: Column(
                      children: [
                        Text(
                          'ACTIVE COLOR',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: textColor.withOpacity(0.6),
                            letterSpacing: 2.0,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _colorName,
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: textColor,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: textColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            _getHexCode(_backgroundColor),
                            style: TextStyle(
                              fontSize: 16,
                              fontFamily: 'monospace',
                              fontWeight: FontWeight.bold,
                              color: textColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 50),

                  // Preset Color Control Title
                  Text(
                    'SELECT A PRESET',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: textColor.withOpacity(0.6),
                      letterSpacing: 2.0,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Red, Green, Blue buttons Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildColorButton(
                        color: const Color(0xFFEF4444), // Crimson/Red
                        name: 'Vibrant Red',
                        label: 'RED',
                        textColor: textColor,
                      ),
                      const SizedBox(width: 14),
                      _buildColorButton(
                        color: const Color(0xFF10B981), // Emerald/Green
                        name: 'Emerald Green',
                        label: 'GREEN',
                        textColor: textColor,
                      ),
                      const SizedBox(width: 14),
                      _buildColorButton(
                        color: const Color(0xFF3B82F6), // Royal Blue
                        name: 'Royal Blue',
                        label: 'BLUE',
                        textColor: textColor,
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),

                  // Random Color Button
                  SizedBox(
                    width: 220,
                    height: 52,
                    child: OutlinedButton.icon(
                      icon: Icon(Icons.casino_outlined, color: textColor),
                      label: Text(
                        'RANDOM COLOR',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.0,
                          color: textColor,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: textColor.withOpacity(0.5), width: 1.5),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        splashFactory: InkRipple.splashFactory,
                      ),
                      onPressed: _generateRandomColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildColorButton({
    required Color color,
    required String name,
    required String label,
    required Color textColor,
  }) {
    return Container(
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          elevation: 2,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        onPressed: () => _setColor(color, name),
        child: Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 1.0,
          ),
        ),
      ),
    );
  }
}
