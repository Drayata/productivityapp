import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/database/app_database.dart';
import '../../../../main.dart';

class TimerState {
  final int totalSeconds;
  final int remainingSeconds;
  final bool isRunning;
  final bool isBreak;
  final int currentCycle;
  final int totalCycles;

  TimerState({
    required this.totalSeconds,
    required this.remainingSeconds,
    required this.isRunning,
    required this.isBreak,
    required this.currentCycle,
    required this.totalCycles,
  });

  double get progress => 1 - (remainingSeconds / totalSeconds);

  TimerState copyWith({
    int? totalSeconds,
    int? remainingSeconds,
    bool? isRunning,
    bool? isBreak,
    int? currentCycle,
    int? totalCycles,
  }) {
    return TimerState(
      totalSeconds: totalSeconds ?? this.totalSeconds,
      remainingSeconds: remainingSeconds ?? this.remainingSeconds,
      isRunning: isRunning ?? this.isRunning,
      isBreak: isBreak ?? this.isBreak,
      currentCycle: currentCycle ?? this.currentCycle,
      totalCycles: totalCycles ?? this.totalCycles,
    );
  }
}

final focusTimerProvider =
    StateNotifierProvider<FocusTimerNotifier, TimerState>((ref) {
  return FocusTimerNotifier(ref);
});

class FocusTimerNotifier extends StateNotifier<TimerState> {
  final Ref _ref;
  Timer? _timer;
  DateTime? _sessionStartTime;
  int _focusDuration = AppConstants.defaultFocusDuration;
  int _shortBreak = AppConstants.defaultShortBreak;
  int _longBreak = AppConstants.defaultLongBreak;
  
  FocusTimerNotifier(this._ref)
      : super(TimerState(
          totalSeconds: AppConstants.defaultFocusDuration * 60,
          remainingSeconds: AppConstants.defaultFocusDuration * 60,
          isRunning: false,
          isBreak: false,
          currentCycle: 1,
          totalCycles: AppConstants.defaultCycles,
        )) {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final db = _ref.read(databaseProvider);
    final focusStr = await db.getSetting('focus_duration');
    if (focusStr != null) _focusDuration = int.parse(focusStr);
    
    final shortStr = await db.getSetting('short_break');
    if (shortStr != null) _shortBreak = int.parse(shortStr);
    
    final longStr = await db.getSetting('long_break');
    if (longStr != null) _longBreak = int.parse(longStr);
    
    if (!state.isRunning) {
      _resetToFocus();
    }
  }

  void start() {
    if (state.isRunning) return;
    
    if (!state.isBreak && _sessionStartTime == null) {
      _sessionStartTime = DateTime.now();
    }
    
    state = state.copyWith(isRunning: true);
    _timer = Timer.periodic(const Duration(seconds: 1), _tick);
  }

  void pause() {
    _timer?.cancel();
    state = state.copyWith(isRunning: false);
  }

  void resume() {
    start();
  }

  void stop() async {
    _timer?.cancel();
    
    if (!state.isBreak && _sessionStartTime != null) {
      // Save partial session
      final elapsed = state.totalSeconds - state.remainingSeconds;
      if (elapsed > 60) { // Only save if more than 1 minute
        await _saveSession('cancelled', elapsed);
      }
    }
    
    _resetToFocus();
  }

  void _tick(Timer timer) {
    if (state.remainingSeconds > 0) {
      state = state.copyWith(remainingSeconds: state.remainingSeconds - 1);
    } else {
      _timer?.cancel();
      _handleTimerComplete();
    }
  }

  void _handleTimerComplete() async {
    if (!state.isBreak) {
      // Focus session completed
      await _saveSession('completed', state.totalSeconds);
      
      if (state.currentCycle < state.totalCycles) {
        // Short break
        final breakSecs = _shortBreak * 60;
        state = state.copyWith(
          isBreak: true,
          totalSeconds: breakSecs,
          remainingSeconds: breakSecs,
          isRunning: false,
        );
      } else {
        // Long break
        final breakSecs = _longBreak * 60;
        state = state.copyWith(
          isBreak: true,
          totalSeconds: breakSecs,
          remainingSeconds: breakSecs,
          isRunning: false,
        );
      }
    } else {
      // Break completed, back to focus
      final nextCycle = state.currentCycle >= state.totalCycles ? 1 : state.currentCycle + 1;
      final focusSecs = _focusDuration * 60;
      
      state = state.copyWith(
        isBreak: false,
        currentCycle: nextCycle,
        totalSeconds: focusSecs,
        remainingSeconds: focusSecs,
        isRunning: false,
      );
    }
  }

  Future<void> _saveSession(String status, int seconds) async {
    final db = _ref.read(databaseProvider);
    await db.insertFocusSession(FocusSessionsCompanion.insert(
      focusDuration: drift.Value(_focusDuration),
      shortBreak: drift.Value(_shortBreak),
      longBreak: drift.Value(_longBreak),
      totalCycles: drift.Value(state.totalCycles),
      completedCycles: drift.Value(state.currentCycle),
      totalFocusSeconds: drift.Value(seconds),
      status: drift.Value(status),
      startedAt: drift.Value(_sessionStartTime ?? DateTime.now()),
      completedAt: drift.Value(DateTime.now()),
    ));
    _sessionStartTime = null;
  }

  void _resetToFocus() {
    final focusSecs = _focusDuration * 60;
    state = state.copyWith(
      totalSeconds: focusSecs,
      remainingSeconds: focusSecs,
      isRunning: false,
      isBreak: false,
      currentCycle: 1,
    );
    _sessionStartTime = null;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
