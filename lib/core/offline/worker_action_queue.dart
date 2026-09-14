import 'dart:async';
import 'dart:convert';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import 'package:artisans_app/core/services/workers_service.dart';

const String _workerActionBoxName = 'pending_worker_actions';

enum WorkerActionType {
  startJob,
  markOnTheWay,
  markArrived,
  cancelJob,
  toggleAvailability,
}

class PendingWorkerAction {
  PendingWorkerAction({
    required this.id,
    required this.actionType,
    required this.jobId,
    this.payload = const <String, dynamic>{},
    required this.createdAt,
  });

  final String id;
  final WorkerActionType actionType;
  final String jobId;
  final Map<String, dynamic> payload;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'actionType': actionType.name,
        'jobId': jobId,
        'payload': payload,
        'createdAt': createdAt.toIso8601String(),
      };

  static PendingWorkerAction fromJson(Map<String, dynamic> json) =>
      PendingWorkerAction(
        id: json['id'] as String,
        actionType: WorkerActionType.values.byName(json['actionType'] as String),
        jobId: json['jobId'] as String,
        payload: Map<String, dynamic>.from(json['payload'] as Map? ?? const {}),
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}

/// Offline resilience queue for worker state transitions (spotty Ghanaian 3G/4G networks).
class WorkerActionQueue {
  WorkerActionQueue._();
  static final WorkerActionQueue instance = WorkerActionQueue._();

  final WorkersService _workersService = WorkersService();
  final Uuid _uuid = const Uuid();
  Box<String>? _box;
  bool _flushing = false;

  Future<void> init() async {
    if (!Hive.isBoxOpen(_workerActionBoxName)) {
      _box = await Hive.openBox<String>(_workerActionBoxName);
    } else {
      _box = Hive.box<String>(_workerActionBoxName);
    }
    Connectivity().onConnectivityChanged.listen((_) => flush());
    await flush();
  }

  Future<String> enqueue({
    required WorkerActionType actionType,
    required String jobId,
    Map<String, dynamic> payload = const <String, dynamic>{},
  }) async {
    final String actionId = _uuid.v4();
    final PendingWorkerAction item = PendingWorkerAction(
      id: actionId,
      actionType: actionType,
      jobId: jobId,
      payload: payload,
      createdAt: DateTime.now(),
    );

    await _box?.put(actionId, jsonEncode(item.toJson()));
    unawaited(flush());
    return actionId;
  }

  Future<void> flush() async {
    if (_flushing || _box == null || _box!.isEmpty) return;
    _flushing = true;

    try {
      final List<String> keys = _box!.keys.cast<String>().toList();
      for (final String storageKey in keys) {
        final String? raw = _box!.get(storageKey);
        if (raw == null) continue;

        try {
          final PendingWorkerAction item = PendingWorkerAction.fromJson(
            jsonDecode(raw) as Map<String, dynamic>,
          );

          switch (item.actionType) {
            case WorkerActionType.markOnTheWay:
              await _workersService.markOnTheWay(item.jobId);
              break;
            case WorkerActionType.markArrived:
              await _workersService.markArrived(item.jobId);
              break;
            case WorkerActionType.startJob:
              await _workersService.startJob(item.jobId);
              break;
            case WorkerActionType.cancelJob:
              await _workersService.cancelJob(
                item.jobId,
                reason: item.payload['reason'] as String?,
              );
              break;
            case WorkerActionType.toggleAvailability:
              final bool isAvail = item.payload['is_available'] as bool? ?? true;
              await _workersService.toggleAvailability(isAvail);
              break;
          }

          await _box!.delete(storageKey);
        } catch (e) {
          // If server error is conflict / already transitioned, discard stale item
          final String errStr = e.toString().toLowerCase();
          if (errStr.contains('409') || errStr.contains('conflict') || errStr.contains('already')) {
            await _box!.delete(storageKey);
          }
          // Otherwise keep in queue to retry on next connectivity cycle
        }
      }
    } finally {
      _flushing = false;
    }
  }

  int get pendingCount => _box?.length ?? 0;
}
