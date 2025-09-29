// lib/presentation/pages/trackers/feeding_tracker.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class FeedingEntry {
  final String id;
  final DateTime startTime;
  final DateTime? endTime;
  final FeedingType type;
  final FeedingSide? side; // For breastfeeding
  final double? amount; // For bottle feeding (ml)
  final String? notes;

  FeedingEntry({
    required this.id,
    required this.startTime,
    this.endTime,
    required this.type,
    this.side,
    this.amount,
    this.notes,
  });

  Duration? get duration {
    if (endTime != null) {
      return endTime!.difference(startTime);
    }
    return null;
  }
}

enum FeedingType { breast, bottle, both }
enum FeedingSide { left, right, both }

class FeedingTracker extends StatefulWidget {
  const FeedingTracker({super.key});

  @override
  State<FeedingTracker> createState() => _FeedingTrackerState();
}

class _FeedingTrackerState extends State<FeedingTracker> {
  final List<FeedingEntry> _entries = [];
  FeedingEntry? _activeSession;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          const Text(
            'Feeding Tracker',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.pink,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Track your baby\'s feeding sessions',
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
                color: Colors.green.shade100,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.green.shade300),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Icon(Icons.play_circle, color: Colors.green.shade700),
                      const SizedBox(width: 8),
                      Text(
                        'Active Feeding Session',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.green.shade700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Started: ${DateFormat('HH:mm').format(_activeSession!.startTime)}',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.green.shade600,
                    ),
                  ),
                  Text(
                    'Type: ${_getFeedingTypeText(_activeSession!.type)}',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.green.shade600,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _stopSession,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Stop Session'),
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
                    onPressed: () => _startSession(FeedingType.breast),
                    icon: const Icon(Icons.favorite),
                    label: const Text('Breastfeed'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.pink,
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
                    onPressed: () => _startSession(FeedingType.bottle),
                    icon: const Icon(Icons.local_drink),
                    label: const Text('Bottle'),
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
                  foregroundColor: Colors.pink,
                  side: const BorderSide(color: Colors.pink),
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
            'Recent Entries',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.pink,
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

    final totalSessions = todayEntries.length;
    final totalDuration = todayEntries.fold<Duration>(
      Duration.zero,
      (sum, entry) => sum + (entry.duration ?? Duration.zero),
    );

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
              Icon(Icons.today, color: Colors.pink.shade300),
              const SizedBox(width: 8),
              const Text(
                'Today\'s Summary',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.pink,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildSummaryItem(
                  'Sessions',
                  totalSessions.toString(),
                  Icons.restaurant,
                ),
              ),
              Expanded(
                child: _buildSummaryItem(
                  'Total Time',
                  _formatDuration(totalDuration),
                  Icons.timer,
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
        Icon(icon, color: Colors.pink.shade300, size: 30),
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
            Icons.restaurant,
            size: 80,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 16),
          Text(
            'No feeding entries yet',
            style: TextStyle(
              fontSize: 20,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Start tracking your baby\'s feeding!',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey.shade500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEntryCard(FeedingEntry entry) {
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
                    _getFeedingIcon(entry.type),
                    color: _getFeedingColor(entry.type),
                    size: 24,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _getFeedingTypeText(entry.type),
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
          if (entry.endTime != null)
            Text(
              'Duration: ${_formatDuration(entry.duration!)}',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade600,
              ),
            ),
          if (entry.side != null)
            Text(
              'Side: ${entry.side!.name.toUpperCase()}',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade600,
              ),
            ),
          if (entry.amount != null)
            Text(
              'Amount: ${entry.amount!.toInt()} ml',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade600,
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

  void _startSession(FeedingType type) {
    showDialog(
      context: context,
      builder: (context) => _buildStartSessionDialog(type),
    );
  }

  Widget _buildStartSessionDialog(FeedingType type) {
    FeedingSide? selectedSide;
    
    return StatefulBuilder(
      builder: (context, setDialogState) {
        return AlertDialog(
          title: Text('Start ${_getFeedingTypeText(type)} Session'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (type == FeedingType.breast) ...[
                const Text('Which side?'),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setDialogState(() => selectedSide = FeedingSide.left),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: selectedSide == FeedingSide.left 
                                ? Colors.pink.shade100 
                                : Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: selectedSide == FeedingSide.left 
                                  ? Colors.pink 
                                  : Colors.grey.shade300,
                            ),
                          ),
                          child: const Text(
                            'Left',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setDialogState(() => selectedSide = FeedingSide.right),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: selectedSide == FeedingSide.right 
                                ? Colors.pink.shade100 
                                : Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: selectedSide == FeedingSide.right 
                                  ? Colors.pink 
                                  : Colors.grey.shade300,
                            ),
                          ),
                          child: const Text(
                            'Right',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: (type == FeedingType.breast && selectedSide == null) 
                  ? null 
                  : () {
                      _startActiveSession(type, selectedSide);
                      Navigator.pop(context);
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.pink,
                foregroundColor: Colors.white,
              ),
              child: const Text('Start'),
            ),
          ],
        );
      },
    );
  }

  void _startActiveSession(FeedingType type, FeedingSide? side) {
    setState(() {
      _activeSession = FeedingEntry(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        startTime: DateTime.now(),
        type: type,
        side: side,
      );
    });
  }

  void _stopSession() {
    if (_activeSession != null) {
      setState(() {
        final completedEntry = FeedingEntry(
          id: _activeSession!.id,
          startTime: _activeSession!.startTime,
          endTime: DateTime.now(),
          type: _activeSession!.type,
          side: _activeSession!.side,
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
    final startTimeController = TextEditingController();
    final endTimeController = TextEditingController();
    final amountController = TextEditingController();
    final notesController = TextEditingController();
    
    FeedingType selectedType = FeedingType.breast;
    FeedingSide? selectedSide;
    DateTime selectedDate = DateTime.now();
    TimeOfDay startTime = TimeOfDay.now();
    TimeOfDay? endTime;

    return StatefulBuilder(
      builder: (context, setDialogState) {
        return AlertDialog(
          title: const Text('Add Manual Entry'),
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
                
                // Feeding Type Selection
                const Text('Feeding Type:', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: RadioListTile<FeedingType>(
                        title: const Text('Breast'),
                        value: FeedingType.breast,
                        groupValue: selectedType,
                        onChanged: (value) {
                          setDialogState(() => selectedType = value!);
                        },
                      ),
                    ),
                    Expanded(
                      child: RadioListTile<FeedingType>(
                        title: const Text('Bottle'),
                        value: FeedingType.bottle,
                        groupValue: selectedType,
                        onChanged: (value) {
                          setDialogState(() => selectedType = value!);
                        },
                      ),
                    ),
                  ],
                ),
                
                // Side Selection (if breastfeeding)
                if (selectedType == FeedingType.breast) ...[
                  const Text('Side:', style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setDialogState(() => selectedSide = FeedingSide.left),
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: selectedSide == FeedingSide.left 
                                  ? Colors.pink.shade100 
                                  : Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: selectedSide == FeedingSide.left 
                                    ? Colors.pink 
                                    : Colors.grey.shade300,
                              ),
                            ),
                            child: const Text('Left', textAlign: TextAlign.center),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setDialogState(() => selectedSide = FeedingSide.right),
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: selectedSide == FeedingSide.right 
                                  ? Colors.pink.shade100 
                                  : Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: selectedSide == FeedingSide.right 
                                    ? Colors.pink 
                                    : Colors.grey.shade300,
                              ),
                            ),
                            child: const Text('Right', textAlign: TextAlign.center),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
                
                // Time Selection
                const SizedBox(height: 16),
                ListTile(
                  leading: const Icon(Icons.access_time),
                  title: Text('Start: ${startTime.format(context)}'),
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
                      ? 'End: ${endTime!.format(context)}' 
                      : 'End: Not set'),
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
                
                // Amount (if bottle)
                if (selectedType == FeedingType.bottle) ...[
                  const SizedBox(height: 16),
                  TextField(
                    controller: amountController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Amount (ml)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
                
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
                _addManualEntry(
                  selectedDate,
                  startTime,
                  endTime,
                  selectedType,
                  selectedSide,
                  amountController.text.isEmpty 
                      ? null 
                      : double.tryParse(amountController.text),
                  notesController.text.isEmpty ? null : notesController.text,
                );
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.pink,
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
    FeedingType type,
    FeedingSide? side,
    double? amount,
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
    }

    setState(() {
      _entries.add(FeedingEntry(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        startTime: startDateTime,
        endTime: endDateTime,
        type: type,
        side: side,
        amount: amount,
        notes: notes,
      ));
    });
  }

  void _deleteEntry(FeedingEntry entry) {
    setState(() {
      _entries.remove(entry);
    });
  }

  IconData _getFeedingIcon(FeedingType type) {
    switch (type) {
      case FeedingType.breast:
        return Icons.favorite;
      case FeedingType.bottle:
        return Icons.local_drink;
      case FeedingType.both:
        return Icons.restaurant;
    }
  }

  Color _getFeedingColor(FeedingType type) {
    switch (type) {
      case FeedingType.breast:
        return Colors.pink;
      case FeedingType.bottle:
        return Colors.blue;
      case FeedingType.both:
        return Colors.purple;
    }
  }

  String _getFeedingTypeText(FeedingType type) {
    switch (type) {
      case FeedingType.breast:
        return 'Breastfeeding';
      case FeedingType.bottle:
        return 'Bottle Feeding';
      case FeedingType.both:
        return 'Mixed Feeding';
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