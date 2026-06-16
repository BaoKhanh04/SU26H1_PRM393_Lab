import 'package:flutter/material.dart';

class EnhancedCounterScreen extends StatefulWidget {
  const EnhancedCounterScreen({super.key});

  @override
  State<EnhancedCounterScreen> createState() => _EnhancedCounterScreenState();
}

class _EnhancedCounterScreenState extends State<EnhancedCounterScreen> {
  int _counter = 0;

  void _incrementCounter() {
    setState(() {
      _counter++;
    });
  }

  void _decrementCounter() {
    setState(() {
      _counter--;
    });
  }

  void _resetCounter() {
    setState(() {
      _counter = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool isCritical = _counter > 10;

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A), // Slate 900
      appBar: AppBar(
        title: const Text(
          'Enhanced Counter',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white70),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white70),
      ),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Warning Notification Banner (Conditional Rendering)
                AnimatedOpacity(
                  opacity: isCritical ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 300),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 24),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.redAccent.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Colors.redAccent.withOpacity(0.3),
                        width: 1.0,
                      ),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.warning_amber_rounded, color: Colors.redAccent, size: 20),
                        SizedBox(width: 8),
                        Text(
                          'Warning: Counter exceeded 10!',
                          style: TextStyle(
                            color: Colors.redAccent,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Counter Display Panel
                Container(
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.03),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isCritical 
                          ? Colors.redAccent.withOpacity(0.4) 
                          : Colors.cyanAccent.withOpacity(0.2),
                      width: 2.0,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: isCritical 
                            ? Colors.redAccent.withOpacity(0.1) 
                            : Colors.cyanAccent.withOpacity(0.05),
                        blurRadius: 30,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'CURRENT COUNT',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.white.withOpacity(0.4),
                          letterSpacing: 2.0,
                        ),
                      ),
                      const SizedBox(height: 12),
                      // Animated text style that shifts from neon-cyan to neon-red
                      AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 250),
                        style: TextStyle(
                          fontSize: 72,
                          fontWeight: FontWeight.w900,
                          color: isCritical ? Colors.redAccent : Colors.cyanAccent,
                          shadows: [
                            Shadow(
                              color: isCritical ? Colors.redAccent.withOpacity(0.5) : Colors.cyanAccent.withOpacity(0.5),
                              blurRadius: 15,
                            ),
                          ],
                        ),
                        child: Text('$_counter'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 50),

                // Control Buttons Panel
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Decrement Button
                    _buildActionButton(
                      onPressed: _decrementCounter,
                      icon: Icons.remove_rounded,
                      heroTag: 'dec_btn',
                      color: Colors.white.withOpacity(0.08),
                      iconColor: Colors.white,
                    ),
                    const SizedBox(width: 20),

                    // Reset Button
                    _buildActionButton(
                      onPressed: _resetCounter,
                      icon: Icons.refresh_rounded,
                      heroTag: 'reset_btn',
                      color: Colors.amber.withOpacity(0.15),
                      iconColor: Colors.amberAccent,
                    ),
                    const SizedBox(width: 20),

                    // Increment Button
                    _buildActionButton(
                      onPressed: _incrementCounter,
                      icon: Icons.add_rounded,
                      heroTag: 'inc_btn',
                      color: Colors.cyanAccent.withOpacity(0.15),
                      iconColor: Colors.cyanAccent,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required VoidCallback onPressed,
    required IconData icon,
    required String heroTag,
    required Color color,
    required Color iconColor,
  }) {
    return Container(
      width: 68,
      height: 68,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(
          color: iconColor.withOpacity(0.2),
          width: 1.0,
        ),
      ),
      child: IconButton(
        onPressed: onPressed,
        icon: Icon(icon, color: iconColor, size: 28),
        splashRadius: 32,
      ),
    );
  }
}
