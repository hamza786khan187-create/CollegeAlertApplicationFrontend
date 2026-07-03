import 'package:flutter/material.dart';
import '../../models/category_model.dart';
import '../../services/api_service.dart';
import "package:college_alert_application/custom_ widgets/app_theme.dart";
import "package:college_alert_application/custom_ widgets/loading_indicator.dart";
import "package:college_alert_application/custom_ widgets/empty_state.dart";

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  late Future<List<CategoryModel>> _future;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() => setState(() => _future = ApiService.getCategories());

  Future<void> _addOrEditCategory({CategoryModel? existing}) async {
    final controller = TextEditingController(text: existing?.categoryName ?? '');
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text(existing == null ? 'New Category' : 'Edit Category',
            style: const TextStyle(color: AppColors.textPrimary)),
        content: TextField(
          controller: controller,
          autofocus: true,
          style: const TextStyle(color: AppColors.textPrimary),
          decoration: const InputDecoration(hintText: 'e.g. Workshop, Seminar, Sports'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.of(context).pop(controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (result == null || result.isEmpty) return;

    try {
      if (existing == null) {
        await ApiService.createCategory(result);
      } else {
        await ApiService.updateCategory(CategoryModel(categoryId: existing.categoryId, categoryName: result));
      }
      _load();
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  Future<void> _deleteCategory(CategoryModel category) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Delete Category?', style: TextStyle(color: AppColors.textPrimary)),
        content: Text('Remove "${category.categoryName}"?', style: const TextStyle(color: AppColors.textSecondary)),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete', style: TextStyle(color: AppColors.red)),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    try {
      await ApiService.deleteCategory(category.categoryId);
      _load();
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Categories')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _addOrEditCategory(),
        child: const Icon(Icons.add),
      ),
      body: RefreshIndicator(
        color: AppColors.red,
        backgroundColor: AppColors.surface,
        onRefresh: () async => _load(),
        child: FutureBuilder<List<CategoryModel>>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const LoadingIndicator();
            }
            if (snapshot.hasError) {
              return EmptyState(
                icon: Icons.wifi_off,
                title: 'Could not load categories',
                subtitle: snapshot.error.toString(),
                onRetry: _load,
              );
            }
            final categories = snapshot.data ?? [];
            if (categories.isEmpty) {
              return const EmptyState(
                icon: Icons.category_outlined,
                title: 'No categories yet',
                subtitle: 'Tap + to create your first event category.',
              );
            }
            return ListView.builder(
              padding: const EdgeInsets.only(bottom: 90, top: 8),
              itemCount: categories.length,
              itemBuilder: (context, index) {
                final c = categories[index];
                return Card(
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: AppColors.red,
                      child: Icon(Icons.category, color: Colors.white, size: 18),
                    ),
                    title: Text(c.categoryName, style: const TextStyle(color: AppColors.textPrimary)),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: AppColors.textSecondary, size: 20),
                          onPressed: () => _addOrEditCategory(existing: c),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline, color: AppColors.red, size: 20),
                          onPressed: () => _deleteCategory(c),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}