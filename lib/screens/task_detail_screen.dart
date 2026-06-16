import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/task_model.dart';
import '../providers/task_provider.dart';
import 'add_task_screen.dart';

class TaskDetailScreen extends StatefulWidget {
  final TaskModel task;

  const TaskDetailScreen({
    Key? key,
    required this.task,
  }) : super(key: key);

  @override
  State<TaskDetailScreen> createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends State<TaskDetailScreen> {
  Color _getPriorityColor(String priority) {
    switch (priority.toLowerCase()) {
      case 'high':
        return Colors.red;
      case 'medium':
        return Colors.orange;
      case 'low':
      default:
        return Colors.teal;
    }
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'No due date';
    final localDate = date.toLocal();
    final year = localDate.year;
    final month = localDate.month.toString().padLeft(2, '0');
    final day = localDate.day.toString().padLeft(2, '0');
    return '$day-$month-$year';
  }

  @override
  Widget build(BuildContext context) {
    final taskProvider = Provider.of<TaskProvider>(context);
    
    // Find the latest task state from the provider to keep details screen updated
    final taskIndex = taskProvider.tasks.indexWhere((t) => t.id == widget.task.id);
    final currentTask = taskIndex != -1 ? taskProvider.tasks[taskIndex] : widget.task;

    final isCompleted = currentTask.status == 'completed';
    final priorityColor = _getPriorityColor(currentTask.priority);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Task Details', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          // Edit Action Button
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AddTaskScreen(task: currentTask),
                ),
              );
            },
          ),
          // Delete Action Button
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
            onPressed: () => _showDeleteDialog(context, taskProvider, currentTask.id),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status and Priority Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Priority Badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: priorityColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: priorityColor.withOpacity(0.4)),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        currentTask.priority == 'high' 
                            ? Icons.arrow_upward 
                            : currentTask.priority == 'low' 
                                ? Icons.arrow_downward 
                                : Icons.compare_arrows,
                        size: 14,
                        color: priorityColor,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${currentTask.priority.toUpperCase()} PRIORITY',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: priorityColor,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ],
                  ),
                ),
                
                // Status Switch
                Row(
                  children: [
                    Text(
                      isCompleted ? 'Completed' : 'Pending',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: isCompleted ? Colors.green[700] : Colors.amber[800],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Switch(
                      value: isCompleted,
                      activeColor: Colors.green,
                      onChanged: (val) {
                        taskProvider.toggleTask(currentTask.id);
                      },
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Task Title
            Text(
              currentTask.title,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                decoration: isCompleted ? TextDecoration.lineThrough : TextDecoration.none,
                color: isCompleted ? Colors.grey : Colors.black87,
              ),
            ),
            const SizedBox(height: 16),

            // Due Date Information Row
            if (currentTask.dueDate != null) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Icon(Icons.calendar_month, color: Colors.indigo[600], size: 20),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Due Date',
                          style: TextStyle(fontSize: 11, color: Colors.grey),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _formatDate(currentTask.dueDate),
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.indigo[800],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],

            // Task Description Header
            const Text(
              'Description',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.black54,
              ),
            ),
            const SizedBox(height: 8),

            // Task Description Body
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey[200]!),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                (currentTask.description != null && currentTask.description!.isNotEmpty)
                    ? currentTask.description!
                    : 'No description provided for this task.',
                style: TextStyle(
                  fontSize: 15,
                  color: (currentTask.description != null && currentTask.description!.isNotEmpty)
                      ? Colors.black87
                      : Colors.grey[400],
                  height: 1.4,
                ),
              ),
            ),
            const SizedBox(height: 32),

            // Date Logs
            Divider(color: Colors.grey[200]),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Created: ${_formatDate(currentTask.createdAt)}',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
                Text(
                  'Last Updated: ${_formatDate(currentTask.updatedAt)}',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteDialog(BuildContext context, TaskProvider taskProvider, int taskId) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Task'),
        content: const Text('Are you sure you want to delete this task?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              Navigator.pop(ctx); // Dismiss dialog
              try {
                await taskProvider.deleteTask(taskId);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Task deleted successfully')),
                  );
                  Navigator.pop(context); // Pop details screen back to Home
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Failed to delete task: $e')),
                  );
                }
              }
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
