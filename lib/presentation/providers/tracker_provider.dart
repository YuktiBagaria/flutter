class TrackerProvider extends ChangeNotifier {
  final TrackerRepository _repository;
  List<FeedingModel> _todayFeedings = [];
  List<SleepModel> _todaySleeps = [];
  bool _isLoading = false;
  String? _error;

  TrackerProvider({TrackerRepository? repository}) 
    : _repository = repository ?? TrackerRepository();

  // Getters
  List<FeedingModel> get todayFeedings => _todayFeedings;
  List<SleepModel> get todaySleeps => _todaySleeps;
  bool get isLoading => _isLoading;
  String? get error => _error;

  double? get todayTotalAmount {
    return _todayFeedings
        .where((f) => f.amount != null)
        .fold<double>(0, (sum, feed) => sum + (feed.amount ?? 0));
  }

  Future<void> refresh() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final userId = FirebaseAuth.instance.currentUser?.uid;
      if (userId == null) throw AppException('User not authenticated');

      // Get today's data (UTC midnight)
      final now = DateTime.now();
      final startOfDay = DateTime.utc(now.year, now.month, now.day);

      _todayFeedings = await _repository.getFeedings(
        userId: userId,
        startDate: startOfDay,
      );

      _todaySleeps = await _repository.getSleeps(
        userId: userId,
        startDate: startOfDay,
      );

      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addFeeding(FeedingModel feeding) async {
    try {
      await _repository.addFeeding(feeding);
      _todayFeedings = [..._todayFeedings, feeding];
      notifyListeners();

      // Schedule next feeding reminder
      await NotificationService().scheduleNextFeedingReminder(
        feeding.timestamp.add(const Duration(hours: 3))
      );
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }
}