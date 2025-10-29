// lib/core/utils/date_utils.dart
import 'package:intl/intl.dart';

class AppDateUtils {
  // Date Formats
  static final DateFormat standardDateFormat = DateFormat('MMM dd, yyyy');
  static final DateFormat timeFormat = DateFormat('hh:mm a');
  static final DateFormat dateTimeFormat = DateFormat('MMM dd, yyyy hh:mm a');

  // Format Date
  static String formatDate(DateTime date) {
    return standardDateFormat.format(date);
  }

  // Format Time
  static String formatTime(DateTime dateTime) {
    return timeFormat.format(dateTime);
  }

  // Format Date and Time
  static String formatDateTime(DateTime dateTime) {
    return dateTimeFormat.format(dateTime);
  }

  // Get Age String
  static String getAgeString(DateTime dob) {
    final now = DateTime.now();
    final difference = now.difference(dob).inDays;
    
    if (difference < 7) {
      return '$difference ${difference == 1 ? 'day' : 'days'} old';
    } else if (difference < 30) {
      final weeks = (difference / 7).floor();
      return '$weeks ${weeks == 1 ? 'week' : 'weeks'} old';
    } else {
      final months = (difference / 30).floor();
      return '$months ${months == 1 ? 'month' : 'months'} old';
    }
  }

  // Calculate Next 2 Vaccines ONLY
  static List<VaccineSchedule> getNextTwoVaccines(
    DateTime babyDOB,
    String country,
  ) {
    final allVaccines = _getVaccineSchedule(babyDOB, country);
    final now = DateTime.now();
    
    // Filter upcoming vaccines
    final upcoming = allVaccines
        .where((v) => v.dueDate.isAfter(now) && !v.isCompleted)
        .toList();
    
    // Sort by date and return first 2
    upcoming.sort((a, b) => a.dueDate.compareTo(b.dueDate));
    return upcoming.take(2).toList();
  }

  // Get Vaccine Schedule (India only for now - add more countries as needed)
  static List<VaccineSchedule> _getVaccineSchedule(
    DateTime babyDOB,
    String country,
  ) {
    if (country == 'India') {
      return [
        VaccineSchedule(
          name: 'BCG + Hepatitis B',
          dueDate: babyDOB,
          ageDescription: 'At birth',
        ),
        VaccineSchedule(
          name: 'Pentavalent 1 + PCV 1',
          dueDate: babyDOB.add(const Duration(days: 42)), // 6 weeks
          ageDescription: '6 weeks',
        ),
        VaccineSchedule(
          name: 'Pentavalent 2 + PCV 2',
          dueDate: babyDOB.add(const Duration(days: 70)), // 10 weeks
          ageDescription: '10 weeks',
        ),
        VaccineSchedule(
          name: 'Pentavalent 3 + PCV 3',
          dueDate: babyDOB.add(const Duration(days: 98)), // 14 weeks
          ageDescription: '14 weeks',
        ),
      ];
    }
    
    // Default/US schedule
    return [
      VaccineSchedule(
        name: 'Hepatitis B',
        dueDate: babyDOB,
        ageDescription: 'At birth',
      ),
      VaccineSchedule(
        name: 'DTaP + Hib + IPV + PCV13',
        dueDate: babyDOB.add(const Duration(days: 60)), // 2 months
        ageDescription: '2 months',
      ),
      VaccineSchedule(
        name: 'DTaP + Hib + IPV + PCV13',
        dueDate: babyDOB.add(const Duration(days: 120)), // 4 months
        ageDescription: '4 months',
      ),
    ];
  }

  // Get Days Until
  static int getDaysUntil(DateTime futureDate) {
    return futureDate.difference(DateTime.now()).inDays;
  }

  // Check if Same Day
  static bool isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }

  // Check if Today
  static bool isToday(DateTime date) {
    return isSameDay(date, DateTime.now());
  }
}

// Vaccine Schedule Model
class VaccineSchedule {
  final String name;
  final DateTime dueDate;
  final String ageDescription;
  bool isCompleted;

  VaccineSchedule({
    required this.name,
    required this.dueDate,
    required this.ageDescription,
    this.isCompleted = false,
  });
}