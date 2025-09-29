// lib/presentation/widgets/trackers/tracker_entry_card.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class TrackerEntryCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final DateTime startTime;
  final DateTime? endTime;
  final Duration? duration;
  final IconData icon;
  final Color iconColor;
  final String? notes;
  final Map<String, String>? additionalInfo;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final List<Widget>? customActions;
  final Widget? trailing;

  const TrackerEntryCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.startTime,
    this.endTime,
    this.duration,
    required this.icon,
    required this.iconColor,
    this.notes,
    this.additionalInfo,
    this.onEdit,
    this.onDelete,
    this.customActions,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 3,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    icon,
                    color: iconColor,
                    size: 24,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              if (trailing != null)
                trailing!
              else if (onEdit != null || onDelete != null || customActions != null)
                PopupMenuButton(
                  itemBuilder: (context) => [
                    if (customActions != null)
                      ...customActions!.map((action) => PopupMenuItem(
                        child: action,
                      )),
                    if (onEdit != null)
                      const PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(Icons.edit, size: 18),
                            SizedBox(width: 8),
                            Text('Edit'),
                          ],
                        ),
                      ),
                    if (onDelete != null)
                      const PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete, size: 18, color: Colors.red),
                            SizedBox(width: 8),
                            Text('Delete', style: TextStyle(color: Colors.red)),
                          ],
                        ),
                      ),
                  ],
                  onSelected: (value) {
                    if (value == 'edit' && onEdit != null) {
                      onEdit!();
                    } else if (value == 'delete' && onDelete != null) {
                      onDelete!();
                    }
                  },
                ),
            ],
          ),
          
          // Subtitle
          if (subtitle.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade600,
              ),
            ),
          ],
          
          const SizedBox(height: 8),
          
          // Time information
          _buildTimeInfo(),
          
          // Additional information
          if (additionalInfo != null && additionalInfo!.isNotEmpty) ...[
            const SizedBox(height: 8),
            ...additionalInfo!.entries.map((entry) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                '${entry.key}: ${entry.value}',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade600,
                ),
              ),
            )),
          ],
          
          // Notes
          if (notes != null && notes!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.note, size: 16, color: Colors.grey.shade600),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      notes!,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade700,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTimeInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Started: ${DateFormat('MMM dd, HH:mm').format(startTime)}',
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey.shade600,
          ),
        ),
        if (endTime != null) ...[
          Text(
            'Ended: ${DateFormat('HH:mm').format(endTime!)}',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade600,
            ),
          ),
          if (duration != null)
            Text(
              'Duration: ${_formatDuration(duration!)}',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: iconColor,
              ),
            ),
        ] else if (duration != null)
          Text(
            'Duration: ${_formatDuration(duration!)}',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: iconColor,
            ),
          )
        else
          Text(
            'Currently active...',
            style: TextStyle(
              fontSize: 14,
              color: iconColor,
              fontStyle: FontStyle.italic,
            ),
          ),
      ],
    );
  }

  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes % 60;
    
    if (hours > 0) {
      return '${hours}h ${minutes}m';
    } else {
      return '${minutes}m';
    }
  }
}

// Active session card for ongoing activities
class ActiveSessionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final DateTime startTime;
  final IconData icon;
  final Color color;
  final VoidCallback onStop;
  final String stopButtonText;

  const ActiveSessionCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.startTime,
    required this.icon,
    required this.color,
    required this.onStop,
    this.stopButtonText = 'Stop',
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(icon, color: color),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Started: ${DateFormat('HH:mm').format(startTime)}',
            style: TextStyle(
              fontSize: 16,
              color: color,
            ),
          ),
          if (subtitle.isNotEmpty)
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 16,
                color: color,
              ),
            ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: onStop,
            style: ElevatedButton.styleFrom(
              backgroundColor: color,
              foregroundColor: Colors.white,
            ),
            child: Text(stopButtonText),
          ),
        ],
      ),
    );
  }
}

// Summary card for daily/weekly stats
class SummaryCard extends StatelessWidget {
  final String title;
  final IconData? titleIcon;
  final Color? titleColor;
  final List<SummaryItem> items;

  const SummaryCard({
    super.key,
    required this.title,
    this.titleIcon,
    this.titleColor,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    final color = titleColor ?? Theme.of(context).primaryColor;
    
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
              if (titleIcon != null) ...[
                Icon(titleIcon, color: color),
                const SizedBox(width: 8),
              ],
              Text(
                title,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (items.length <= 3)
            Row(
              children: items.map((item) => Expanded(child: item)).toList(),
            )
          else
            Wrap(
              children: items,
            ),
        ],
      ),
    );
  }
}

class SummaryItem extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color? color;

  const SummaryItem({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final itemColor = color ?? Theme.of(context).primaryColor.withOpacity(0.7);
    
    return Column(
      children: [
        Icon(icon, color: itemColor, size: 30),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey.shade600,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}