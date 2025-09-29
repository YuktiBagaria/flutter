// lib/presentation/pages/trackers/sleep_tracker.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class SleepEntry {
  final String id;
  final DateTime startTime;
  final DateTime? endTime;
  final SleepType type;
  final String? notes;

  SleepEntry({
    required this.id,
    required this.startTime,
    this.endTime,
    required this.type,
    this.notes,
  });

  Duration? get duration {
    if (endTime != null) {
      return endTime!.difference(startTime);
    }
    return null;
  }
}

enum SleepType { nightSleep, nap }

class SleepTracker extends StatefulWidget {
  const SleepTracker({super.key});

  @override
  State<SleepTracker> createState() => _SleepTrackerState();
}

class _SleepTrackerState extends State<SleepTracker> {
  final List<SleepEntry> _entries = [];
  SleepEntry? _activeSession;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          const Text(
            'Sleep Tracker',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.indigo,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Monitor your baby\'s sleep patterns',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 24),
          
          // Active Session Card
          if (_activeSession != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: Colors.blue.shade100,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.blue.shade300),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Icon(Icons.bedtime, color: Colors.blue.shade700),
                      const SizedBox(width: 8),
                      Text(
                        'Baby is Sleeping',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue.shade700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Started: ${DateFormat('HH:mm').format(_activeSession!.startTime)}',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.blue.shade600,
                    ),
                  ),
                  Text(
                    'Duration: ${_formatCurrentDuration()}',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.blue.shade600,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _stopSession,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Baby Woke Up'),
                  ),
                ],
              ),
            ),
          
          // Quick Start Buttons
          if (_activeSession == null) ...[
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _startSession(SleepType.nightSleep),
                    icon: const Icon(Icons.nightlight),
                    label: const Text('Night Sleep'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.indigo,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _startSession(SleepType.nap),
                    icon: const Icon(Icons.bedtime),
                    label: const Text('Nap'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _showAddManualEntry,
                icon: const Icon(Icons.add),
                label: const Text('Add Manual Entry'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.indigo,
                  side: const BorderSide(color: Colors.indigo),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
          
          // Today's Summary
          _buildTodaysSummary(),
          const SizedBox(height: 24),
          
          // Recent Entries
          const Text(
            'Recent Sleep Sessions',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.indigo,
            ),
          ),
          const SizedBox(height: 16),
          
          Expanded(
            child: _entries.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    itemCount: _entries.length,
                    itemBuilder: (context, index) {
                      final entry = _entries.reversed.toList()[index];
                      return _buildEntryCard(entry);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildTodaysSummary() {
    final today = DateTime.now();
    final todayEntries = _entries.where((entry) {
      return entry.startTime.day == today.day &&
             entry.startTime.month == today.month &&
             entry.startTime.year == today.year;
    }).toList();

    final totalSleep = todayEntries.fold<Duration>(
      Duration.zero,
      (sum, entry) => sum + (entry.duration ?? Duration.zero),
    );

    final naps = todayEntries.where((e) => e.type == SleepType.nap).length;
    final nightSleeps = todayEntries.where((e) => e.type == SleepType.nightSleep).length;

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
              Icon(Icons.today, color: Colors.indigo.shade300),
              const SizedBox(width: 8),
              const Text(
                'Today\'s Sleep Summary',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.indigo,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildSummaryItem(
                  'Total Sleep',
                  _formatDuration(totalSleep),
                  Icons.bedtime,
                ),
              ),
              Expanded(
                child: _buildSummaryItem(
                  'Naps',
                  naps.toString(),
                  Icons.refresh,
                ),
              ),
              Expanded(
                child: _buildSummaryItem(
                  'Night Sleep',
                  nightSleeps.toString(),
                  Icons.nightlight,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.indigo.shade300, size: 30),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade600,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.bedtime,
            size: 80,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 16),
          Text(
            'No sleep entries yet',
            style: TextStyle(
              fontSize: 20,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Start tracking your baby\'s sleep!',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey.shade500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEntryCard(SleepEntry entry) {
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    _getSleepIcon(entry.type),
                    color: _getSleepColor(entry.type),
                    size: 24,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _getSleepTypeText(entry.type),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              IconButton(
                onPressed: () => _deleteEntry(entry),
                icon: Icon(Icons.delete, color: Colors.red.shade400),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Started: ${DateFormat('MMM dd, HH:mm').format(entry.startTime)}',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade600,
            ),
          ),
          if (entry.endTime != null) ...[
            Text(
              'Ended: ${DateFormat('HH:mm').format(entry.endTime!)}',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade600,
              ),
            ),
            Text(
              'Duration: ${_formatDuration(entry.duration!)}',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.indigo,
              ),
            ),
          ] else
            Text(
              'Currently sleeping...',
              style: TextStyle(
                fontSize: 14,
                color: Colors.blue.shade600,
                fontStyle: FontStyle.italic,
              ),
            ),
          if (entry.notes != null && entry.notes!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                'Notes: ${entry.notes}',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade700,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _startSession(SleepType type) {
    setState(() {
      _activeSession = SleepEntry(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        startTime: DateTime.now(),
        type: type,
      );
    });
  }

  void _stopSession() {
    if (_activeSession != null) {
      setState(() {
        final completedEntry = SleepEntry(
          id: _activeSession!.id,
          startTime: _activeSession!.startTime,
          endTime: DateTime.now(),
          type: _activeSession!.type,
        );
        _entries.add(completedEntry);
        _activeSession = null;
      });
    }
  }

  void _showAddManualEntry() {
    showDialog(
      context: context,
      builder: (context) => _buildManualEntryDialog(),
    );
  }

  Widget _buildManualEntryDialog() {
    final notesController = TextEditingController();
    
    SleepType selectedType = SleepType.nap;
    DateTime selectedDate = DateTime.now();
    TimeOfDay startTime = TimeOfDay.now();
    TimeOfDay? endTime;

    return StatefulBuilder(
      builder: (context, setDialogState) {
        return AlertDialog(
          title: const Text('Add Sleep Entry'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Date Selection
                ListTile(
                  leading: const Icon(Icons.calendar_today),
                  title: Text(DateFormat('MMM dd, yyyy').format(selectedDate)),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: selectedDate,
                      firstDate: DateTime.now().subtract(const Duration(days: 30)),
                      lastDate: DateTime.now(),
                    );
                    if (picked != null) {
                      setDialogState(() => selectedDate = picked);
                    }
                  },
                ),
                
                // Sleep Type Selection
                const Text('Sleep Type:', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Column(
                  children: [
                    RadioListTile<SleepType>(
                      title: const Text('Night Sleep'),
                      value: SleepType.nightSleep,
                      groupValue: selectedType,
                      onChanged: (value) {
                        setDialogState(() => selectedType = value!);
                      },
                    ),
                    RadioListTile<SleepType>(
                      title: const Text('Nap'),
                      value: SleepType.nap,
                      groupValue: selectedType,
                      onChanged: (value) {
                        setDialogState(() => selectedType = value!);
                      },
                    ),
                  ],
                ),
                
                // Time Selection
                const SizedBox(height: 16),
                ListTile(
                  leading: const Icon(Icons.access_time),
                  title: Text('Sleep Start: ${startTime.format(context)}'),
                  onTap: () async {
                    final picked = await showTimePicker(
                      context: context,
                      initialTime: startTime,
                    );
                    if (picked != null) {
                      setDialogState(() => startTime = picked);
                    }
                  },
                ),
                
                ListTile(
                  leading: const Icon(Icons.access_time_filled),
                  title: Text(endTime != null 
                      ? 'Wake Up: ${endTime!.format(context)}' 
                      : 'Wake Up: Not set'),
                  onTap: () async {
                    final picked = await showTimePicker(
                      context: context,
                      initialTime: endTime ?? TimeOfDay.now(),
                    );
                    if (picked != null) {
                      setDialogState(() => endTime = picked);
                    }
                  },
                ),
                
                // Notes
                const SizedBox(height: 16),
                TextField(
                  controller: notesController,
                  decoration: const InputDecoration(
                    labelText: 'Notes (optional)',
                    hintText: 'How was the sleep quality?',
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
                _addManualEntry(
                  selectedDate,
                  startTime,
                  endTime,
                  selectedType,
                  notesController.text.isEmpty ? null : notesController.text,
                );
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.indigo,
                foregroundColor: Colors.white,
              ),
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  void _addManualEntry(
    DateTime date,
    TimeOfDay startTime,
    TimeOfDay? endTime,
    SleepType type,
    String? notes,
  ) {
    final startDateTime = DateTime(
      date.year,
      date.month,
      date.day,
      startTime.hour,
      startTime.minute,
    );

    DateTime? endDateTime;
    if (endTime != null) {
      endDateTime = DateTime(
        date.year,
        date.month,
        date.day,
        endTime.hour,
        endTime.minute,
      );
      
      // If end time is before start time, assume it's the next day
      if (endDateTime.isBefore(startDateTime)) {
        endDateTime = endDateTime.add(const Duration(days: 1));
      }
    }

    setState(() {
      _entries.add(SleepEntry(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        startTime: startDateTime,
        endTime: endDateTime,
        type: type,
        notes: notes,
      ));
    });
  }

  void _deleteEntry(SleepEntry entry) {
    setState(() {
      _entries.remove(entry);
    });
  }

  String _formatCurrentDuration() {
    if (_activeSession != null) {
      final duration = DateTime.now().difference(_activeSession!.startTime);
      return _formatDuration(duration);
    }
    return '';
  }

  IconData _getSleepIcon(SleepType type) {
    switch (type) {
      case SleepType.nightSleep:
        return Icons.nightlight;
      case SleepType.nap:
        return Icons.bedtime;
    }
  }

  Color _getSleepColor(SleepType type) {
    switch (type) {
      case SleepType.nightSleep:
        return Colors.indigo;
      case SleepType.nap:
        return Colors.blue;
    }
  }

  String _getSleepTypeText(SleepType type) {
    switch (type) {
      case SleepType.nightSleep:
        return 'Night Sleep';
      case SleepType.nap:
        return 'Nap';
    }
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