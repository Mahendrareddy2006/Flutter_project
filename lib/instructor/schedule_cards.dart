import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ScheduleCards extends StatefulWidget {
  const ScheduleCards({super.key});

  @override
  State<ScheduleCards> createState() => _ScheduleCardsState();
}

class _ScheduleCardsState extends State<ScheduleCards> {
  List<Map<String, dynamic>> _scheduleData = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadSchedule();
  }

  Future<void> _loadSchedule() async {
    setState(() {
      _isLoading = true;
    });
    final response = await Supabase.instance.client
        .from('schedule')
        .select()
        .order('created_at', ascending: true);

    _scheduleData = (response as List<dynamic>)
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();

    setState(() {
      _isLoading = false;
    });
  }

  Color _mapColor(String colorName) {
    switch (colorName.toLowerCase()) {
      case "green":
        return Colors.green;
      case "orange":
        return Colors.orange;
      case "blue":
        return Colors.blue;
      case "red":
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Future<void> _editItem(int index) async {
    final item = _scheduleData[index];
    final typeController = TextEditingController(text: item['type']?.toString() ?? '');
    final titleController = TextEditingController(text: item['title']?.toString() ?? '');
    final timeController = TextEditingController(text: item['time']?.toString() ?? '');
    final hallController = TextEditingController(text: item['hall']?.toString() ?? '');
    final colorController = TextEditingController(text: item['color']?.toString() ?? '');

    bool isSaving = false;

    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text("Edit Schedule Item"),
          content: SingleChildScrollView(
            child: Column(
              children: [
                TextField(
                  controller: typeController,
                  decoration: const InputDecoration(labelText: "Type"),
                ),
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(labelText: "Title"),
                ),
                TextField(
                  controller: timeController,
                  decoration: const InputDecoration(labelText: "Time"),
                ),
                TextField(
                  controller: hallController,
                  decoration: const InputDecoration(labelText: "Hall"),
                ),
                TextField(
                  controller: colorController,
                  decoration: const InputDecoration(labelText: "Color"),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: isSaving ? null : () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: isSaving
                  ? null
                  : () async {
                      setDialogState(() {
                        isSaving = true;
                      });

                      final updated = {
                        'type': typeController.text.trim(),
                        'title': titleController.text.trim(),
                        'time': timeController.text.trim(),
                        'hall': hallController.text.trim(),
                        'color': colorController.text.trim(),
                      };

                      try {
                        final id = item['id'];
                        final response = await Supabase.instance.client
                            .from('schedule')
                            .update(updated)
                            .eq('id', id);

                        if (response.error == null) {
                          // Update local list and refresh UI
                          setState(() {
                            _scheduleData[index] = {...item, ...updated};
                          });
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Updated successfully')));
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Update failed: ${response.error!.message}')),
                          );
                          setDialogState(() {
                            isSaving = false;
                          });
                        }
                      } catch (e) {
                        ScaffoldMessenger.of(context)
                            .showSnackBar(SnackBar(content: Text('Error: $e')));
                        setDialogState(() {
                          isSaving = false;
                        });
                      }
                    },
              child: isSaving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text("Save"),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _deleteItem(int index) async {
    final item = _scheduleData[index];
    final id = item['id'];

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Delete'),
        content: Text('Are you sure you want to delete "${item['title']}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        final response = await Supabase.instance.client
            .from('schedule')
            .delete()
            .eq('id', id);

        if (response.error == null) {
          setState(() {
            _scheduleData.removeAt(index);
          });
          ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Deleted successfully')));
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Deletion failed: ${response.error!.message}')),
          );
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error deleting item: $e')));
      }
    }
  }

  Widget _buildScheduleCard(
      String type, String title, String time, String hall, Color dotColor, int index) {
    return Container(
            width: 210,
            // Prevent vertical overflow by capping card height to the list height minus padding
            constraints: const BoxConstraints(maxHeight: 152),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: const Color(0xFF6C63FF), width: 2),
              borderRadius: BorderRadius.circular(16),
            ),
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(type.toUpperCase(),
                      style: const TextStyle(
                          color: Color(0xFF6C63FF),
                          fontWeight: FontWeight.bold,
                          fontSize: 12)),
                  const Spacer(),
                  Icon(Icons.circle, color: dotColor, size: 12),
                  // Three dots menu button
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.more_vert, size: 20),
                    onSelected: (value) async {
                      if (value == 'edit') {
                        await _editItem(index);
                      } else if (value == 'delete') {
                        await _deleteItem(index);
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(value: 'edit', child: Text('Edit')),
                      const PopupMenuItem(value: 'delete', child: Text('Delete')),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                title,
                style: const TextStyle(
                    fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black),
              ),
              const SizedBox(height: 8),
              Text(
                time,
                style: const TextStyle(color: Colors.black87, fontSize: 14),
              ),
              const SizedBox(height: 8),
              Text(
                hall,
                style: const TextStyle(color: Colors.black54, fontSize: 12),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_scheduleData.isEmpty) {
      return const Center(
          child: Text("No schedule available", style: TextStyle(color: Colors.black)));
    }

    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: SizedBox(
        height: 210,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.all(16),
          itemCount: _scheduleData.length,
          separatorBuilder: (_, __) => const SizedBox(width: 12),
          itemBuilder: (context, index) {
            final item = _scheduleData[index];
            return _buildScheduleCard(
              item['type']?.toString() ?? "N/A",
              item['title']?.toString() ?? "N/A",
              item['time']?.toString() ?? "N/A",
              item['hall']?.toString() ?? "N/A",
              _mapColor(item['color']?.toString() ?? "grey"),
              index,
            );
          },
        ),
      ),
    );
  }
}
