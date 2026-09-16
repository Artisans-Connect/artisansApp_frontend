import 'package:flutter/widgets.dart';

import 'package:artisans_app/core/location/worker_location_service.dart';
import 'package:artisans_app/core/services/jobs_service.dart';
import 'package:artisans_app/core/services/workers_service.dart';
import 'package:artisans_app/shared/models/worker_job.dart';
import 'package:artisans_app/features/worker/presentation/models/worker_ui_contracts.dart';
import 'package:artisans_app/features/worker/presentation/utils/worker_job_mapper.dart';
import 'package:artisans_app/features/worker/presentation/widgets/worker_bottom_nav.dart';
export 'package:artisans_app/features/worker/presentation/widgets/worker_bottom_nav.dart' show WorkerNavTab;

import 'package:artisans_app/core/services/job_realtime_service.dart';

enum WorkerJobPhase {
  none,
  scheduled,
  accepted,
  onTheWay,
  arrived,
  inProgress,
  terminationRequested,
  pendingApproval,
}

enum WorkerProfilePage { earnings, stats, history }

class WorkerSessionState extends ChangeNotifier {
  final WorkersService _workersService = WorkersService();
  final JobsService _jobsService = JobsService();
  final JobRealtimeService _realtimeService = JobRealtimeService();

  WorkerNavTab currentTab = WorkerNavTab.explore;
  WorkerProfilePage profilePage = WorkerProfilePage.earnings;

  bool isAvailable = false;
  bool isAvailabilityLoading = true;
  int _availabilityChangeVersion = 0;
  List<WorkerJob> activeJobs = [];
  final Set<String> declinedJobIds = <String>{};

  void declineJobId(String id) {
    if (declinedJobIds.add(id)) {
      notifyListeners();
    }
  }

  bool get hasActiveJobs => activeJobs.isNotEmpty;

  WorkerAvailabilityStatus get availabilityStatus => isAvailable
      ? WorkerAvailabilityStatus.online
      : WorkerAvailabilityStatus.offline;

  Future<bool> setAvailable(bool value) async {
    if (isAvailabilityLoading) return false;
    _availabilityChangeVersion++;
    isAvailable = value;
    notifyListeners();
    try {
      await _workersService.toggleAvailability(value);
      if (value) {
        await WorkerLocationService.instance.start();
      } else {
        await WorkerLocationService.instance.stop();
      }
      return true;
    } catch (_) {
      isAvailable = !value;
      notifyListeners();
      return false;
    }
  }

  Future<void> loadAvailability() async {
    final int versionAtStart = _availabilityChangeVersion;
    try {
      final bool savedAvailability = await _workersService.getAvailability();
      if (versionAtStart != _availabilityChangeVersion) return;
      isAvailable = savedAvailability;
      if (savedAvailability) {
        await WorkerLocationService.instance.start();
      } else {
        await WorkerLocationService.instance.stop();
      }
    } catch (_) {
      // Keep the toggle usable if availability could not be refreshed.
    } finally {
      isAvailabilityLoading = false;
      notifyListeners();
    }
  }

  String? pendingCancellationMessage;

  void clearCancellationMessage() {
    pendingCancellationMessage = null;
  }

  Future<void> loadActiveJobs({bool switchToBookings = false}) async {
    try {
      final dynamic data = await _workersService.getActiveJobs();
      if (data == null || data is! List) {
        _realtimeService.unsubscribe();
        activeJobs = [];
        if (currentTab == WorkerNavTab.bookings) {
          currentTab = WorkerNavTab.explore;
        }
        await setAvailable(true);
        notifyListeners();
        return;
      }

      final List<dynamic> jobsData = data;
      
      activeJobs = jobsData.map((e) => workerJobFromApi(e as Map<String, dynamic>)).toList();
      
      if (activeJobs.isEmpty) {
        _realtimeService.unsubscribe();
        if (currentTab == WorkerNavTab.bookings) {
          currentTab = WorkerNavTab.explore;
        }
        await setAvailable(true);
      } else {
        _realtimeService.subscribeToJobs(
          activeJobs.map((j) => j.id).toList(),
          onUpdate: (_) => loadActiveJobs(),
        );
      }

      if (switchToBookings && activeJobs.isNotEmpty) {
        currentTab = WorkerNavTab.bookings;
      }
      
      notifyListeners();
    } catch (_) {
      // Keep shell usable
    }
  }

  @override
  void dispose() {
    _realtimeService.unsubscribe();
    super.dispose();
  }

  void setTab(WorkerNavTab tab) {
    currentTab = tab;
    notifyListeners();
  }

  void setProfilePage(WorkerProfilePage page) {
    profilePage = page;
    notifyListeners();
  }

  void acceptJob(WorkerJob job) {
    activeJobs.add(job);
    currentTab = WorkerNavTab.bookings;
    notifyListeners();
  }

  void acceptJobFromApi(Map<String, dynamic> job) {
    activeJobs.add(workerJobFromApi(job));
    currentTab = WorkerNavTab.bookings;
    notifyListeners();
  }

  void updateActiveJobFromApi(Map<String, dynamic> job) {
    final updated = workerJobFromApi(job);
    final idx = activeJobs.indexWhere((j) => j.id == updated.id);
    if (idx != -1) {
      activeJobs[idx] = updated;
    } else {
      activeJobs.add(updated);
    }
    notifyListeners();
  }

  void markOnTheWay() {
    loadActiveJobs();
  }

  void markArrived() {
    loadActiveJobs();
  }

  void markJobStarted() {
    loadActiveJobs();
  }

  void cancelActiveJob() {
    loadActiveJobs();
  }

  void completeJob() {
    loadActiveJobs();
  }

  void goToExplore() {
    currentTab = WorkerNavTab.explore;
    notifyListeners();
  }

  WorkerJobPhase phaseForStatus(String status) {
    return switch (status) {
      'on_the_way' => WorkerJobPhase.onTheWay,
      'arrived' => WorkerJobPhase.arrived,
      'in_progress' => WorkerJobPhase.inProgress,
      'termination_requested' => WorkerJobPhase.terminationRequested,
      'pending_client_approval' => WorkerJobPhase.pendingApproval,
      'matched' => WorkerJobPhase.accepted,
      'scheduled_confirmed' => WorkerJobPhase.scheduled,
      'completed' => WorkerJobPhase.none,
      'cancelled' => WorkerJobPhase.none,
      _ => WorkerJobPhase.accepted,
    };
  }
}

class WorkerScope extends InheritedNotifier<WorkerSessionState> {
  const WorkerScope({
    super.key,
    required WorkerSessionState super.notifier,
    required super.child,
  });

  static WorkerSessionState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<WorkerScope>();
    assert(scope != null, 'WorkerScope not found');
    return scope!.notifier!;
  }

  static WorkerSessionState read(BuildContext context) {
    final element =
        context.getElementForInheritedWidgetOfExactType<WorkerScope>();
    assert(element != null, 'WorkerScope not found');
    return (element!.widget as WorkerScope).notifier!;
  }
}
