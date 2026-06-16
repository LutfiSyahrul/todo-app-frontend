import 'package:flutter/material.dart';

class UiProvider extends ChangeNotifier {
  String _selectedStatus = 'all'; // 'all', 'pending', 'completed'
  String _selectedPriority = 'all'; // 'all', 'low', 'medium', 'high'
  String _searchQuery = '';
  String _sortBy = 'date-desc'; // 'date-desc', 'date-asc', 'priority-high', 'priority-low'

  String get selectedStatus => _selectedStatus;
  String get selectedPriority => _selectedPriority;
  String get searchQuery => _searchQuery;
  String get sortBy => _sortBy;

  void setStatus(String status) {
    _selectedStatus = status;
    notifyListeners();
  }

  void setPriority(String priority) {
    _selectedPriority = priority;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setSortBy(String sort) {
    _sortBy = sort;
    notifyListeners();
  }

  void resetFilters() {
    _selectedStatus = 'all';
    _selectedPriority = 'all';
    _searchQuery = '';
    _sortBy = 'date-desc';
    notifyListeners();
  }
}
