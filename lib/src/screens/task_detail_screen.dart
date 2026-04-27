import 'package:flutter/material.dart';
import '../widgets/map_view.dart';

/// Displays the full details of a single field report and lets a volunteer
/// accept (claim) it.  A Google Map with a red marker is shown at the top so
/// the volunteer can immediately see where the report was made.
class TaskDetailScreen extends StatelessWidget {
  final Map<String, dynamic> taskData;
  final String taskId;

  const TaskDetailScreen({
    Key? key,
    required this.taskData,
    required this.taskId,
  }) : super(key: key);

  // ── helpers ────────────────────────────────────────────────────────────────

  /// Tries to parse lat/lng from the Firestore map. Returns null when missing.
  (double lat, double lng)? _parseLocation() {
    final loc = taskData['location'];
    if (loc == null) return null;
    final lat = (loc['lat'] as num?)?.toDouble();
    final lng = (loc['lng'] as num?)?.toDouble();
    if (lat == null || lng == null) return null;
    return (lat, lng);
  }

  Color _urgencyColor(int urgency) {
    if (urgency >= 5) return Colors.red;
    if (urgency >= 3) return Colors.orange;
    return Colors.green;
  }

  // ── build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final location = _parseLocation();
    final urgency = (taskData['urgency'] as num?)?.toInt() ?? 0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Task Details'),
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Map section ─────────────────────────────────────────────────
            if (location != null) ...[
              Text(
                'Incident Location',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              MapView(latitude: location.$1, longitude: location.$2),
              const SizedBox(height: 4),
              Text(
                'Lat ${location.$1.toStringAsFixed(5)}, '
                'Lng ${location.$2.toStringAsFixed(5)}',
                style: const TextStyle(fontSize: 12, color: Colors.black54),
              ),
              const SizedBox(height: 24),
            ] else ...[
              Container(
                height: 120,
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Center(
                  child: Text(
                    'No location data available',
                    style: TextStyle(color: Colors.black45),
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],

            // ── Details section ──────────────────────────────────────────────
            Text(
              taskData['category'] ?? 'Unknown',
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                Icon(Icons.warning_amber_rounded,
                    color: _urgencyColor(urgency)),
                const SizedBox(width: 6),
                Text(
                  'Urgency: $urgency / 5',
                  style: TextStyle(
                    fontSize: 18,
                    color: _urgencyColor(urgency),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            Row(
              children: [
                const Icon(Icons.info_outline, color: Colors.blueAccent),
                const SizedBox(width: 6),
                Text(
                  'Status: ${taskData['status'] ?? 'unknown'}',
                  style: const TextStyle(fontSize: 18),
                ),
              ],
            ),
            const SizedBox(height: 32),

            // ── Accept button ───────────────────────────────────────────────
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.check_circle_outline),
                label: const Text(
                  'Accept Task',
                  style: TextStyle(fontSize: 18),
                ),
                onPressed: () async {
                  // TODO: Update Firestore status to 'in-progress' here.
                  print('Mock accepted task: $taskId');

                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Task Assigned Successfully (Mocked)!'),
                      ),
                    );
                    Navigator.pop(context);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
