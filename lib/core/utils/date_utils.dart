// lib/core/utils/date_utils.dart
import 'package:intl/intl.dart';

class AppDateUtils {
  // Date Formats
  static final DateFormat standardDateFormat = DateFormat('MMM dd, yyyy');
  static final DateFormat shortDateFormat = DateFormat('MM/dd/yyyy');
  static final DateFormat longDateFormat = DateFormat('MMMM dd, yyyy');
  static final DateFormat timeFormat = DateFormat('hh:mm a');
  static final DateFormat dateTimeFormat = DateFormat('MMM dd, yyyy hh:mm a');
  static final DateFormat dayMonthFormat = DateFormat('dd MMM');
  static final DateFormat monthYearFormat = DateFormat('MMMM yyyy');

  // Format Date
  static String formatDate(DateTime date, {String? format}) {
    if (format != null) {
      return DateFormat(format).format(date);
    }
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

  // Parse Date String
  static DateTime? parseDate(String dateString, {String? format}) {
    try {
      if (format != null) {
        return DateFormat(format).parse(dateString);
      }
      return DateFormat('yyyy-MM-dd').parse(dateString);
    } catch (e) {
      return null;
    }
  }

  // Calculate Age in Different Units
  static Map<String, int> calculateDetailedAge(DateTime dob) {
    final now = DateTime.now();
    final difference = now.difference(dob);
    
    final years = (difference.inDays / 365).floor();
    final months = ((difference.inDays % 365) / 30).floor();
    final days = (difference.inDays % 365) % 30;
    
    return {
      'years': years,
      'months': months,
      'days': days,
      'totalDays': difference.inDays,
      'totalWeeks': (difference.inDays / 7).floor(),
      'totalMonths': (difference.inDays / 30).floor(),
    };
  }

  // Get Age in Human Readable Format
  static String getAgeString(DateTime dob) {
    final age = calculateDetailedAge(dob);
    
    if (age['totalDays']! < 7) {
      return '${age['totalDays']} ${age['totalDays'] == 1 ? 'day' : 'days'} old';
    } else if (age['totalDays']! < 30) {
      return '${age['totalWeeks']} ${age['totalWeeks'] == 1 ? 'week' : 'weeks'} old';
    } else if (age['totalMonths']! < 12) {
      return '${age['totalMonths']} ${age['totalMonths'] == 1 ? 'month' : 'months'} old';
    } else if (age['months']! == 0) {
      return '${age['years']} ${age['years'] == 1 ? 'year' : 'years'} old';
    } else {
      return '${age['years']} ${age['years'] == 1 ? 'year' : 'years'}, ${age['months']} ${age['months'] == 1 ? 'month' : 'months'} old';
    }
  }

  // Calculate Vaccine Schedule based on Baby DOB and Country
  static List<VaccineSchedule> calculateVaccineSchedule(
    DateTime babyDOB,
    String country,
  ) {
    // India vaccine schedule
    if (country == 'India') {
      return [
        VaccineSchedule(
          name: 'BCG + OPV 0 + Hepatitis B 1',
          dueDate: babyDOB,
          ageDescription: 'At birth',
        ),
        VaccineSchedule(
          name: 'OPV 1 + Pentavalent 1 + Rotavirus 1 + PCV 1',
          dueDate: babyDOB.add(const Duration(days: 42)), // 6 weeks
          ageDescription: '6 weeks',
        ),
        VaccineSchedule(
          name: 'OPV 2 + Pentavalent 2 + Rotavirus 2 + PCV 2',
          dueDate: babyDOB.add(const Duration(days: 70)), // 10 weeks
          ageDescription: '10 weeks',
        ),
        VaccineSchedule(
          name: 'OPV 3 + Pentavalent 3 + Rotavirus 3 + PCV 3 + IPV',
          dueDate: babyDOB.add(const Duration(days: 98)), // 14 weeks
          ageDescription: '14 weeks',
        ),
        VaccineSchedule(
          name: 'Measles-Rubella 1 + Vitamin A (1st dose)',
          dueDate: babyDOB.add(const Duration(days: 270)), // 9 months
          ageDescription: '9 months',
        ),
        VaccineSchedule(
          name: 'DPT Booster 1 + OPV Booster + Measles-Rubella 2 + Vitamin A (2nd dose)',
          dueDate: babyDOB.add(const Duration(days: 456)), // 16 months
          ageDescription: '16-18 months',
        ),
      ];
    }
    
    // US vaccine schedule (CDC)
    if (country == 'United States') {
      return [
        VaccineSchedule(
          name: 'Hepatitis B',
          dueDate: babyDOB,
          ageDescription: 'At birth',
        ),
        VaccineSchedule(
          name: 'DTaP + Hib + IPV + PCV13 + RV',
          dueDate: babyDOB.add(const Duration(days: 60)), // 2 months
          ageDescription: '2 months',
        ),
        VaccineSchedule(
          name: 'DTaP + Hib + IPV + PCV13 + RV',
          dueDate: babyDOB.add(const Duration(days: 120)), // 4 months
          ageDescription: '4 months',
        ),
        VaccineSchedule(
          name: 'DTaP + Hib + PCV13 + RV + IPV',
          dueDate: babyDOB.add(const Duration(days: 180)), // 6 months
          ageDescription: '6 months',
        ),
        VaccineSchedule(
          name: 'MMR + Varicella + Hepatitis A',
          dueDate: babyDOB.add(const Duration(days: 365)), // 12 months
          ageDescription: '12 months',
        ),
        VaccineSchedule(
          name: 'DTaP + Hib + PCV13',
          dueDate: babyDOB.add(const Duration(days: 456)), // 15-18 months
          ageDescription: '15-18 months',
        ),
      ];
    }
    
    // Default/Generic schedule
    return [
      VaccineSchedule(
        name: 'Birth Vaccines',
        dueDate: babyDOB,
        ageDescription: 'At birth',
      ),
      VaccineSchedule(
        name: '2 Month Vaccines',
        dueDate: babyDOB.add(const Duration(days: 60)),
        ageDescription: '2 months',
      ),
      VaccineSchedule(
        name: '4 Month Vaccines',
        dueDate: babyDOB.add(const Duration(days: 120)),
        ageDescription: '4 months',
      ),
      VaccineSchedule(
        name: '6 Month Vaccines',
        dueDate: babyDOB.add(const Duration(days: 180)),
        ageDescription: '6 months',
      ),
      VaccineSchedule(
        name: '12 Month Vaccines',
        dueDate: babyDOB.add(const Duration(days: 365)),
        ageDescription: '12 months',
      ),
    ];
  }

  // Check if Vaccine is Overdue
  static bool isVaccineOverdue(DateTime dueDate) {
    return DateTime.now().isAfter(dueDate.add(const Duration(days: 7)));
  }

  // Check if Vaccine is Due Soon (within 7 days)
  static bool isVaccineDueSoon(DateTime dueDate) {
    final now = DateTime.now();
    final difference = dueDate.difference(now).inDays;
    return difference >= 0 && difference <= 7;
  }

  // Get Days Until Date
  static int getDaysUntil(DateTime futureDate) {
    final now = DateTime.now();
    return futureDate.difference(now).inDays;
  }

  // Get Days Since Date
  static int getDaysSince(DateTime pastDate) {
    final now = DateTime.now();
    return now.difference(pastDate).inDays;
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

  // Check if Yesterday
  static bool isYesterday(DateTime date) {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return isSameDay(date, yesterday);
  }

  // Check if Tomorrow
  static bool isTomorrow(DateTime date) {
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    return isSameDay(date, tomorrow);
  }

  // Get Start of Day
  static DateTime startOfDay(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  // Get End of Day
  static DateTime endOfDay(DateTime date) {
    return DateTime(date.year, date.month, date.day, 23, 59, 59);
  }

  // Get Start of Week
  static DateTime startOfWeek(DateTime date) {
    final daysToSubtract = date.weekday - 1;
    return startOfDay(date.subtract(Duration(days: daysToSubtract)));
  }

  // Get End of Week
  static DateTime endOfWeek(DateTime date) {
    final daysToAdd = 7 - date.weekday;
    return endOfDay(date.add(Duration(days: daysToAdd)));
  }

  // Get Relative Date String
  static String getRelativeDateString(DateTime date) {
    if (isToday(date)) {
      return 'Today';
    } else if (isYesterday(date)) {
      return 'Yesterday';
    } else if (isTomorrow(date)) {
      return 'Tomorrow';
    } else if (getDaysSince(date) < 7 && getDaysSince(date) > 0) {
      return '${getDaysSince(date)} days ago';
    } else if (getDaysUntil(date) < 7 && getDaysUntil(date) > 0) {
      return 'In ${getDaysUntil(date)} days';
    } else {
      return formatDate(date);
    }
  }

  // Calculate Next Feeding Time (example: every 3 hours)
  static DateTime calculateNextFeedingTime(DateTime lastFeedingTime, int intervalHours) {
    return lastFeedingTime.add(Duration(hours: intervalHours));
  }

  // Calculate Recommended Pediatric Visit Dates
  static List<PediatricVisit> calculatePediatricVisits(DateTime babyDOB) {
    return [
      PediatricVisit(
        visitName: 'First Visit',
        dueDate: babyDOB.add(const Duration(days: 3)),
        ageDescription: '3-5 days',
      ),
      PediatricVisit(
        visitName: 'One Month Checkup',
        dueDate: babyDOB.add(const Duration(days: 30)),
        ageDescription: '1 month',
      ),
      PediatricVisit(
        visitName: 'Two Month Checkup',
        dueDate: babyDOB.add(const Duration(days: 60)),
        ageDescription: '2 months',
      ),
      PediatricVisit(
        visitName: 'Four Month Checkup',
        dueDate: babyDOB.add(const Duration(days: 120)),
        ageDescription: '4 months',
      ),
      PediatricVisit(
        visitName: 'Six Month Checkup',
        dueDate: babyDOB.add(const Duration(days: 180)),
        ageDescription: '6 months',
      ),
      PediatricVisit(
        visitName: 'Nine Month Checkup',
        dueDate: babyDOB.add(const Duration(days: 270)),
        ageDescription: '9 months',
      ),
      PediatricVisit(
        visitName: 'One Year Checkup',
        dueDate: babyDOB.add(const Duration(days: 365)),
        ageDescription: '12 months',
      ),
      PediatricVisit(
        visitName: '15 Month Checkup',
        dueDate: babyDOB.add(const Duration(days: 456)),
        ageDescription: '15 months',
      ),
      PediatricVisit(
        visitName: '18 Month Checkup',
        dueDate: babyDOB.add(const Duration(days: 547)),
        ageDescription: '18 months',
      ),
      PediatricVisit(
        visitName: 'Two Year Checkup',
        dueDate: babyDOB.add(const Duration(days: 730)),
        ageDescription: '24 months',
      ),
    ];
  }

  // Get Week Number of Pregnancy (not used in postpartum but keeping for reference)
  static int getWeekNumber(DateTime startDate, DateTime currentDate) {
    final difference = currentDate.difference(startDate).inDays;
    return (difference / 7).floor();
  }

  // Time Difference in Human Readable Format
  static String getTimeDifferenceString(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inSeconds < 60) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      return formatDate(dateTime);
    }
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

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'dueDate': dueDate.toIso8601String(),
      'ageDescription': ageDescription,
      'isCompleted': isCompleted,
    };
  }

  factory VaccineSchedule.fromJson(Map<String, dynamic> json) {
    return VaccineSchedule(
      name: json['name'],
      dueDate: DateTime.parse(json['dueDate']),
      ageDescription: json['ageDescription'],
      isCompleted: json['isCompleted'] ?? false,
    );
  }
}

// Pediatric Visit Model
class PediatricVisit {
  final String visitName;
  final DateTime dueDate;
  final String ageDescription;
  bool isCompleted;
  String? notes;

  PediatricVisit({
    required this.visitName,
    required this.dueDate,
    required this.ageDescription,
    this.isCompleted = false,
    this.notes,
  });

  Map<String, dynamic> toJson() {
    return {
      'visitName': visitName,
      'dueDate': dueDate.toIso8601String(),
      'ageDescription': ageDescription,
      'isCompleted': isCompleted,
      'notes': notes,
    };
  }

  factory PediatricVisit.fromJson(Map<String, dynamic> json) {
    return PediatricVisit(
      visitName: json['visitName'],
      dueDate: DateTime.parse(json['dueDate']),
      ageDescription: json['ageDescription'],
      isCompleted: json['isCompleted'] ?? false,
      notes: json['notes'],
    );
  }
}