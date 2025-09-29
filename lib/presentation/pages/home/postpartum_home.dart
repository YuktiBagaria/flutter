// lib/presentation/pages/home/postpartum_home.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/home/progress_card.dart';
import '../../widgets/home/quick_action_card.dart';
import '../../widgets/common/custom_button.dart';
import 'package:intl/intl.dart';

class PostpartumHome extends StatelessWidget {
  const PostpartumHome({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.pink.shade50,
      body: SafeArea(
        child: Consumer<AuthProvider>(
          builder: (context, authProvider, _) {
            final user = authProvider.userModel!;
            final babyAge = user.babyAgeInDays ?? 0;
            
            return SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Welcome back, ${user.name.split(' ').first}! 💕',
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.pink,
                            ),
                          ),
                          Text(
                            'Day $babyAge with your little one',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(50),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withOpacity(0.2),
                              spreadRadius: 2,
                              blurRadius: 5,
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.child_care,
                          color: Colors.pink,
                          size: 30,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  
                  // Baby Age Card - Using ProgressCard widget
                  ProgressCard.babyGrowth(
                    days: babyAge,
                    color: Colors.pink,
                    babyDob: user.babyDob,
                  ),
                  const SizedBox(height: 24),
                  
                  // Quick Actions Grid - Using QuickActionCard widgets
                  const Text(
                    'Quick Actions',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.pink,
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  QuickActionGrid(
                    cards: [
                      QuickActionCard(
                        icon: Icons.restaurant,
                        title: 'Feeding',
                        subtitle: 'Log feeding session',
                        color: Colors.blue,
                        onTap: () {
                          Navigator.pushNamed(context, '/trackers', arguments: 'feeding');
                        },
                      ),
                      QuickActionCard(
                        icon: Icons.bedtime,
                        title: 'Sleep',
                        subtitle: 'Track sleep patterns',
                        color: Colors.indigo,
                        onTap: () {
                          Navigator.pushNamed(context, '/trackers', arguments: 'sleep');
                        },
                      ),
                      QuickActionCard(
                        icon: Icons.vaccines,
                        title: 'Vaccines',
                        subtitle: 'Check schedule',
                        color: Colors.green,
                        onTap: () {
                          Navigator.pushNamed(context, '/calendar');
                        },
                      ),
                      QuickActionCard(
                        icon: Icons.stars,
                        title: 'Milestones',
                        subtitle: 'Record achievements',
                        color: Colors.orange,
                        onTap: () {
                          Navigator.pushNamed(context, '/trackers', arguments: 'milestone');
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  
                  // Recent Activity Card - Using InfoCard widget
                  InfoCard(
                    title: 'Recent Activity',
                    content: _getRecentActivitySummary(),
                    icon: Icons.history,
                    iconColor: Colors.grey.shade600,
                    trailing: CustomButton.text(
                      text: 'View All',
                      onPressed: () {
                        Navigator.pushNamed(context, '/trackers');
                      },
                      color: Colors.pink,
                      size: ButtonSize.small,
                    ),
                  ),
                  const SizedBox(height: 24),
                  
                  // Daily Care Tips
                  InfoCard(
                    title: 'Daily Care Tips',
                    content: _getDailyCaretip(babyAge),
                    icon: Icons.lightbulb,
                    iconColor: Colors.pink.shade300,
                  ),
                  const SizedBox(height: 24),
                  
                  // Action Buttons
                  Row(
                    children: [
                      Expanded(
                        child: CustomButton.outline(
                          text: 'All Trackers',
                          onPressed: () {
                            Navigator.pushNamed(context, '/trackers');
                          },
                          icon: Icons.timeline,
                          color: Colors.pink,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: CustomButton.primary(
                          text: 'Ask AI',
                          onPressed: () {
                            Navigator.pushNamed(context, '/ai-chat');
                          },
                          icon: Icons.chat,
                          color: Colors.pink,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  String _getRecentActivitySummary() {
    // In a real app, this would fetch actual data
    return 'No recent feeding or sleep entries recorded today. Start tracking your baby\'s activities to see helpful summaries and patterns here.';
  }

  String _getDailyCareip(int babyAge) {
    final tips = [
      'Newborns sleep 14-17 hours per day. Don\'t worry if feeding and sleeping seems constant!',
      'Tummy time is important for development. Start with 3-5 minutes several times a day.',
      'Watch for wet and dirty diapers as signs your baby is getting enough nutrition.',
      'Skin-to-skin contact helps with bonding and regulating baby\'s temperature.',
      'Trust your instincts. You know your baby better than anyone else.',
      'It\'s normal for babies to cluster feed, especially in the evenings.',
      'Keep tracking feeding and sleep patterns to identify your baby\'s natural rhythm.',
      'Remember to take care of yourself too. Rest when the baby rests.',
      'Baby\'s sleep patterns will start to consolidate around 3-4 months.',
      'Every baby develops at their own pace. Don\'t compare to others.',
    ];
    
    return tips[(babyAge ~/ 7) % tips.length]; // Weekly rotation based on baby's age
  }
}