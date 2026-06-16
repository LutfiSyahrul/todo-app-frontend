import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/ui_provider.dart';

class FilterButtons extends StatelessWidget {
  const FilterButtons({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final uiProvider = Provider.of<UiProvider>(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Status Filter Row
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Text(
            'Status',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: Color(0xFF475569),
            ),
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12.0),
          child: Row(
            children: [
              _buildFilterChip(
                context: context,
                label: 'All Tasks',
                isSelected: uiProvider.selectedStatus == 'all',
                onSelected: () => uiProvider.setStatus('all'),
                activeColor: Colors.indigo,
              ),
              _buildFilterChip(
                context: context,
                label: 'Pending',
                isSelected: uiProvider.selectedStatus == 'pending',
                onSelected: () => uiProvider.setStatus('pending'),
                activeColor: Colors.amber[700]!,
              ),
              _buildFilterChip(
                context: context,
                label: 'Completed',
                isSelected: uiProvider.selectedStatus == 'completed',
                onSelected: () => uiProvider.setStatus('completed'),
                activeColor: Colors.green[700]!,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        
        // Priority Filter Row
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Text(
            'Priority',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: Color(0xFF475569),
            ),
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12.0),
          child: Row(
            children: [
              _buildFilterChip(
                context: context,
                label: 'All Priorities',
                isSelected: uiProvider.selectedPriority == 'all',
                onSelected: () => uiProvider.setPriority('all'),
                activeColor: Colors.indigo,
              ),
              _buildFilterChip(
                context: context,
                label: 'Low',
                isSelected: uiProvider.selectedPriority == 'low',
                onSelected: () => uiProvider.setPriority('low'),
                activeColor: Colors.teal[600]!,
              ),
              _buildFilterChip(
                context: context,
                label: 'Medium',
                isSelected: uiProvider.selectedPriority == 'medium',
                onSelected: () => uiProvider.setPriority('medium'),
                activeColor: Colors.orange[700]!,
              ),
              _buildFilterChip(
                context: context,
                label: 'High',
                isSelected: uiProvider.selectedPriority == 'high',
                onSelected: () => uiProvider.setPriority('high'),
                activeColor: Colors.red[700]!,
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _buildFilterChip({
    required BuildContext context,
    required String label,
    required bool isSelected,
    required VoidCallback onSelected,
    required Color activeColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4.0),
      child: FilterChip(
        selected: isSelected,
        label: Text(label),
        labelStyle: TextStyle(
          color: isSelected ? Colors.white : Colors.black87,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
        selectedColor: activeColor,
        checkmarkColor: Colors.white,
        backgroundColor: Colors.grey[200],
        onSelected: (_) => onSelected(),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        side: BorderSide(
          color: isSelected ? Colors.transparent : Colors.grey[300]!,
        ),
      ),
    );
  }
}


