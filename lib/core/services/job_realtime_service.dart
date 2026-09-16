import 'package:supabase_flutter/supabase_flutter.dart';

/// Listens to a single job row via Supabase Realtime (RLS: client owns job).
class JobRealtimeService {
  final Map<String, RealtimeChannel> _channels = {};
  void Function(Map<String, dynamic> job)? _onUpdate;

  void subscribeToJobs(
    List<String> jobIds, {
    required void Function(Map<String, dynamic> job) onUpdate,
  }) {
    unsubscribe();
    _onUpdate = onUpdate;

    for (final jobId in jobIds) {
      final channel = Supabase.instance.client
          .channel('job-$jobId')
          .onPostgresChanges(
            event: PostgresChangeEvent.update,
            schema: 'public',
            table: 'jobs',
            filter: PostgresChangeFilter(
              type: PostgresChangeFilterType.eq,
              column: 'id',
              value: jobId,
            ),
            callback: (payload) {
              final record = payload.newRecord;
              if (record.isNotEmpty) {
                _onUpdate?.call(Map<String, dynamic>.from(record));
              }
            },
          )
          .subscribe();
      _channels[jobId] = channel;
    }
  }

  void subscribeToJob(
    String jobId, {
    required void Function(Map<String, dynamic> job) onUpdate,
  }) {
    subscribeToJobs([jobId], onUpdate: onUpdate);
  }

  void unsubscribe() {
    for (final channel in _channels.values) {
      Supabase.instance.client.removeChannel(channel);
    }
    _channels.clear();
    _onUpdate = null;
  }
}
