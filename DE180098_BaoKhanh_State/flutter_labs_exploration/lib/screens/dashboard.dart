import 'package:flutter/material.dart';

// Import all the screens
import 'profile_card_screen.dart';
import 'business_card_screen.dart';
import 'product_display_screen.dart';
import 'enhanced_counter_screen.dart';
import 'color_changer_screen.dart';
import 'student_form_screen.dart';
import 'coffee_shop_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0F172A), Color(0xFF1E1B4B)], // Slate-900 to Indigo-950
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              // Custom Animated App Bar
              SliverAppBar(
                expandedHeight: 180.0,
                floating: false,
                pinned: true,
                backgroundColor: const Color(0xFF0F172A),
                elevation: 0,
                flexibleSpace: FlexibleSpaceBar(
                  centerTitle: false,
                  titlePadding: const EdgeInsets.only(left: 20, bottom: 16),
                  title: const Text(
                    'Flutter Explorations',
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      fontSize: 22,
                      letterSpacing: 0.5,
                    ),
                  ),
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      Positioned(
                        right: -40,
                        top: -40,
                        child: CircleAvatar(
                          radius: 100,
                          backgroundColor: Colors.cyanAccent.withOpacity(0.05),
                        ),
                      ),
                      Positioned(
                        left: 40,
                        top: 60,
                        child: CircleAvatar(
                          radius: 40,
                          backgroundColor: Colors.purpleAccent.withOpacity(0.05),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 40, 20, 0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 10),
                            Text(
                              'Interactive UI Showcase',
                              style: TextStyle(
                                color: Colors.cyanAccent.withOpacity(0.8),
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 2.0,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // StatelessWidget Section Header
              _buildSectionHeader('STATELESS WIDGET LABS', 'Static layout & structures'),

              // Stateless Widgets Grid/List
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    _buildShowcaseCard(
                      context: context,
                      title: 'Personal Profile Card',
                      subtitle: 'CircleAvatar, Custom Badges, and Social Links.',
                      icon: Icons.person_pin_rounded,
                      color: Colors.cyanAccent,
                      destination: const ProfileCardScreen(),
                    ),
                    const SizedBox(height: 14),
                    _buildShowcaseCard(
                      context: context,
                      title: 'Business Card App',
                      subtitle: 'Sleek executive layout with micro spacing.',
                      icon: Icons.contact_mail_rounded,
                      color: Colors.amberAccent,
                      destination: const BusinessCardScreen(),
                    ),
                    const SizedBox(height: 14),
                    _buildShowcaseCard(
                      context: context,
                      title: 'Product Display Screen',
                      subtitle: 'Reusable Product Card, Badges & Shopping elements.',
                      icon: Icons.shopping_bag_rounded,
                      color: const Color(0xFF10B981),
                      destination: const ProductDisplayScreen(),
                    ),
                  ]),
                ),
              ),

              // StatefulWidget Section Header
              _buildSectionHeader('STATEFUL WIDGET LABS', 'Dynamic actions & state management'),

              // Stateful Widgets Grid/List
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    _buildShowcaseCard(
                      context: context,
                      title: 'Enhanced Counter App',
                      subtitle: 'Stateful operations with dynamic color warning.',
                      icon: Icons.add_circle_outline_rounded,
                      color: const Color(0xFFF43F5E),
                      destination: const EnhancedCounterScreen(),
                    ),
                    const SizedBox(height: 14),
                    _buildShowcaseCard(
                      context: context,
                      title: 'Background Color Changer',
                      subtitle: 'Animated backgrounds & luminance contract control.',
                      icon: Icons.color_lens_rounded,
                      color: Colors.lightBlueAccent,
                      destination: const ColorChangerScreen(),
                    ),
                    const SizedBox(height: 14),
                    _buildShowcaseCard(
                      context: context,
                      title: 'Student Information Form',
                      subtitle: 'Input verification with animated ID badge render.',
                      icon: Icons.assignment_ind_rounded,
                      color: const Color(0xFF8B5CF6),
                      destination: const StudentFormScreen(),
                    ),
                    const SizedBox(height: 14),
                    _buildShowcaseCard(
                      context: context,
                      title: 'Coffee Shop Ordering App',
                      subtitle: 'Real-time pricing list, quantities, and receipt details.',
                      icon: Icons.coffee_rounded,
                      color: Colors.orangeAccent,
                      destination: const CoffeeShopScreen(),
                    ),
                    const SizedBox(height: 30),
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, String subtitle) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w900,
                color: Colors.white60,
                letterSpacing: 2.0,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 14,
                color: Colors.white.withOpacity(0.35),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShowcaseCard({
    required BuildContext context,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required Widget destination,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.04),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withOpacity(0.08),
          width: 1.0,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => destination),
              );
            },
            splashColor: color.withOpacity(0.1),
            highlightColor: color.withOpacity(0.05),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 22.0),
              child: Row(
                children: [
                  // Icon badge
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: color.withOpacity(0.2),
                        width: 1.0,
                      ),
                    ),
                    child: Icon(
                      icon,
                      color: color,
                      size: 26,
                    ),
                  ),
                  const SizedBox(width: 16),

                  // Detail text
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            letterSpacing: 0.2,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          subtitle,
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.white.withOpacity(0.5),
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Chevron indicator
                  Icon(
                    Icons.chevron_right_rounded,
                    color: Colors.white.withOpacity(0.25),
                    size: 24,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
