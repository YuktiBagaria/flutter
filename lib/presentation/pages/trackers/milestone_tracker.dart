// lib/presentation/pages/trackers/milestone_tracker.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../widgets/common/custom_button.dart';
import '../../widgets/common/custom_text_field.dart';
import '../../widgets/common/error_widget.dart';
import '../../widgets/trackers/tracker_entry_card.dart';

class MilestoneEntry {
  final String id;
  final String title;
  final String description;
  final DateTime achievedDate;
  final String category;
  final String? notes;
  final List<String> photos; // photo paths

  MilestoneEntry({
    required this.id,
    required this.title,
    required this.description,
    required this.achievedDate,
    required this.category,
    this.notes,
    this.photos = const [],
  });
}

class MilestoneTracker extends StatefulWidget {
  const MilestoneTracker({super.key});

  @override
  State<MilestoneTracker> createState() => _MilestoneTrackerState();
}

class _MilestoneTrackerState extends State<MilestoneTracker> {
  final List<MilestoneEntry> _milestones = [];
  String _selectedCategory = 'All';

  final List<String> _categories = [
    'All',
    'Physical',
    'Cognitive',
    'Social',
    'Communication',
    'Other'
  ];

  final Map<String, List<Map<String, String>>> _suggestedMilestones = {
    'Physical': [
      {'title': 'First Smile', 'description': 'Baby smiled for the first time'},
      {'title': 'Holds Head Up', 'description': 'Can hold head up independently'},
      {'title': 'Rolls Over', 'description': 'Rolled from back to front or front to back'},
      {'title': 'Sits Without Support', 'description': 'Can sit up without assistance'},
      {'title': 'Crawls', 'description': 'Started crawling or scooting'},
      {'title': 'Stands With Support', 'description': 'Can stand while holding onto something'},
      {'title': 'First Steps', 'description': 'Took first independent steps'},
      {'title': 'Walks Independently', 'description': 'Walking without support'},
    ],
    'Cognitive': [
      {'title': 'Recognizes Parents', 'description': 'Shows recognition of parents/caregivers'},
      {'title': 'Follows Objects', 'description': 'Tracks moving objects with eyes'},
      {'title': 'Plays Peek-a-Boo', 'description': 'Enjoys and participates in peek-a-boo'},
      {'title': 'Object Permanence', 'description': 'Understands objects exist when hidden'},
    ],
    'Communication': [
      {'title': 'First Coo', 'description': 'Made first cooing sounds'},
      {'title': 'Babbles', 'description': 'Started babbling (ba-ba, da-da sounds)'},
      {'title': 'First Word', 'description': 'Said first recognizable word'},
      {'title': 'Responds to Name', 'description': 'Turns head when name is called'},
      {'title': 'Waves Bye-Bye', 'description': 'Waves goodbye'},
    ],
    'Social': [
      {'title': 'Social Smile', 'description': 'Smiles in response to others'},
      {'title': 'Laughs', 'description': 'First laugh'},
      {'title': 'Stranger Anxiety', 'description': 'Shows wariness of strangers'},
      {'title': 'Separation Anxiety', 'description': 'Gets upset when parent leaves'},
    ]
  };

  @override
  Widget build(BuildContext context) {
    final filteredMilestones = _selectedCategory == 'All'
        ? _milestones
        : _milestones.where((m) => m.category == _selectedCategory).toList();

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          const Text(
            'Milestone Tracker',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.orange,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Record your baby\'s special moments',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 24),
          
          // Action Buttons - Using CustomButton widgets
          Row(
            children: [
              Expanded(
                child: CustomButton.primary(
                  text: 'Add Milestone',
                  onPressed: _showAddMilestoneDialog,
                  icon: Icons.add,
                  color: Colors.orange,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: CustomButton.outline(
                  text: 'Browse Ideas',
                  onPressed: _showSuggestedMilestones,
                  icon: Icons.lightbulb_outline,
                  color: Colors.orange,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          
          // Category Filter
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _categories.map((category) {
                final isSelected = category == _selectedCategory;
                return Container(
                  margin: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(category),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() {
                        _selectedCategory = category;
                      });
                    },
                    selectedColor: Colors.orange.withOpacity(0.2),
                    checkmarkColor: Colors.orange,
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 16),
          
          // Statistics
          if (_milestones.isNotEmpty) ...[
            _buildStatistics(),
            const SizedBox(height: 24),
          ],
          
          // Milestones List - Using TrackerEntryCard widgets
          Expanded(
            child: filteredMilestones.isEmpty
                ? CustomErrorWidget.empty(
                    title: _selectedCategory == 'All' 
                        ? 'No milestones recorded yet'
                        : 'No $_selectedCategory milestones yet',
                    message: 'Start recording your baby\'s achievements!',
                  )
                : ListView.builder(
                    itemCount: filteredMilestones.length,
                    itemBuilder: (context, index) {
                      final milestone = filteredMilestones.reversed.toList()[index];
                      return _buildMilestoneCard(milestone);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatistics() {
    final categoryCount = <String, int>{};
    for (final milestone in _milestones) {
      categoryCount[milestone.category] = (categoryCount[milestone.category] ?? 0) + 1;
    }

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
              Icon(Icons.bar_chart, color: Colors.orange.shade300),
              const SizedBox(width: 8),
              const Text(
                'Milestone Summary',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.orange,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Total Milestones: ${_milestones.length}',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          ...categoryCount.entries.map((entry) => Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  entry.key,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade700,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    entry.value.toString(),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.orange,
                    ),
                  ),
                ),
              ],
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildMilestoneCard(MilestoneEntry milestone) {
    final additionalInfo = <String, String>{
      'Category': milestone.category,
      'Age': _getAgeAtMilestone(milestone.achievedDate),
    };
    
    if (milestone.photos.isNotEmpty) {
      additionalInfo['Photos'] = '${milestone.photos.length} attached';
    }

    return TrackerEntryCard(
      title: milestone.title,
      subtitle: milestone.description,
      startTime: milestone.achievedDate,
      icon: Icons.stars,
      iconColor: _getCategoryColor(milestone.category),
      notes: milestone.notes,
      additionalInfo: additionalInfo,
      onEdit: () => _editMilestone(milestone),
      onDelete: () => _deleteMilestone(milestone),
      customActions: [
        GestureDetector(
          onTap: () => _addPhotoToMilestone(milestone),
          child: const Row(
            children: [
              Icon(Icons.camera_alt, size: 18),
              SizedBox(width: 8),
              Text('Add Photo'),
            ],
          ),
        ),
      ],
    );
  }

  void _showAddMilestoneDialog() {
    showDialog(
      context: context,
      builder: (context) => _buildMilestoneDialog(),
    );
  }

  void _editMilestone(MilestoneEntry milestone) {
    showDialog(
      context: context,
      builder: (context) => _buildMilestoneDialog(milestone: milestone),
    );
  }

  Widget _buildMilestoneDialog({MilestoneEntry? milestone}) {
    final titleController = TextEditingController(text: milestone?.title ?? '');
    final descriptionController = TextEditingController(text: milestone?.description ?? '');
    final notesController = TextEditingController(text: milestone?.notes ?? '');
    
    String selectedCategory = milestone?.category ?? 'Physical';
    DateTime selectedDate = milestone?.achievedDate ?? DateTime.now();

    return StatefulBuilder(
      builder: (context, setDialogState) {
        return AlertDialog(
          title: Text(milestone == null ? 'Add Milestone' : 'Edit Milestone'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title - Using CustomTextField
                CustomTextField(
                  label: 'Milestone Title',
                  controller: titleController,
                  hintText: 'e.g., First Smile',
                ),
                const SizedBox(height: 16),
                
                // Description - Using CustomTextField
                CustomTextField(
                  label: 'Description',
                  controller: descriptionController,
                  hintText: 'Describe what happened',
                  maxLines: 2,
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
                      items: _categories.skip(1).map((String category) {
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
                
                // Date
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.calendar_today),
                  title: Text('Date: ${DateFormat('MMM dd, yyyy').format(selectedDate)}'),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: selectedDate,
                      firstDate: DateTime.now().subtract(const Duration(days: 365)),
                      lastDate: DateTime.now(),
                    );
                    if (picked != null) {
                      setDialogState(() => selectedDate = picked);
                    }
                  },
                ),
                
                // Notes - Using CustomTextField
                const SizedBox(height: 16),
                CustomTextField(
                  label: 'Notes (optional)',
                  controller: notesController,
                  hintText: 'Any additional details',
                  maxLines: 3,
                ),
              ],
            ),
          ),
          actions: [
            CustomButton.text(
              text: 'Cancel',
              onPressed: () => Navigator.pop(context),
              color: Colors.grey,
            ),
            CustomButton.primary(
              text: milestone == null ? 'Add' : 'Update',
              onPressed: () {
                if (titleController.text.trim().isEmpty || 
                    descriptionController.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please fill in title and description')),
                  );
                  return;
                }
                
                if (milestone == null) {
                  _addMilestone(
                    titleController.text.trim(),
                    descriptionController.text.trim(),
                    selectedCategory,
                    selectedDate,
                    notesController.text.trim().isEmpty 
                        ? null 
                        : notesController.text.trim(),
                  );
                } else {
                  _updateMilestone(
                    milestone,
                    titleController.text.trim(),
                    descriptionController.text.trim(),
                    selectedCategory,
                    selectedDate,
                    notesController.text.trim().isEmpty 
                        ? null 
                        : notesController.text.trim(),
                  );
                }
                Navigator.pop(context);
              },
              color: Colors.orange,
            ),
          ],
        );
      },
    );
  }

  void _showSuggestedMilestones() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Suggested Milestones'),
        content: SizedBox(
          width: double.maxFinite,
          height: 400,
          child: DefaultTabController(
            length: _suggestedMilestones.keys.length,
            child: Column(
              children: [
                TabBar(
                  isScrollable: true,
                  labelColor: Colors.orange,
                  unselectedLabelColor: Colors.grey,
                  tabs: _suggestedMilestones.keys
                      .map((category) => Tab(text: category))
                      .toList(),
                ),
                Expanded(
                  child: TabBarView(
                    children: _suggestedMilestones.entries.map((entry) {
                      return ListView.builder(
                        itemCount: entry.value.length,
                        itemBuilder: (context, index) {
                          final suggestion = entry.value[index];
                          return ListTile(
                            title: Text(suggestion['title']!),
                            subtitle: Text(suggestion['description']!),
                            trailing: IconButton(
                              icon: const Icon(Icons.add, color: Colors.orange),
                              onPressed: () {
                                Navigator.pop(context);
                                _addSuggestedMilestone(
                                  suggestion['title']!,
                                  suggestion['description']!,
                                  entry.key,
                                );
                              },
                            ),
                          );
                        },
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          CustomButton.text(
            text: 'Close',
            onPressed: () => Navigator.pop(context),
            color: Colors.grey,
          ),
        ],
      ),
    );
  }

  void _addSuggestedMilestone(String title, String description, String category) {
    showDialog(
      context: context,
      builder: (context) => _buildMilestoneDialog(
        milestone: MilestoneEntry(
          id: '',
          title: title,
          description: description,
          achievedDate: DateTime.now(),
          category: category,
        ),
      ),
    );
  }

  void _addMilestone(
    String title,
    String description,
    String category,
    DateTime achievedDate,
    String? notes,
  ) {
    setState(() {
      _milestones.add(MilestoneEntry(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: title,
        description: description,
        achievedDate: achievedDate,
        category: category,
        notes: notes,
      ));
    });
    
    // Show success message
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Milestone "$title" added successfully!'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _updateMilestone(
    MilestoneEntry milestone,
    String title,
    String description,
    String category,
    DateTime achievedDate,
    String? notes,
  ) {
    setState(() {
      final index = _milestones.indexOf(milestone);
      _milestones[index] = MilestoneEntry(
        id: milestone.id,
        title: title,
        description: description,
        achievedDate: achievedDate,
        category: category,
        notes: notes,
        photos: milestone.photos,
      );
    });
  }

  void _deleteMilestone(MilestoneEntry milestone) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Milestone'),
        content: Text('Are you sure you want to delete "${milestone.title}"?'),
        actions: [
          CustomButton.text(
            text: 'Cancel',
            onPressed: () => Navigator.pop(context),
            color: Colors.grey,
          ),
          CustomButton.primary(
            text: 'Delete',
            onPressed: () {
              setState(() {
                _milestones.remove(milestone);
              });
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Milestone deleted'),
                  backgroundColor: Colors.red,
                ),
              );
            },
            color: Colors.red,
          ),
        ],
      ),
    );
  }

  void _addPhotoToMilestone(MilestoneEntry milestone) {
    // Placeholder for photo functionality
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Photo feature coming soon!'),
        backgroundColor: Colors.blue,
      ),
    );
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'Physical':
        return Colors.blue;
      case 'Cognitive':
        return Colors.purple;
      case 'Social':
        return Colors.green;
      case 'Communication':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  String _getAgeAtMilestone(DateTime milestoneDate) {
    // This is a simplified calculation
    // In a real app, you'd get the baby's birth date from user data
    final now = DateTime.now();
    final approximateBirthDate = now.subtract(const Duration(days: 180)); // Assuming 6 months old
    
    final ageAtMilestone = milestoneDate.difference(approximateBirthDate).inDays;
    
    if (ageAtMilestone < 30) {
      return '$ageAtMilestone days';
    } else if (ageAtMilestone < 365) {
      final months = (ageAtMilestone / 30).round();
      return '$months month${months > 1 ? 's' : ''}';
    } else {
      final years = (ageAtMilestone / 365).floor();
      final remainingDays = ageAtMilestone % 365;
      final months = (remainingDays / 30).round();
      if (months == 0) {
        return '$years year${years > 1 ? 's' : ''}';
      } else {
        return '$years year${years > 1 ? 's' : ''} $months month${months > 1 ? 's' : ''}';
      }
    }
  }
}