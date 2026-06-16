import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/task_provider.dart';
import '../providers/ui_provider.dart';
import '../widgets/task_card.dart';
import '../widgets/filter_buttons.dart';
import 'add_task_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<TaskProvider>(context, listen: false).fetchTasks();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final taskProvider = Provider.of<TaskProvider>(context);
    final uiProvider = Provider.of<UiProvider>(context);

    // Apply client-side search and filters
    var filteredTasks = taskProvider.tasks.where((task) {
      // Search query filter
      final matchesSearch = task.title.toLowerCase().contains(uiProvider.searchQuery.toLowerCase()) ||
          (task.description?.toLowerCase().contains(uiProvider.searchQuery.toLowerCase()) ?? false);

      // Status filter
      final matchesStatus = uiProvider.selectedStatus == 'all' || 
          task.status == uiProvider.selectedStatus;

      // Priority filter
      final matchesPriority = uiProvider.selectedPriority == 'all' || 
          task.priority.toLowerCase() == uiProvider.selectedPriority.toLowerCase();

      return matchesSearch && matchesStatus && matchesPriority;
    }).toList();

    // Sorting
    filteredTasks.sort((a, b) {
      if (uiProvider.sortBy == 'date-desc') {
        return b.createdAt.compareTo(a.createdAt);
      } else if (uiProvider.sortBy == 'date-asc') {
        return a.createdAt.compareTo(b.createdAt);
      } else if (uiProvider.sortBy == 'priority-high') {
        final priorityWeight = {'high': 3, 'medium': 2, 'low': 1};
        final weightA = priorityWeight[a.priority.toLowerCase()] ?? 0;
        final weightB = priorityWeight[b.priority.toLowerCase()] ?? 0;
        return weightB.compareTo(weightA);
      } else if (uiProvider.sortBy == 'priority-low') {
        final priorityWeight = {'high': 3, 'medium': 2, 'low': 1};
        final weightA = priorityWeight[a.priority.toLowerCase()] ?? 0;
        final weightB = priorityWeight[b.priority.toLowerCase()] ?? 0;
        return weightA.compareTo(weightB);
      }
      return 0;
    });

    final pendingCount = taskProvider.tasks.where((t) => t.status == 'pending').length;

    return Scaffold(
        appBar: AppBar(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'My Tasks',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
              ),
              if (authProvider.currentUser != null)
                Text(
                  'Hello, ${authProvider.currentUser!.name}',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.person_outline),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ProfileScreen()),
                );
              },
            ),
            IconButton(
              icon: const Icon(Icons.logout),
              onPressed: () {
                _showLogoutConfirmDialog(context, authProvider);
              },
            ),
          ],
        ),
        body: RefreshIndicator(
          onRefresh: () => taskProvider.fetchTasks(),
          child: Column(
            children: [
              // Search & Sorting Header
              Padding(
                padding: const EdgeInsets.fromLTRB(16.0, 8.0, 16.0, 4.0),
                child: Row(
                  children: [
                    // Search Field
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        decoration: InputDecoration(
                          hintText: 'Search tasks...',
                          prefixIcon: const Icon(Icons.search),
                          suffixIcon: _searchController.text.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear),
                                  onPressed: () {
                                    _searchController.clear();
                                    uiProvider.setSearchQuery('');
                                  },
                                )
                              : null,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          contentPadding: const EdgeInsets.symmetric(vertical: 0),
                        ),
                        onChanged: (val) {
                          uiProvider.setSearchQuery(val);
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Sort Menu Button
                    Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey[400]!),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: PopupMenuButton<String>(
                        icon: const Icon(Icons.sort),
                        tooltip: 'Sort tasks',
                        onSelected: (val) {
                          uiProvider.setSortBy(val);
                        },
                        itemBuilder: (ctx) => [
                          const PopupMenuItem(
                            value: 'date-desc',
                            child: Text('Newest First'),
                          ),
                          const PopupMenuItem(
                            value: 'date-asc',
                            child: Text('Oldest First'),
                          ),
                          const PopupMenuItem(
                            value: 'priority-high',
                            child: Text('High Priority First'),
                          ),
                          const PopupMenuItem(
                            value: 'priority-low',
                            child: Text('Low Priority First'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Quick Statistics
              if (taskProvider.tasks.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '$pendingCount tasks remaining',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Colors.amber[800],
                        ),
                      ),
                      Text(
                        'Total: ${taskProvider.tasks.length}',
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),

              // Filter Chips Widget
              const FilterButtons(),

              // Task List
              Expanded(
                child: taskProvider.isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : filteredTasks.isEmpty
                        ? _buildEmptyState(uiProvider)
                        : ListView.builder(
                            physics: const AlwaysScrollableScrollPhysics(),
                            itemCount: filteredTasks.length,
                            itemBuilder: (context, index) {
                              final task = filteredTasks[index];
                              return TaskCard(task: task);
                            },
                          ),
              ),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton(
          backgroundColor: Colors.indigo[600],
          foregroundColor: Colors.white,
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AddTaskScreen()),
            );
          },
          child: const Icon(Icons.add),
        ),
      );
  }

  Widget _buildEmptyState(UiProvider uiProvider) {
    final hasFilters = uiProvider.searchQuery.isNotEmpty ||
        uiProvider.selectedStatus != 'all' ||
        uiProvider.selectedPriority != 'all';

    return Center(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                hasFilters ? Icons.filter_alt_off_outlined : Icons.assignment_outlined,
                size: 72,
                color: Colors.grey[400],
              ),
              const SizedBox(height: 16),
              Text(
                hasFilters ? 'No matching tasks' : 'No tasks yet',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black54,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                hasFilters
                    ? 'Try clearing your search query or changing filters.'
                    : 'Tap the "+" button below to add your first task.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey[600]),
              ),
              if (hasFilters) ...[
                const SizedBox(height: 16),
                OutlinedButton(
                  onPressed: () {
                    _searchController.clear();
                    uiProvider.resetFilters();
                  },
                  child: const Text('Clear Filters'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _showLogoutConfirmDialog(BuildContext context, AuthProvider authProvider) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Log Out'),
        content: const Text('Are you sure you want to log out?'),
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
            onPressed: () {
              Navigator.pop(ctx);
              authProvider.logout();
            },
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }
}
