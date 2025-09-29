// lib/presentation/pages/home/pregnancy_home.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/home/progress_card.dart';
import '../../widgets/home/quick_action_card.dart';
import '../../widgets/common/custom_button.dart';
import 'package:intl/intl.dart';

class PregnancyHome extends StatelessWidget {
  const PregnancyHome({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.purple.shade50,
      body: SafeArea(
        child: Consumer<AuthProvider>(
          builder: (context, authProvider, _) {
            final user = authProvider.userModel!;
            final currentWeek = user.currentWeek ?? 1;
            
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
                            'Hello ${user.name.split(' ').first}! 👋',
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.purple,
                            ),
                          ),
                          Text(
                            'Week $currentWeek of your pregnancy',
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
                          Icons.pregnant_woman,
                          color: Colors.purple,
                          size: 30,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  
                  // Pregnancy Progress Card - Using ProgressCard widget
                  ProgressCard.pregnancy(
                    currentWeek: currentWeek,
                    color: Colors.purple,
                    dueDate: user.dueDate,
                  ),
                  const SizedBox(height: 24),
                  
                  // Quick Actions Grid - Using QuickActionCard widgets
                  const Text(
                    'Quick Actions',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.purple,
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  QuickActionGrid(
                    cards: [
                      QuickActionCard(
                        icon: Icons.medical_services,
                        title: 'Doctor Visit',
                        subtitle: 'Schedule appointment',
                        color: Colors.blue,
                        onTap: () {
                          // Navigate to appointment booking
                          Navigator.pushNamed(context, '/appointments');
                        },
                      ),
                      QuickActionCard(
                        icon: Icons.restaurant,
                        title: 'Diet Plan',
                        subtitle: 'View meal suggestions',
                        color: Colors.green,
                        onTap: () {
                          // Navigate to diet planner
                          Navigator.pushNamed(context, '/diet-plan');
                        },
                      ),
                      QuickActionCard(
                        icon: Icons.medication,
                        title: 'Medicines',
                        subtitle: 'Track supplements',
                        color: Colors.orange,
                        onTap: () {
                          // Navigate to medicine tracker
                          Navigator.pushNamed(context, '/trackers', arguments: 'medicine');
                        },
                      ),
                      QuickActionCard(
                        icon: Icons.camera_alt,
                        title: 'Bump Photo',
                        subtitle: 'Capture moment',
                        color: Colors.pink,
                        onTap: () {
                          // Navigate to bump photo diary
                          Navigator.pushNamed(context, '/bump-photos');
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  
                  // Today's Tips Card - Using InfoCard widget
                  InfoCard(
                    title: 'Tip of the Day',
                    content: _getTipForWeek(currentWeek),
                    icon: Icons.lightbulb,
                    iconColor: Colors.yellow.shade700,
                  ),
                  const SizedBox(height: 24),
                  
                  // Baby Development Card - Using InfoCard widget
                  InfoCard(
                    title: 'Baby Development',
                    content: _getDevelopmentForWeek(currentWeek),
                    icon: Icons.child_care,
                    iconColor: Colors.purple.shade300,
                  ),
                  const SizedBox(height: 24),
                  
                  // Quick Access to Trackers
                  Row(
                    children: [
                      Expanded(
                        child: CustomButton.outline(
                          text: 'View All Trackers',
                          onPressed: () {
                            Navigator.pushNamed(context, '/trackers');
                          },
                          icon: Icons.timeline,
                          color: Colors.purple,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: CustomButton.primary(
                          text: 'Chat with AI',
                          onPressed: () {
                            Navigator.pushNamed(context, '/ai-chat');
                          },
                          icon: Icons.chat,
                          color: Colors.purple,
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

  String _getTipForWeek(int week) {
    final tips = [
      'Start taking prenatal vitamins with folic acid to support your baby\'s neural development.',
      'Stay hydrated and eat small, frequent meals to help manage morning sickness.',
      'Begin gentle exercise like walking or swimming to maintain fitness during pregnancy.',
      'Schedule your first prenatal appointment to establish proper care.',
      'Avoid alcohol, smoking, and high-mercury fish to protect your baby\'s development.',
      'Get plenty of rest and listen to your body as it changes.',
      'Consider joining a prenatal class to prepare for childbirth.',
      'Start thinking about your birth plan and discuss options with your healthcare provider.',
      'Begin preparing the nursery and baby essentials.',
      'Practice relaxation techniques and prenatal yoga.',
    ];
    return tips[(week - 1) % tips.length];
  }

  String _getDevelopmentForWeek(int week) {
    if (week <= 4) {
      return 'Your baby is just beginning to develop. The neural tube is forming, which will become the brain and spinal cord.';
    } else if (week <= 8) {
      return 'Major organs are developing rapidly. Your baby is about the size of a raspberry and has a beating heart.';
    } else if (week <= 12) {
      return 'Your baby\'s fingers and toes are forming. They\'re about the size of a lime and can make tiny movements.';
    } else if (week <= 16) {
      return 'Your baby can now hear your voice and is about the size of an avocado. Facial features are becoming more defined.';
    } else if (week <= 20) {
      return 'You might feel the first movements! Your baby is about the size of a banana and is developing their sense of hearing.';
    } else if (week <= 24) {
      return 'Your baby\'s senses are developing rapidly. They\'re about the size of a corn cob and their brain is growing quickly.';
    } else if (week <= 28) {
      return 'Your baby\'s brain is developing quickly. They\'re about the size of an eggplant and their eyes can open and close.';
    } else if (week <= 32) {
      return 'Your baby is gaining weight rapidly and their bones are hardening. They\'re practicing breathing movements.';
    } else if (week <= 36) {
      return 'Your baby is considered full-term soon. They\'re practicing breathing and their organs are nearly fully developed.';
    } else {
      return 'Your baby is ready for birth! They\'re about the size of a watermelon and fully developed.';
    }
  }
}