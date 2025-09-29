// lib/presentation/widgets/home/appointment_card.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class AppointmentCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final DateTime date;
  final TimeOfDay? time;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;
  final String? location;
  final bool isUpcoming;

  const AppointmentCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.date,
    this.time,
    required this.icon,
    required this.color,
    this.onTap,
    this.location,
    this.isUpcoming = true,
  });

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final isToday = date.day == now.day && 
                   date.month == now.month && 
                   date.year == now.year;
    final isPast = date.isBefore(now) && !isToday;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: isToday 
              ? Border.all(color: color, width: 2)
              : null,
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              spreadRadius: 1,
              blurRadius: 3,
            ),
          ],
        ),
        child: Row(
          children: [
            // Left indicator bar
            Container(
              width: 4,
              height: 50,
              decoration: BoxDecoration(
                color: isPast ? Colors.grey : color,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 16),
            
            // Icon
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: (isPast ? Colors.grey : color).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                icon,
                color: isPast ? Colors.grey : color,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            
            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: isPast ? Colors.grey : Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 14,
                      color: isPast ? Colors.grey : Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(
                        Icons.calendar_today,
                        size: 14,
                        color: isPast ? Colors.grey : Colors.grey.shade500,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _formatDate(),
                        style: TextStyle(
                          fontSize: 12,
                          color: isPast ? Colors.grey : Colors.grey.shade500,
                          fontWeight: isToday ? FontWeight.w600 : null,
                        ),
                      ),
                      if (time != null) ...[
                        const SizedBox(width: 12),
                        Icon(
                          Icons.access_time,
                          size: 14,
                          color: isPast ? Colors.grey : Colors.grey.shade500,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          time!.format(context),
                          style: TextStyle(
                            fontSize: 12,
                            color: isPast ? Colors.grey : Colors.grey.shade500,
                            fontWeight: isToday ? FontWeight.w600 : null,
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (location != null) ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.location_on,
                          size: 14,
                          color: isPast ? Colors.grey : Colors.grey.shade500,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            location!,
                            style: TextStyle(
                              fontSize: 12,
                              color: isPast ? Colors.grey : Colors.grey.shade500,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            
            // Status indicator
            if (isToday)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Today',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              )
            else if (isPast)
              Icon(
                Icons.check_circle,
                color: Colors.grey,
                size: 20,
              )
            else
              Icon(
                Icons.arrow_forward_ios,
                color: Colors.grey.shade400,
                size: 16,
              ),
          ],
        ),
      ),
    );
  }

  String _formatDate() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));
    final appointmentDate = DateTime(date.year, date.month, date.day);

    if (appointmentDate == today) {
      return 'Today';
    } else if (appointmentDate == tomorrow) {
      return 'Tomorrow';
    } else if (appointmentDate.year == now.year) {
      return DateFormat('MMM dd').format(date);
    } else {
      return DateFormat('MMM dd, yyyy').format(date);
    }
  }
}

// List of appointments
class AppointmentsList extends StatelessWidget {
  final List<AppointmentCard> appointments;
  final String emptyMessage;
  final IconData emptyIcon;

  const AppointmentsList({
    super.key,
    required this.appointments,
    this.emptyMessage = 'No appointments scheduled',
    this.emptyIcon = Icons.calendar_today,
  });

  @override
  Widget build(BuildContext context) {
    if (appointments.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              emptyIcon,
              size: 60,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 16),
            Text(
              emptyMessage,
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: appointments.length,
      itemBuilder: (context, index) => appointments[index],
    );
  }
}