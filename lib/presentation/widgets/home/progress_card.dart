// lib/presentation/widgets/home/progress_card.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ProgressCard extends StatelessWidget {
  final String title;
  final String primaryValue;
  final String primaryLabel;
  final String? secondaryValue;
  final String? secondaryLabel;
  final String? bottomText;
  final Color color;
  final double? progress; // For progress bar (0.0 to 1.0)
  final Widget? customContent;

  const ProgressCard({
    super.key,
    required this.title,
    required this.primaryValue,
    required this.primaryLabel,
    this.secondaryValue,
    this.secondaryLabel,
    this.bottomText,
    required this.color,
    this.progress,
    this.customContent,
  });

  // Factory for pregnancy progress
  factory ProgressCard.pregnancy({
    required int currentWeek,
    required Color color,
    DateTime? dueDate,
  }) {
    return ProgressCard(
      title: 'Pregnancy Progress',
      primaryValue: 'Week $currentWeek',
      primaryLabel: 'of 40 weeks',
      secondaryValue: '${((currentWeek / 40) * 100).toInt()}%',
      secondaryLabel: 'Complete',
      bottomText: dueDate != null 
          ? 'Due Date: ${DateFormat('MMM dd, yyyy').format(dueDate)}' 
          : null,
      color: color,
      progress: currentWeek / 40,
    );
  }

  // Factory for baby growth
  factory ProgressCard.babyGrowth({
    required int days,
    required Color color,
    DateTime? babyDob,
  }) {
    String stage;
    if (days <= 7) {
      stage = 'Newborn';
    } else if (days <= 30) stage = 'Infant';
    else if (days <= 90) stage = 'Young Baby';
    else if (days <= 180) stage = 'Growing';
    else stage = 'Active Baby';

    return ProgressCard(
      title: 'Baby\'s Growth',
      primaryValue: '$days days',
      primaryLabel: '${(days / 7).floor()} weeks old',
      secondaryValue: stage,
      secondaryLabel: 'Stage',
      bottomText: babyDob != null 
          ? 'Born: ${DateFormat('MMM dd, yyyy').format(babyDob)}' 
          : null,
      color: color,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color.shade400, color.shade600],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          
          // Main content
          if (customContent != null)
            customContent!
          else
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Primary value
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      primaryValue,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      primaryLabel,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
                
                // Secondary value
                if (secondaryValue != null && secondaryLabel != null)
                  Column(
                    children: [
                      Text(
                        secondaryValue!,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        secondaryLabel!,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          
          // Progress bar
          if (progress != null) ...[
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: progress,
                backgroundColor: Colors.white.withOpacity(0.3),
                valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                minHeight: 8,
              ),
            ),
          ],
          
          // Bottom text
          if (bottomText != null) ...[
            const SizedBox(height: 16),
            Text(
              bottomText!,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// Simpler info card without gradient
class InfoCard extends StatelessWidget {
  final String title;
  final String content;
  final IconData? icon;
  final Color? iconColor;
  final Widget? trailing;

  const InfoCard({
    super.key,
    required this.title,
    required this.content,
    this.icon,
    this.iconColor,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 2,
            blurRadius: 5,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (icon != null) ...[
                Icon(icon, color: iconColor ?? Colors.grey.shade600),
                const SizedBox(width: 8),
              ],
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: iconColor ?? Theme.of(context).primaryColor,
                  ),
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
          const SizedBox(height: 12),
          Text(
            content,
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey.shade700,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}