import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../widgets/map_view.dart';

/// Displays the full details of a single field report and lets a volunteer
/// accept (claim) it.  A Google Map with a red marker is shown at the top so
/// the volunteer can immediately see where the report was made.
///
/// Fix #5: The accept button now actually writes `status = 'in-progress'`
/// to Firestore instead of being a mocked print statement.
class TaskDetailScreen extends StatefulWidget {
  final Map<String, dynamic> taskData;
  final String taskId;

  const TaskDetailScreen({
    Key? key,
    required this.taskData,
    required this.taskId,
  }) : super(key: key);

  @override
  State<TaskDetailScreen> createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends State<TaskDetailScreen> {
  bool _isAccepting = false;

  // ── helpers ────────────────────────────────────────────────────────────────

  /// Tries to parse lat/lng from the Firestore map. Returns null when missing.
  (double lat, double lng)? _parseLocation() {
    final loc = widget.taskData['location'];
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

  /// Writes `status = 'in-progress'` to the Firestore `needs` collection,
  /// then pops back to the volunteer dashboard.
  Future<void> _acceptTask() async {
    setState(() => _isAccepting = true);

    try {
      await FirebaseFirestore.instance
          .collection('needs')
          .doc(widget.taskId)
          .update({'status': 'in-progress'});

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Task accepted! Status updated to In-Progress.'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to accept task: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _isAccepting = false);
    }
  }

  // ── build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final location = _parseLocation();
    final urgency = (widget.taskData['urgency'] as num?)?.toInt() ?? 0;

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
              widget.taskData['category'] ?? 'Unknown',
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
                  'Status: ${widget.taskData['status'] ?? 'unknown'}',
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
                icon: _isAccepting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.check_circle_outline),
                label: Text(
                  _isAccepting ? 'Accepting...' : 'Accept Task',
                  style: const TextStyle(fontSize: 18),
                ),
                onPressed: _isAccepting ? null : _acceptTask,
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
