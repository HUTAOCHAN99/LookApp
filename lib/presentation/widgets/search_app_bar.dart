import 'package:flutter/material.dart';
import 'package:lookapp/presentation/widgets/hidden_folders_dialog.dart';
import 'package:provider/provider.dart';
import '../providers/search_provider.dart';
import '../../themes/app_theme.dart';

class SearchAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final String hintText;
  final VoidCallback? onLogout;

  const SearchAppBar({
    super.key,
    required this.title,
    required this.hintText,
    this.onLogout,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final searchProvider = Provider.of<SearchProvider>(context);

    return AppBar(
      title: searchProvider.isSearching
          ? TextField(
              autofocus: true,
              decoration: InputDecoration(
                hintText: hintText,
                border: InputBorder.none,
                hintStyle: const TextStyle(color: Colors.white70),
              ),
              style: const TextStyle(color: Colors.white),
              onChanged: searchProvider.setQuery,
            )
          : Text(title),
      backgroundColor: AppTheme.primaryColor,
      actions: _buildActions(context, searchProvider),
    );
  }

  List<Widget> _buildActions(BuildContext context, SearchProvider searchProvider) {
    final actions = <Widget>[];

    if (searchProvider.isSearching) {
      actions.addAll([
        IconButton(
          icon: const Icon(Icons.clear),
          onPressed: searchProvider.clearQuery,
        ),
      ]);
    } else {
      actions.addAll([
        IconButton(
          icon: const Icon(Icons.search),
          onPressed: () => searchProvider.setQuery(' '),
        ),
        IconButton(
          icon: const Icon(Icons.visibility_off),
          tooltip: 'Folder Tersembunyi',
          onPressed: () => _showHiddenFoldersDialog(context),
        ),
        if (onLogout != null) ...[
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: onLogout,
          ),
        ],
      ]);
    }

    return actions;
  }

  void _showHiddenFoldersDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => const HiddenFoldersDialog(),
    );
  }
}