// lib/presentation/pages/calendar/calendar_page.dart
import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/auth_provider.dart';
import '../../../data/models/user_model.dart';

class CalendarEvent {
  final String id;
  final String title;
  final String description;
  final DateTime date;
  final CalendarEventType type;
  final String? notes;

  CalendarEvent({
    required this.id,
    required this.title,
    required this.description,
    required this.date,
    required this.type,
    this.notes,
  });
}

enum CalendarEventType {
  appointment,
  vaccination,
  milestone,
  medicine,
  other
}

class CalendarPage extends StatefulWidget {
  const CalendarPage({super.key});

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  
  final Map<DateTime, List<CalendarEvent>> _events = {};

  @override
  void initState() {
    super.initState();
    _selectedDay = DateTime.now();
    _loadSampleEvents();
  }

  void _loadSampleEvents() {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final user = authProvider.userModel;
    
    if (user?.mode == UserMode.pregnancy) {
      _loadPregnancyEvents();
    } else {
      _loadPostpartumEvents();
    }
  }

  void _loadPregnancyEvents() {
    final today = DateTime.now();
    final events = [
      CalendarEvent(
        id: '1',
        title: 'Prenatal Checkup',
        description: 'Regular checkup with OB-GYN',
        date: today.add(const Duration(days: 7)),
        type: CalendarEventType.appointment,
      ),
      CalendarEvent(
        id: '2',
        title: 'Ultrasound',
        description: '20-week anatomy scan',
        date: today.add(const Duration(days: 14)),
        type: CalendarEventType.appointment,
      ),
      CalendarEvent(
        id: '3',
        title: 'Glucose Test',
        description: 'Gestational diabetes screening',
        date: today.add(const Duration(days: 21)),
        type: CalendarEventType.appointment,
      ),
      CalendarEvent(
        id: '4',
        title: 'Folic Acid',
        description: 'Daily supplement reminder',
        date: today,
        type: CalendarEventType.medicine,
      ),
    ];

    for (final event in events) {
      final date = DateTime(event.date.year, event.date.month, event.date.day);
      if (_events[date] != null) {
        _events[date]!.add(event);
      } else {
        _events[date] = [event];
      }
    }
  }

  void _loadPostpartumEvents() {
    final today = DateTime.now();
    final events = [
      CalendarEvent(
        id: '1',
        title: '2-Month Vaccines',
        description: 'DTaP, IPV, Hib, PCV13, RV',
        date: today.add(const Duration(days: 3)),
        type: CalendarEventType.vaccination,
      ),
      CalendarEvent(
        id: '2',
        title: 'Pediatrician Visit',
        description: 'Regular checkup',
        date: today.add(const Duration(days: 10)),
        type: CalendarEventType.appointment,
      ),
      CalendarEvent(
        id: '3',
        title: '4-Month Vaccines',
        description: 'DTaP, IPV, Hib, PCV13, RV',
        date: today.add(const Duration(days: 60)),
        type: CalendarEventType.vaccination,
      ),
    ];

    for (final event in events) {
      final date = DateTime(event.date.year, event.date.month, event.date.day);
      if (_events[date] != null) {
        _events[date]!.add(event);
      } else {
        _events[date] = [event];
      }
    }
  }

  List<CalendarEvent> _getEventsForDay(DateTime day) {
    return _events[DateTime(day.year, day.month, day.day)] ?? [];
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, _) {
        final user = authProvider.userModel!;
        final primaryColor = user.mode == UserMode.pregnancy 
            ? Colors.purple 
            : Colors.pink;

        return Scaffold(
          backgroundColor: primaryColor.shade50,
          appBar: AppBar(
            backgroundColor: primaryColor,
            elevation: 0,
            title: Text(
              user.mode == UserMode.pregnancy 
                  ? 'Pregnancy Calendar' 
                  : 'Baby Calendar',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            centerTitle: true,
            actions: [
              IconButton(
                icon: const Icon(Icons.add, color: Colors.white),
                onPressed: () => _showAddEventDialog(primaryColor),
              ),
            ],
          ),
          body: Column(
            children: [
              // Calendar Widget
              Container(
                margin: const EdgeInsets.all(16),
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
                child: TableCalendar<CalendarEvent>(
                  firstDay: DateTime.utc(2020, 1, 1),
                  lastDay: DateTime.utc(2030, 12, 31),
                  focusedDay: _focusedDay,
                  calendarFormat: _calendarFormat,
                  selectedDayPredicate: (day) {
                    return isSameDay(_selectedDay, day);
                  },
                  eventLoader: _getEventsForDay,
                  startingDayOfWeek: StartingDayOfWeek.monday,
                  calendarStyle: CalendarStyle(
                    outsideDaysVisible: false,
                    selectedDecoration: BoxDecoration(
                      color: primaryColor,
                      shape: BoxShape.circle,
                    ),
                    todayDecoration: BoxDecoration(
                      color: primaryColor.withOpacity(0.5),
                      shape: BoxShape.circle,
                    ),
                    markerDecoration: BoxDecoration(
                      color: Colors.orange,
                      shape: BoxShape.circle,
                    ),
                  ),
                  headerStyle: HeaderStyle(
                    formatButtonVisible: true,
                    titleCentered: true,
                    formatButtonShowsNext: false,
                    formatButtonDecoration: BoxDecoration(
                      color: primaryColor,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    formatButtonTextStyle: const TextStyle(
                      color: Colors.white,
                    ),
                  ),
                  onDaySelected: (selectedDay, focusedDay) {
                    if (!isSameDay(_selectedDay, selectedDay)) {
                      setState(() {
                        _selectedDay = selectedDay;
                        _focusedDay = focusedDay;
                      });
                    }
                  },
                  onFormatChanged: (format) {
                    if (_calendarFormat != format) {
                      setState(() {
                        _calendarFormat = format;
                      });
                    }
                  },
                  onPageChanged: (focusedDay) {
                    _focusedDay = focusedDay;
                  },
                ),
              ),
              
              // Events for Selected Day
              const SizedBox(height: 8),
              Expanded(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          _selectedDay != null
                              ? 'Events for ${DateFormat('MMM dd, yyyy').format(_selectedDay!)}'
                              : 'Select a date to view events',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: primaryColor,
                          ),
                        ),
                      ),
                      Expanded(
                        child: _selectedDay != null
                            ? _buildEventsList(_getEventsForDay(_selectedDay!), primaryColor)
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEventsList(List<CalendarEvent> events, Color primaryColor) {
    if (events.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.event_busy,
              size: 60,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 16),
            Text(
              'No events scheduled',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Tap + to add an event',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade500,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: events.length,
      itemBuilder: (context, index) {
        final event = events[index];
        return _buildEventCard(event, primaryColor);
      },
    );
  }

  Widget _buildEventCard(CalendarEvent event, Color primaryColor) {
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
      child: Row(
        children: [
          Container(
            width: 4,
            height: 50,
            decoration: BoxDecoration(
              color: _getEventTypeColor(event.type),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      _getEventTypeIcon(event.type),
                      color: _getEventTypeColor(event.type),
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        event.title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  event.description,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                  ),
                ),
                if (event.notes != null && event.notes!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    event.notes!,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade500,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ],
            ),
          ),
          PopupMenuButton(
            itemBuilder: (context) => [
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
              if (value == 'edit') {
                _editEvent(event, primaryColor);
              } else if (value == 'delete') {
                _deleteEvent(event);
              }
            },
          ),
        ],
      ),
    );
  }

  void _showAddEventDialog(Color primaryColor) {
    showDialog(
      context: context,
      builder: (context) => _buildEventDialog(primaryColor),
    );
  }

  void _editEvent(CalendarEvent event, Color primaryColor) {
    showDialog(
      context: context,
      builder: (context) => _buildEventDialog(primaryColor, event: event),
    );
  }

  Widget _buildEventDialog(Color primaryColor, {CalendarEvent? event}) {
    final titleController = TextEditingController(text: event?.title ?? '');
    final descriptionController = TextEditingController(text: event?.description ?? '');
    final notesController = TextEditingController(text: event?.notes ?? '');
    
    CalendarEventType selectedType = event?.type ?? CalendarEventType.appointment;
    DateTime selectedDate = event?.date ?? _selectedDay ?? DateTime.now();
    TimeOfDay selectedTime = TimeOfDay.fromDateTime(event?.date ?? DateTime.now());

    return StatefulBuilder(
      builder: (context, setDialogState) {
        return AlertDialog(
          title: Text(event == null ? 'Add Event' : 'Edit Event'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(
                    labelText: 'Event Title',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                
                // Description
                TextField(
                  controller: descriptionController,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 2,
                ),
                const SizedBox(height: 16),
                
                // Event Type
                const Text('Event Type:', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade400),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<CalendarEventType>(
                      value: selectedType,
                      isExpanded: true,
                      items: CalendarEventType.values.map((type) {
                        return DropdownMenuItem<CalendarEventType>(
                          value: type,
                          child: Row(
                            children: [
                              Icon(
                                _getEventTypeIcon(type),
                                color: _getEventTypeColor(type),
                                size: 18,
                              ),
                              const SizedBox(width: 8),
                              Text(_getEventTypeText(type)),
                            ],
                          ),
                        );
                      }).toList(),
                      onChanged: (CalendarEventType? newValue) {
                        if (newValue != null) {
                          setDialogState(() => selectedType = newValue);
                        }
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                
                // Date and Time
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.calendar_today),
                  title: Text('Date: ${DateFormat('MMM dd, yyyy').format(selectedDate)}'),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: selectedDate,
                      firstDate: DateTime.now().subtract(const Duration(days: 30)),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (picked != null) {
                      setDialogState(() => selectedDate = picked);
                    }
                  },
                ),
                
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.access_time),
                  title: Text('Time: ${selectedTime.format(context)}'),
                  onTap: () async {
                    final picked = await showTimePicker(
                      context: context,
                      initialTime: selectedTime,
                    );
                    if (picked != null) {
                      setDialogState(() => selectedTime = picked);
                    }
                  },
                ),
                
                // Notes
                const SizedBox(height: 16),
                TextField(
                  controller: notesController,
                  decoration: const InputDecoration(
                    labelText: 'Notes (optional)',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 2,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (titleController.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please enter event title')),
                  );
                  return;
                }
                
                final eventDateTime = DateTime(
                  selectedDate.year,
                  selectedDate.month,
                  selectedDate.day,
                  selectedTime.hour,
                  selectedTime.minute,
                );
                
                if (event == null) {
                  _addEvent(
                    titleController.text.trim(),
                    descriptionController.text.trim(),
                    selectedType,
                    eventDateTime,
                    notesController.text.trim().isEmpty 
                        ? null 
                        : notesController.text.trim(),
                  );
                } else {
                  _updateEvent(
                    event,
                    titleController.text.trim(),
                    descriptionController.text.trim(),
                    selectedType,
                    eventDateTime,
                    notesController.text.trim().isEmpty 
                        ? null 
                        : notesController.text.trim(),
                  );
                }
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
              ),
              child: Text(event == null ? 'Add' : 'Update'),
            ),
          ],
        );
      },
    );
  }

  void _addEvent(
    String title,
    String description,
    CalendarEventType type,
    DateTime date,
    String? notes,
  ) {
    final newEvent = CalendarEvent(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      description: description,
      type: type,
      date: date,
      notes: notes,
    );

    setState(() {
      final dateKey = DateTime(date.year, date.month, date.day);
      if (_events[dateKey] != null) {
        _events[dateKey]!.add(newEvent);
      } else {
        _events[dateKey] = [newEvent];
      }
    });
  }

  void _updateEvent(
    CalendarEvent event,
    String title,
    String description,
    CalendarEventType type,
    DateTime date,
    String? notes,
  ) {
    setState(() {
      // Remove from old date
      final oldDateKey = DateTime(event.date.year, event.date.month, event.date.day);
      _events[oldDateKey]?.remove(event);
      if (_events[oldDateKey]?.isEmpty == true) {
        _events.remove(oldDateKey);
      }

      // Add to new date
      final newEvent = CalendarEvent(
        id: event.id,
        title: title,
        description: description,
        type: type,
        date: date,
        notes: notes,
      );

      final newDateKey = DateTime(date.year, date.month, date.day);
      if (_events[newDateKey] != null) {
        _events[newDateKey]!.add(newEvent);
      } else {
        _events[newDateKey] = [newEvent];
      }
    });
  }

  void _deleteEvent(CalendarEvent event) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Event'),
        content: Text('Are you sure you want to delete "${event.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                final dateKey = DateTime(event.date.year, event.date.month, event.date.day);
                _events[dateKey]?.remove(event);
                if (_events[dateKey]?.isEmpty == true) {
                  _events.remove(dateKey);
                }
              });
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  IconData _getEventTypeIcon(CalendarEventType type) {
    switch (type) {
      case CalendarEventType.appointment:
        return Icons.medical_services;
      case CalendarEventType.vaccination:
        return Icons.vaccines;
      case CalendarEventType.milestone:
        return Icons.stars;
      case CalendarEventType.medicine:
        return Icons.medication;
      case CalendarEventType.other:
        return Icons.event;
    }
  }

  Color _getEventTypeColor(CalendarEventType type) {
    switch (type) {
      case CalendarEventType.appointment:
        return Colors.blue;
      case CalendarEventType.vaccination:
        return Colors.green;
      case CalendarEventType.milestone:
        return Colors.orange;
      case CalendarEventType.medicine:
        return Colors.purple;
      case CalendarEventType.other:
        return Colors.grey;
    }
  }

  String _getEventTypeText(CalendarEventType type) {
    switch (type) {
      case CalendarEventType.appointment:
        return 'Appointment';
      case CalendarEventType.vaccination:
        return 'Vaccination';
      case CalendarEventType.milestone:
        return 'Milestone';
      case CalendarEventType.medicine:
        return 'Medicine';
      case CalendarEventType.other:
        return 'Other';
    }
  }
}