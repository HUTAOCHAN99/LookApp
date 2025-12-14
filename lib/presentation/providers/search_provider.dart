import 'package:flutter/foundation.dart';

class SearchProvider with ChangeNotifier {
  String _query = '';
  bool _isSearching = false;

  String get query => _query;
  bool get isSearching => _isSearching;

  void setQuery(String newQuery) {
    _query = newQuery.trim();
    _isSearching = _query.isNotEmpty;
    notifyListeners();
  }

  void clearQuery() {
    _query = '';
    _isSearching = false;
    notifyListeners();
  }

  bool hasQuery() => _query.isNotEmpty;
}