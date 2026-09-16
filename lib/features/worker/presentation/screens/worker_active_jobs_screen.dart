import 'package:flutter/material.dart';
import 'package:artisans_app/shared/models/worker_job.dart';
import 'package:artisans_app/features/worker/presentation/state/worker_session_state.dart';
import 'package:artisans_app/features/worker/presentation/screens/worker_active_pre_start_screen.dart';
import 'package:artisans_app/features/worker/presentation/screens/worker_active_in_progress_screen.dart';
import 'package:artisans_app/features/worker/presentation/screens/worker_termination_request_screen.dart';
import 'package:artisans_app/features/worker/presentation/screens/worker_pending_approval_screen.dart';
import 'package:artisans_app/features/worker/presentation/screens/worker_booking_detail_screen.dart';

class WorkerActiveJobsScreen extends StatelessWidget {
  final List<WorkerJob> jobs;

  const WorkerActiveJobsScreen({
    super.key,
    required this.jobs,
  });

  void _navigateToJob(BuildContext context, WorkerJob job) {
    final session = WorkerScope.read(context);
    final phase = session.phaseForStatus(job.status);
    
    Widget screen;
    switch (phase) {
      case WorkerJobPhase.accepted:
      case WorkerJobPhase.onTheWay:
      case WorkerJobPhase.arrived:
        screen = WorkerActivePreStartScreen(job: job, phase: phase);
        break;
      case WorkerJobPhase.inProgress:
        screen = WorkerActiveInProgressScreen(job: job);
        break;
      case WorkerJobPhase.terminationRequested:
        screen = WorkerTerminationRequestScreen(job: job);
        break;
      case WorkerJobPhase.pendingApproval:
        screen = WorkerPendingApprovalScreen(job: job);
        break;
      case WorkerJobPhase.scheduled:
        screen = WorkerBookingDetailScreen(job: job);
        break;
      default:
        return;
    }

    Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
  }

  Widget _buildSectionHeader(String title, IconData icon, Color color) {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 8, left: 16, right: 16),
      child: Row(
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(width: 8),
          Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildJobCard(BuildContext context, WorkerJob job) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _navigateToJob(context, job),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    job.title ?? 'Service Request',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE0E7FF),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      job.serviceType?.toUpperCase().replaceAll('_', ' ') ?? 'STANDARD',
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF4338CA),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Client: ${job.client?.fullName ?? 'Unknown'}',
                style: const TextStyle(color: Color(0xFF64748B), fontSize: 14),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.info_outline, size: 14, color: Color(0xFF64748B)),
                  const SizedBox(width: 4),
                  Text(
                    'Status: ${job.status.toUpperCase().replaceAll('_', ' ')}',
                    style: const TextStyle(
                      color: Color(0xFF64748B),
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final activeTravel = jobs.where((j) => j.status != 'scheduled_confirmed' && (j.serviceType != 'workshop' || j.status != 'matched')).toList();
    final waitingShop = jobs.where((j) => j.status == 'matched' && j.serviceType == 'workshop').toList();
    final upcoming = jobs.where((j) => j.status == 'scheduled_confirmed').toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      appBar: AppBar(
        title: const Text('Bookings & Schedule'),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF1E293B),
        elevation: 0.5,
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          if (activeTravel.isNotEmpty) ...[
            _buildSectionHeader('Active & In Progress', Icons.run_circle_outlined, const Color(0xFFDC2626)),
            ...activeTravel.map((j) => _buildJobCard(context, j)),
          ],
          if (waitingShop.isNotEmpty) ...[
            _buildSectionHeader('Waiting at Workshop', Icons.storefront, const Color(0xFFD97706)),
            ...waitingShop.map((j) => _buildJobCard(context, j)),
          ],
          if (upcoming.isNotEmpty) ...[
            _buildSectionHeader('Upcoming Later', Icons.calendar_month, const Color(0xFF2563EB)),
            ...upcoming.map((j) => _buildJobCard(context, j)),
          ],
        ],
      ),
    );
  }
}
