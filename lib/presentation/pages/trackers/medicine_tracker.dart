// lib/presentation/pages/trackers/medicine_tracker.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class MedicineEntry {
  final String id;
  final String name;
  final String dosage;
  final String frequency;
  final List<TimeOfDay> scheduledTimes;
  final DateTime startDate;
  final DateTime? endDate;
  final String? notes;
  final List<MedicineDose> doses;
  final String category; // prenatal, vitamin, supplement, prescribed

  MedicineEntry({
    required this.id,
    required this.name,
    required this.dosage,
    required this.frequency,
    required this.scheduledTimes,
    required this.startDate,
    this.endDate,
    this.notes,
    this.doses = const [],
    required this.category,
  });
}

class MedicineDose {
  final String id;
  final String medicineId;
  final DateTime scheduledTime;
  final DateTime? takenTime;
  final bool isTaken;
  final bool isSkipped;
  final String? notes;

  MedicineDose({
    required this.id,
    required this.medicineId,
    required this.scheduledTime,
    this.takenTime,
    this.isTaken = false,
    this.isSkipped = false,
    this.notes,
  });
}

class MedicineTracker extends StatefulWidget {
  const MedicineTracker({super.key});

  @override
  State<MedicineTracker> createState() => _MedicineTrackerState();
}

class _MedicineTrackerState extends State<MedicineTracker> {
  final List<MedicineEntry> _medicines = [];
  final List<MedicineDose> _todaysDoses = [];

  final List<String> _categories = [
    'Prenatal Vitamin',
    'Vitamin',
    'Supplement',
    'Prescribed',
    'Other'
  ];

  final List<String> _frequencies = [
    'Once daily',
    'Twice daily',
    'Three times daily',
    'Four times daily',
    'Every other day',
    'Weekly',
    'As needed'
  ];

  @override
  void initState() {
    super.initState();
    _loadSampleData();
    _generateTodaysDoses();
  }

  void _loadSampleData() {
    _medicines.addAll([
      MedicineEntry(
        id: '1',
        name: 'Prenatal Vitamin',
        dosage: '1 tablet',
        frequency: 'Once daily',
        scheduledTimes: [const TimeOfDay(hour: 9, minute: 0)],
        startDate: DateTime.now().subtract(const Duration(days: 30)),
        category: 'Prenatal Vitamin',
        notes: 'Take with food',
      ),
      MedicineEntry(
        id: '2',
        name: 'Iron Supplement',
        dosage: '65mg',
        frequency: 'Twice daily',
        scheduledTimes: [
          const TimeOfDay(hour: 9, minute: 0),
          const TimeOfDay(hour: 21, minute: 0)
        ],
        startDate: DateTime.now().subtract(const Duration(days: 15)),
        category: 'Supplement',
        notes: 'Take on empty stomach',
      ),
    ]);
  }

  void _generateTodaysDoses() {
    final today = DateTime.now();
    _todaysDoses.clear();

    for (final medicine in _medicines) {
      for (final time in medicine.scheduledTimes) {
        final scheduledDateTime = DateTime(
          today.year,
          today.month,
          today.day,
          time.hour,
          time.minute,
        );

        _todaysDoses.add(MedicineDose(
          id: '${medicine.id}_${time.hour}_${time.minute}',
          medicineId: medicine.id,
          scheduledTime: scheduledDateTime,
        ));
      }
    }

    _todaysDoses.sort((a, b) => a.scheduledTime.compareTo(b.scheduledTime));
  }

  @override
  Widget build(BuildContext context) {
    final upcomingDoses = _todaysDoses
        .where((dose) => !dose.isTaken && !dose.isSkipped && dose.scheduledTime.isAfter(DateTime.now()))
        .take(3)
        .toList();

    final overdueDoses = _todaysDoses
        .where((dose) => !dose.isTaken && !dose.isSkipped && dose.scheduledTime.isBefore(DateTime.now()))
        .toList();

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          const Text(
            'Medicine Tracker',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.orange,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Keep track of your medications and supplements',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 24),

          // Add Medicine Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _showAddMedicineDialog,
              icon: const Icon(Icons.add),
              label: const Text('Add Medicine'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Today's Overview
          Container(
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
                    Icon(Icons.today, color: Colors.orange.shade300),
                    const SizedBox(width: 8),
                    const Text(
                      'Today\'s Overview',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.orange,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _buildOverviewItem(
                        'Total',
                        _todaysDoses.length.toString(),
                        Icons.medication,
                        Colors.blue,
                      ),
                    ),
                    Expanded(
                      child: _buildOverviewItem(
                        'Taken',
                        _todaysDoses.where((d) => d.isTaken).length.toString(),
                        Icons.check_circle,
                        Colors.green,
                      ),
                    ),
                    Expanded(
                      child: _buildOverviewItem(
                        'Overdue',
                        overdueDoses.length.toString(),
                        Icons.warning,
                        Colors.red,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Overdue Doses Alert
          if (overdueDoses.isNotEmpty) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.red.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.warning, color: Colors.red.shade600),
                      const SizedBox(width: 8),
                      Text(
                        'Overdue Medications',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.red.shade600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ...overdueDoses.map((dose) {
                    final medicine = _medicines.firstWhere((m) => m.id == dose.medicineId);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              '${medicine.name} - ${DateFormat('HH:mm').format(dose.scheduledTime)}',
                              style: TextStyle(color: Colors.red.shade700),
                            ),
                          ),
                          Row(
                            children: [
                              TextButton(
                                onPressed: () => _markDoseAsTaken(dose),
                                child: const Text('Take Now'),
                              ),
                              TextButton(
                                onPressed: () => _markDoseAsSkipped(dose),
                                child: const Text('Skip'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],

          // Upcoming Doses
          if (upcomingDoses.isNotEmpty) ...[
            const Text(
              'Upcoming Today',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.orange,
              ),
            ),
            const SizedBox(height: 16),
            ...upcomingDoses.map((dose) {
              final medicine = _medicines.firstWhere((m) => m.id == dose.medicineId);
              return _buildUpcomingDoseCard(dose, medicine);
            }).toList(),
            const SizedBox(height: 24),
          ],

          // Medicine List
          const Text(
            'Your Medications',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.orange,
            ),
          ),
          const SizedBox(height: 16),

          Expanded(
            child: _medicines.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    itemCount: _medicines.length,
                    itemBuilder: (context, index) {
                      final medicine = _medicines[index];
                      return _buildMedicineCard(medicine);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildOverviewItem(String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 30),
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

  Widget _buildUpcomingDoseCard(MedicineDose dose, MedicineEntry medicine) {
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
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.orange.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.medication,
              color: Colors.orange,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  medicine.name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${medicine.dosage} - ${DateFormat('HH:mm').format(dose.scheduledTime)}',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
          Row(
            children: [
              IconButton(
                onPressed: () => _markDoseAsTaken(dose),
                icon: const Icon(Icons.check_circle, color: Colors.green),
              ),
              IconButton(
                onPressed: () => _markDoseAsSkipped(dose),
                icon: Icon(Icons.cancel, color: Colors.red.shade400),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.medication,
            size: 80,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 16),
          Text(
            'No medications added yet',
            style: TextStyle(
              fontSize: 20,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Start tracking your medicines and supplements!',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey.shade500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMedicineCard(MedicineEntry medicine) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: _getCategoryColor(medicine.category).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        medicine.category,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: _getCategoryColor(medicine.category),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      medicine.name,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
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
                    _editMedicine(medicine);
                  } else if (value == 'delete') {
                    _deleteMedicine(medicine);
                  }
                },
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(Icons.medication, size: 16, color: Colors.grey.shade600),
              const SizedBox(width: 4),
              Text(
                medicine.dosage,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey.shade700,
                ),
              ),
              const SizedBox(width: 16),
              Icon(Icons.schedule, size: 16, color: Colors.grey.shade600),
              const SizedBox(width: 4),
              Text(
                medicine.frequency,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey.shade700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Times: ${medicine.scheduledTimes.map((t) => t.format(context)).join(', ')}',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade600,
            ),
          ),
          if (medicine.notes != null && medicine.notes!.isNotEmpty) ...[
            const SizedBox(height: 12),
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
                      medicine.notes!,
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

  void _showAddMedicineDialog() {
    showDialog(
      context: context,
      builder: (context) => _buildMedicineDialog(),
    );
  }

  void _editMedicine(MedicineEntry medicine) {
    showDialog(
      context: context,
      builder: (context) => _buildMedicineDialog(medicine: medicine),
    );
  }

  Widget _buildMedicineDialog({MedicineEntry? medicine}) {
    final nameController = TextEditingController(text: medicine?.name ?? '');
    final dosageController = TextEditingController(text: medicine?.dosage ?? '');
    final notesController = TextEditingController(text: medicine?.notes ?? '');
    
    String selectedCategory = medicine?.category ?? _categories.first;
    String selectedFrequency = medicine?.frequency ?? _frequencies.first;
    List<TimeOfDay> selectedTimes = List.from(medicine?.scheduledTimes ?? [const TimeOfDay(hour: 9, minute: 0)]);

    return StatefulBuilder(
      builder: (context, setDialogState) {
        return AlertDialog(
          title: Text(medicine == null ? 'Add Medicine' : 'Edit Medicine'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Name
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Medicine Name',
                    hintText: 'e.g., Prenatal Vitamin',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                
                // Dosage
                TextField(
                  controller: dosageController,
                  decoration: const InputDecoration(
                    labelText: 'Dosage',
                    hintText: 'e.g., 1 tablet, 500mg',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                
                // Category
                const Text('Category:', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade400),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: selectedCategory,
                      isExpanded: true,
                      items: _categories.map((String category) {
                        return DropdownMenuItem<String>(
                          value: category,
                          child: Text(category),
                        );
                      }).toList(),
                      onChanged: (String? newValue) {
                        if (newValue != null) {
                          setDialogState(() => selectedCategory = newValue);
                        }
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                
                // Frequency
                const Text('Frequency:', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade400),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: selectedFrequency,
                      isExpanded: true,
                      items: _frequencies.map((String frequency) {
                        return DropdownMenuItem<String>(
                          value: frequency,
                          child: Text(frequency),
                        );
                      }).toList(),
                      onChanged: (String? newValue) {
                        if (newValue != null) {
                          setDialogState(() {
                            selectedFrequency = newValue;
                            // Auto-update times based on frequency
                            _updateTimesForFrequency(newValue, selectedTimes, setDialogState);
                          });
                        }
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                
                // Times
                const Text('Times:', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                ...selectedTimes.asMap().entries.map((entry) {
                  final index = entry.key;
                  final time = entry.value;
                  return ListTile(
                    leading: const Icon(Icons.access_time),
                    title: Text('Time ${index + 1}: ${time.format(context)}'),
                    trailing: selectedTimes.length > 1
                        ? IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () {
                              setDialogState(() {
                                selectedTimes.removeAt(index);
                              });
                            },
                          )
                        : null,
                    onTap: () async {
                      final picked = await showTimePicker(
                        context: context,
                        initialTime: time,
                      );
                      if (picked != null) {
                        setDialogState(() {
                          selectedTimes[index] = picked;
                        });
                      }
                    },
                  );
                }).toList(),
                
                // Add Time Button
                TextButton.icon(
                  onPressed: () {
                    setDialogState(() {
                      selectedTimes.add(const TimeOfDay(hour: 12, minute: 0));
                    });
                  },
                  icon: const Icon(Icons.add),
                  label: const Text('Add Time'),
                ),
                
                // Notes
                const SizedBox(height: 16),
                TextField(
                  controller: notesController,
                  decoration: const InputDecoration(
                    labelText: 'Notes (optional)',
                    hintText: 'Instructions, side effects, etc.',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 3,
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
                if (nameController.text.trim().isEmpty || 
                    dosageController.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please fill in medicine name and dosage')),
                  );
                  return;
                }
                
                if (medicine == null) {
                  _addMedicine(
                    nameController.text.trim(),
                    dosageController.text.trim(),
                    selectedCategory,
                    selectedFrequency,
                    selectedTimes,
                    notesController.text.trim().isEmpty 
                        ? null 
                        : notesController.text.trim(),
                  );
                } else {
                  _updateMedicine(
                    medicine,
                    nameController.text.trim(),
                    dosageController.text.trim(),
                    selectedCategory,
                    selectedFrequency,
                    selectedTimes,
                    notesController.text.trim().isEmpty 
                        ? null 
                        : notesController.text.trim(),
                  );
                }
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                foregroundColor: Colors.white,
              ),
              child: Text(medicine == null ? 'Add' : 'Update'),
            ),
          ],
        );
      },
    );
  }

  void _updateTimesForFrequency(String frequency, List<TimeOfDay> times, StateSetter setDialogState) {
    switch (frequency) {
      case 'Once daily':
        times.clear();
        times.add(const TimeOfDay(hour: 9, minute: 0));
        break;
      case 'Twice daily':
        times.clear();
        times.addAll([
          const TimeOfDay(hour: 9, minute: 0),
          const TimeOfDay(hour: 21, minute: 0),
        ]);
        break;
      case 'Three times daily':
        times.clear();
        times.addAll([
          const TimeOfDay(hour: 9, minute: 0),
          const TimeOfDay(hour: 14, minute: 0),
          const TimeOfDay(hour: 21, minute: 0),
        ]);
        break;
      case 'Four times daily':
        times.clear();
        times.addAll([
          const TimeOfDay(hour: 8, minute: 0),
          const TimeOfDay(hour: 12, minute: 0),
          const TimeOfDay(hour: 16, minute: 0),
          const TimeOfDay(hour: 20, minute: 0),
        ]);
        break;
    }
  }

  void _addMedicine(
    String name,
    String dosage,
    String category,
    String frequency,
    List<TimeOfDay> times,
    String? notes,
  ) {
    setState(() {
      _medicines.add(MedicineEntry(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: name,
        dosage: dosage,
        frequency: frequency,
        scheduledTimes: times,
        startDate: DateTime.now(),
        category: category,
        notes: notes,
      ));
    });
    _generateTodaysDoses();
  }

  void _updateMedicine(
    MedicineEntry medicine,
    String name,
    String dosage,
    String category,
    String frequency,
    List<TimeOfDay> times,
    String? notes,
  ) {
    setState(() {
      final index = _medicines.indexOf(medicine);
      _medicines[index] = MedicineEntry(
        id: medicine.id,
        name: name,
        dosage: dosage,
        frequency: frequency,
        scheduledTimes: times,
        startDate: medicine.startDate,
        endDate: medicine.endDate,
        category: category,
        notes: notes,
        doses: medicine.doses,
      );
    });
    _generateTodaysDoses();
  }

  void _deleteMedicine(MedicineEntry medicine) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Medicine'),
        content: Text('Are you sure you want to delete "${medicine.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _medicines.remove(medicine);
              });
              _generateTodaysDoses();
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

  void _markDoseAsTaken(MedicineDose dose) {
    setState(() {
      final index = _todaysDoses.indexWhere((d) => d.id == dose.id);
      if (index != -1) {
        _todaysDoses[index] = MedicineDose(
          id: dose.id,
          medicineId: dose.medicineId,
          scheduledTime: dose.scheduledTime,
          takenTime: DateTime.now(),
          isTaken: true,
        );
      }
    });
  }

  void _markDoseAsSkipped(MedicineDose dose) {
    setState(() {
      final index = _todaysDoses.indexWhere((d) => d.id == dose.id);
      if (index != -1) {
        _todaysDoses[index] = MedicineDose(
          id: dose.id,
          medicineId: dose.medicineId,
          scheduledTime: dose.scheduledTime,
          isSkipped: true,
        );
      }
    });
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'Prenatal Vitamin':
        return Colors.purple;
      case 'Vitamin':
        return Colors.green;
      case 'Supplement':
        return Colors.blue;
      case 'Prescribed':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }
}