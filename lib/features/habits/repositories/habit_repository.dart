import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/servies/supabase_service.dart';
import '../models/habit_log_model.dart';
import '../models/habit_model.dart';

class HabitRepository {
  HabitRepository({SupabaseClient? client}) : _client = client;

  final SupabaseClient? _client;

  SupabaseClient get _supabaseClient => _client ?? SupabaseService.client;

  Future<String> _requireUserId() async {
    final user = _supabaseClient.auth.currentUser;
    if (user == null) {
      throw StateError('User is not signed in.');
    }
    return user.id;
  }

  Future<List<HabitModel>> getHabits() async {
    final user = _supabaseClient.auth.currentUser;
    if (user == null) {
      return <HabitModel>[];
    }

    final data = await _supabaseClient.from('habits').select().eq('user_id', user.id).eq('is_archived', false).order('created_at', ascending: false);
    return (data as List<dynamic>).cast<Map<String, dynamic>>().map(HabitModel.fromJson).toList();
  }

  Future<HabitModel> addHabit({
    required String title,
    String? description,
    required String icon,
    required String color,
    String? reminderTime,
  }) async {
    final userId = await _requireUserId();
    final response = await _supabaseClient
        .from('habits')
        .insert({
          'user_id': userId,
          'title': title,
          'description': description,
          'icon': icon,
          'color': color,
          'reminder_time': reminderTime,
          'is_archived': false,
        })
        .select()
        .single();
    return HabitModel.fromJson(response as Map<String, dynamic>);
  }

  Future<HabitModel> updateHabit(HabitModel habit) async {
    final response = await _supabaseClient
        .from('habits')
        .update({
          'title': habit.title,
          'description': habit.description,
          'icon': habit.icon,
          'color': habit.color,
          'reminder_time': habit.reminderTime,
          'is_archived': habit.isArchived,
        })
        .eq('id', habit.id)
        .select()
        .single();
    return HabitModel.fromJson(response as Map<String, dynamic>);
  }

  Future<void> archiveHabit(String habitId) async {
    await _supabaseClient.from('habits').update({'is_archived': true}).eq('id', habitId);
  }

  Future<void> deleteHabitLog(String logId) async {
    await _supabaseClient.from('habit_logs').delete().eq('id', logId);
  }

  Future<HabitLogModel> markHabitCompleted({required String habitId, DateTime? completedDate}) async {
    final dateOnly = DateUtils.dateOnly(completedDate ?? DateTime.now());
    final formattedDate = dateOnly.toIso8601String().split('T').first;

    final existing = await _supabaseClient.from('habit_logs').select().eq('habit_id', habitId).eq('completed_date', formattedDate).maybeSingle();
    if (existing != null) {
      return HabitLogModel.fromJson(existing as Map<String, dynamic>);
    }

    final response = await _supabaseClient
        .from('habit_logs')
        .insert({
          'habit_id': habitId,
          'completed_date': formattedDate,
        })
        .select()
        .single();
    return HabitLogModel.fromJson(response as Map<String, dynamic>);
  }

  Future<List<HabitLogModel>> getHabitLogs({String? habitId}) async {
    if (habitId != null) {
      final data = await _supabaseClient.from('habit_logs').select().eq('habit_id', habitId).order('completed_date', ascending: false).order('created_at', ascending: false);
      return (data as List<dynamic>).cast<Map<String, dynamic>>().map(HabitLogModel.fromJson).toList();
    }

    final habits = await _supabaseClient.from('habits').select('id');
    final habitIds = (habits as List<dynamic>).cast<Map<String, dynamic>>().map((row) => row['id'].toString()).toList();

    if (habitIds.isEmpty) {
      return <HabitLogModel>[];
    }

    final data = await _supabaseClient.from('habit_logs').select().inFilter('habit_id', habitIds).order('completed_date', ascending: false).order('created_at', ascending: false);
    return (data as List<dynamic>).cast<Map<String, dynamic>>().map(HabitLogModel.fromJson).toList();
  }
}