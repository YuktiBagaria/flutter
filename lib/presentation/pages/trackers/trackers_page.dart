// lib/presentation/pages/trackers/trackers_page.dart (COMPLETE VERSION)
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/auth_provider.dart';
import '../../../data/models/user_model.dart';
import 'feeding_tracker.dart';
import 'sleep_tracker.dart';
import 'medicine_tracker.dart';
import 'milestone_tracker.dart';

class BumpPhoto {
  final String id;
  final DateTime date;
  final int week;
  final String? imagePath;
  final String? notes;

  BumpPhoto({
    required this.id,
    required this.date,
    required this.week,
    this.imagePath,
    this.notes,
  });
}

class TrackersPage extends StatefulWidget {
  const TrackersPage({super.key});

  @override
  State<TrackersPage> createState() => _TrackersPageState();
}

class _TrackersPageState extends State<TrackersPage> with SingleTickerProviderStateMixin {
  TabController? _tabController;

  @override
  void initState() {
    super.initState();
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final user = authProvider.userModel;
    
    if (user != null) {
      final tabCount = user.mode == UserMode.pregnancy ? 2 : 4;
      _tabController = TabController(length: tabCount, vsync: this);
    }
  }

  @override
  void dispose() {
    _tabController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, _) {
        final user = authProvider.userModel!;
        final primaryColor = user.mode == UserMode.pregnancy 
            ? Colors.purple 
            : Colors.pink;

        if (_tabController == null) {
          final tabCount = user.mode == UserMode.pregnancy ? 2 : 4;
          _tabController = TabController(length: tabCount, vsync: this);
        }

        return Scaffold(
          backgroundColor: primaryColor.shade50,
          appBar: AppBar(
            backgroundColor: primaryColor,
            elevation: 0,
            title: const Text(
              'Trackers',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            centerTitle: true,
            bottom: TabBar(
              controller: _tabController,
              labelColor: Colors.white,
              unselectedLabelColor: Colors.white70,
              indicatorColor: Colors.white,
              tabs: user.mode == UserMode.pregnancy
                  ? const [
                      Tab(icon: Icon(Icons.medication), text: 'Medicine'),
                      Tab(icon: Icon(Icons.camera_alt), text: 'Bump Diary'),
                    ]
                  : const [
                      Tab(icon: Icon(Icons.restaurant), text: 'Feeding'),
                      Tab(icon: Icon(Icons.bedtime), text: 'Sleep'),
                      Tab(icon: Icon(Icons.medication), text: 'Medicine'),
                      Tab(icon: Icon(Icons.stars), text: 'Milestones'),
                    ],
            ),
          ),
          body: TabBarView(
            controller: _tabController,
            children: user.mode == UserMode.pregnancy
                ? const [
                    MedicineTracker(),
                    BumpPhotoTracker(),
                  ]
                : const [
                    FeedingTracker(),
                    SleepTracker(),
                    MedicineTracker(),
                    MilestoneTracker(),
                  ],
          ),
        );
      },
    );
  }
}

// Bump Photo Tracker for Pregnancy Mode
class BumpPhotoTracker extends StatefulWidget {
  const BumpPhotoTracker({super.key});

  @override
  State<BumpPhotoTracker> createState() => _BumpPhotoTrackerState();
}

class _BumpPhotoTrackerState extends State<BumpPhotoTracker> {
  final List<BumpPhoto> _photos = [];

  @override
  void initState() {
    super.initState();
    _loadSamplePhotos();
  }

  void _loadSamplePhotos() {
    // Add some sample photos
    final now = DateTime.now();
    _photos.addAll([
      BumpPhoto(
        id: '1',
        date: now.subtract(const Duration(days: 14)),
        week: 20,
        notes: 'Halfway there! Baby is the size of a banana.',
      ),
      BumpPhoto(
        id: '2',
        date: now.subtract(const Duration(days: 7)),
        week: 21,
        notes: 'Starting to feel more kicks.',
      ),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Bump Photo Diary',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.purple,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Capture your pregnancy journey week by week',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 24),
          
          // Add Photo Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _addPhoto,
              icon: const Icon(Icons.camera_alt),
              label: const Text('Take Bump Photo'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.purple,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          
          // Progress Summary
          if (_photos.isNotEmpty) ...[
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
                      Icon(Icons.photo_library, color: Colors.purple.shade300),
                      const SizedBox(width: 8),
                      const Text(
                        'Photo Progress',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.purple,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _buildProgressItem(
                          'Total Photos',
                          _photos.length.toString(),
                          Icons.photo,
                        ),
                      ),
                      Expanded(
                        child: _buildProgressItem(
                          'Latest Week',
                          _photos.isNotEmpty 
                              ? 'Week ${_photos.last.week}' 
                              : 'None',
                          Icons.calendar_today,
                        ),
                      ),
                      Expanded(
                        child: _buildProgressItem(
                          'First Photo',
                          _photos.isNotEmpty 
                              ? DateFormat('MMM dd').format(_photos.first.date)
                              : 'None',
                          Icons.history,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],
          
          // Photos Grid
          Expanded(
            child: _photos.isEmpty
                ? _buildEmptyState()
                : GridView.builder(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: 0.8,
                    ),
                    itemCount: _photos.length,
                    itemBuilder: (context, index) {
                      final photo = _photos.reversed.toList()[index];
                      return _buildPhotoCard(photo);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.purple.shade300, size: 30),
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
            Icons.photo_camera,
            size: 80,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 16),
          Text(
            'No photos yet',
            style: TextStyle(
              fontSize: 20,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Start documenting your bump!',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey.shade500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhotoCard(BumpPhoto photo) {
    return Container(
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
          // Photo Container
          Expanded(
            flex: 3,
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.purple.shade50,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
              ),
              child: photo.imagePath != null
                  ? ClipRRect(
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(16),
                        topRight: Radius.circular(16),
                      ),
                      child: Image.asset(
                        photo.imagePath!,
                        fit: BoxFit.cover,
                      ),
                    )
                  : Icon(
                      Icons.photo,
                      size: 60,
                      color: Colors.purple.shade300,
                    ),
            ),
          ),
          
          // Photo Info
          Expanded(
            flex: 2,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.purple.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'Week ${photo.week}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.purple,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        DateFormat('MMM dd, yyyy').format(photo.date),
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                  if (photo.notes != null && photo.notes!.isNotEmpty)
                    Text(
                      photo.notes!,
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade700,
                        fontStyle: FontStyle.italic,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      PopupMenuButton(
                        iconSize: 20,
                        itemBuilder: (context) => [
                          const PopupMenuItem(
                            value: 'view',
                            child: Row(
                              children: [
                                Icon(Icons.visibility, size: 18),
                                SizedBox(width: 8),
                                Text('View'),
                              ],
                            ),
                          ),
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
                          switch (value) {
                            case 'view':
                              _viewPhoto(photo);
                              break;
                            case 'edit':
                              _editPhoto(photo);
                              break;
                            case 'delete':
                              _deletePhoto(photo);
                              break;
                          }
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _addPhoto() {
    showDialog(
      context: context,
      builder: (context) => _buildPhotoDialog(),
    );
  }

  void _editPhoto(BumpPhoto photo) {
    showDialog(
      context: context,
      builder: (context) => _buildPhotoDialog(photo: photo),
    );
  }

  Widget _buildPhotoDialog({BumpPhoto? photo}) {
    final notesController = TextEditingController(text: photo?.notes ?? '');
    int selectedWeek = photo?.week ?? 22;
    DateTime selectedDate = photo?.date ?? DateTime.now();

    return StatefulBuilder(
      builder: (context, setDialogState) {
        return AlertDialog(
          title: Text(photo == null ? 'Add Bump Photo' : 'Edit Photo'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Week Selector
                const Text('Pregnancy Week:', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade400),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<int>(
                      value: selectedWeek,
                      isExpanded: true,
                      items: List.generate(40, (index) => index + 1).map((week) {
                        return DropdownMenuItem<int>(
                          value: week,
                          child: Text('Week $week'),
                        );
                      }).toList(),
                      onChanged: (int? newValue) {
                        if (newValue != null) {
                          setDialogState(() => selectedWeek = newValue);
                        }
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                
                // Date Selection
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.calendar_today),
                  title: Text('Date: ${DateFormat('MMM dd, yyyy').format(selectedDate)}'),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: selectedDate,
                      firstDate: DateTime.now().subtract(const Duration(days: 280)),
                      lastDate: DateTime.now(),
                    );
                    if (picked != null) {
                      setDialogState(() => selectedDate = picked);
                    }
                  },
                ),
                
                // Photo Selection (Mock)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.camera_alt),
                  title: const Text('Take or Select Photo'),
                  subtitle: const Text('Tap to open camera'),
                  onTap: () {
                    // In a real app, this would open the camera or gallery
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Camera would open here')),
                    );
                  },
                ),
                
                // Notes
                const SizedBox(height: 16),
                TextField(
                  controller: notesController,
                  decoration: const InputDecoration(
                    labelText: 'Notes (optional)',
                    hintText: 'How are you feeling this week?',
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
                if (photo == null) {
                  _saveBumpPhoto(selectedWeek, selectedDate, notesController.text.trim());
                } else {
                  _updateBumpPhoto(photo, selectedWeek, selectedDate, notesController.text.trim());
                }
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.purple,
                foregroundColor: Colors.white,
              ),
              child: Text(photo == null ? 'Save' : 'Update'),
            ),
          ],
        );
      },
    );
  }

  void _saveBumpPhoto(int week, DateTime date, String notes) {
    setState(() {
      _photos.add(BumpPhoto(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        week: week,
        date: date,
        notes: notes.isEmpty ? null : notes,
      ));
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Week $week photo saved!')),
    );
  }

  void _updateBumpPhoto(BumpPhoto photo, int week, DateTime date, String notes) {
    setState(() {
      final index = _photos.indexOf(photo);
      _photos[index] = BumpPhoto(
        id: photo.id,
        week: week,
        date: date,
        notes: notes.isEmpty ? null : notes,
        imagePath: photo.imagePath,
      );
    });
  }

  void _viewPhoto(BumpPhoto photo) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Week ${photo.week}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              height: 200,
              decoration: BoxDecoration(
                color: Colors.purple.shade50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: photo.imagePath != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.asset(
                        photo.imagePath!,
                        fit: BoxFit.cover,
                      ),
                    )
                  : Icon(
                      Icons.photo,
                      size: 80,
                      color: Colors.purple.shade300,
                    ),
            ),
            const SizedBox(height: 16),
            Text(
              'Date: ${DateFormat('MMM dd, yyyy').format(photo.date)}',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            if (photo.notes != null && photo.notes!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                'Notes: ${photo.notes}',
                style: const TextStyle(fontSize: 14),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _deletePhoto(BumpPhoto photo) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Photo'),
        content: Text('Are you sure you want to delete the Week ${photo.week} photo?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _photos.remove(photo);
              });
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Photo deleted')),
              );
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
}