import 'dart:collection';

import 'package:flutter/material.dart';

import '../models/habit_log_model.dart';
import '../models/habit_model.dart';
import '../repositories/habit_repository.dart';

class HabitProvider extends ChangeNotifier {
  HabitProvider({HabitRepository? repository}) : _repository = repository ?? HabitRepository() {
    loadHabits();
  }

  final HabitRepository _repository;

  bool _isLoading = false;
  bool _isProcessing = false;
  String? _errorMessage;
  List<HabitModel> _habits = <HabitModel>[];
  List<HabitLogModel> _habitLogs = <HabitLogModel>[];

  bool get isLoading => _isLoading;
  bool get isProcessing => _isProcessing;
  String? get errorMessage => _errorMessage;
  UnmodifiableListView<HabitModel> get habits => UnmodifiableListView(_habits);
  UnmodifiableListView<HabitLogModel> get habitLogs => UnmodifiableListView(_habitLogs);

  List<HabitModel> get activeHabits => _habits.where((habit) => !habit.isArchived).toList();

  Set<String> get completedHabitIdsToday {
    final today = DateUtils.dateOnly(DateTime.now());
    return _habitLogs.where((log) => DateUtils.isSameDay(log.completedDate, today)).map((log) => log.habitId).toSet();
  }

  int get totalHabits => activeHabits.length;

  int get completedTodayCount => completedHabitIdsToday.length;

  int get currentStreak {
    if (_habitLogs.isEmpty) {
      return 0;
    }

    final completedDates = _habitLogs.map((log) => DateUtils.dateOnly(log.completedDate)).toSet();
    var cursor = DateUtils.dateOnly(DateTime.now());
    var streak = 0;

    while (completedDates.contains(cursor)) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }

    return streak;
  }

  Future<void> loadHabits() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _repository.getHabits(),
        _repository.getHabitLogs(),
      ]);
      _habits = results[0] as List<HabitModel>;
      _habitLogs = results[1] as List<HabitLogModel>;
      _sortCollections();
    } catch (error) {
      _errorMessage = error.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refresh() async {
    await loadHabits();
  }

  Future<void> addHabit({required String title, String? description, required String icon, required String color, TimeOfDay? reminderTime}) async {
    _setProcessing(true);

    try {
      await _repository.addHabit(
        title: title,
        description: description,
        icon: icon,
        color: color,
        reminderTime: reminderTime == null ? null : _formatTimeOfDay(reminderTime),
      );
      await loadHabits();
    } catch (error) {
      _errorMessage = error.toString();
      notifyListeners();
    } finally {
      _setProcessing(false);
    }
  }

  Future<void> updateHabit(HabitModel habit) async {
    _setProcessing(true);

    try {
      await _repository.updateHabit(habit);
      await loadHabits();
    } catch (error) {
      _errorMessage = error.toString();
      notifyListeners();
    } finally {
      _setProcessing(false);
    }
  }

  Future<void> deleteHabit(String habitId) async {
    _setProcessing(true);

    try {
      await _repository.archiveHabit(habitId);
      _habits.removeWhere((habit) => habit.id == habitId);
      _errorMessage = null;
      notifyListeners();
    } catch (error) {
      _errorMessage = error.toString();
      notifyListeners();
    } finally {
      _setProcessing(false);
    }
  }

  Future<void> archiveHabit(String habitId) => deleteHabit(habitId);

  Future<void> markHabitCompleted(String habitId) async {
    _setProcessing(true);

    try {
      await _repository.markHabitCompleted(habitId: habitId);
      await loadHabits();
    } catch (error) {
      _errorMessage = error.toString();
      notifyListeners();
    } finally {
      _setProcessing(false);
    }
  }

  Future<void> deleteHabitLog(String logId) async {
    _setProcessing(true);

    try {
      await _repository.deleteHabitLog(logId);
      await loadHabits();
    } catch (error) {
      _errorMessage = error.toString();
      notifyListeners();
    } finally {
      _setProcessing(false);
    }
  }

  bool isHabitCompletedToday(String habitId) {
    return completedHabitIdsToday.contains(habitId);
  }

  List<int> weeklyCompletionCounts() {
    final today = DateUtils.dateOnly(DateTime.now());
    return List<int>.generate(7, (index) {
      final date = today.subtract(Duration(days: 6 - index));
      return _habitLogs.where((log) => DateUtils.isSameDay(log.completedDate, date)).length;
    });
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void _setProcessing(bool value) {
    _isProcessing = value;
    notifyListeners();
  }

  void _sortCollections() {
    _habits.sort((left, right) {
      final leftDate = left.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      final rightDate = right.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      return rightDate.compareTo(leftDate);
    });
    _habitLogs.sort((left, right) {
      final leftDate = left.createdAt ?? left.completedDate;
      final rightDate = right.createdAt ?? right.completedDate;
      return rightDate.compareTo(leftDate);
    });
  }

  String _formatTimeOfDay(TimeOfDay timeOfDay) {
    return '${timeOfDay.hour.toString().padLeft(2, '0')}:${timeOfDay.minute.toString().padLeft(2, '0')}';
  }
}