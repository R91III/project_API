import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../domain/entities/category.dart';
import '../controllers/category_controller.dart';

class CategoriesPage extends GetView<CategoryController> {
  const CategoriesPage({super.key});

  Future<void> _showCategoryForm(
    BuildContext context, {
    Category? category,
  }) async {
    controller.actionError.value = '';

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) =>
          _CategoryFormDialog(category: category, controller: controller),
    );
  }

  Future<void> _confirmDelete(BuildContext context, Category category) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('حذف القسم'),
        content: Text('هل تريد حذف "${category.name}"؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('إلغاء'),
          ),
          FilledButton.tonal(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('حذف'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final succeeded = await controller.deleteCategory(category.id);
      if (!succeeded && controller.actionError.value.isNotEmpty) {
        Get.snackbar('تعذر الحذف', controller.actionError.value);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('الأقسام'),
        actions: [
          IconButton(
            tooltip: 'تسجيل الخروج',
            onPressed: controller.logout,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: Obx(
        () => RefreshIndicator(
          onRefresh: controller.loadCategories,
          child: _buildList(context),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCategoryForm(context),
        icon: const Icon(Icons.add),
        label: const Text('إضافة قسم'),
      ),
    );
  }

  Widget _buildList(BuildContext context) {
    if (controller.isLoading.value && controller.categories.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: const [
          SizedBox(
            height: 420,
            child: Center(child: CircularProgressIndicator()),
          ),
        ],
      );
    }

    if (controller.errorMessage.value.isNotEmpty &&
        controller.categories.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(
            height: 420,
            child: _StateMessage(
              icon: Icons.cloud_off,
              message: controller.errorMessage.value,
              actionLabel: 'إعادة المحاولة',
              onAction: controller.loadCategories,
            ),
          ),
        ],
      );
    }

    if (controller.categories.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(
            height: 420,
            child: _StateMessage(
              icon: Icons.category_outlined,
              message: 'لا توجد أقسام حتى الآن',
              actionLabel: 'إضافة أول قسم',
              onAction: () => _showCategoryForm(context),
            ),
          ),
        ],
      );
    }

    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      itemCount:
          controller.categories.length +
          (controller.errorMessage.value.isNotEmpty ? 1 : 0),
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        if (controller.errorMessage.value.isNotEmpty &&
            index == controller.categories.length) {
          return ListTile(
            leading: const Icon(Icons.warning_amber),
            title: Text(controller.errorMessage.value),
            trailing: IconButton(
              tooltip: 'إعادة المحاولة',
              onPressed: controller.loadCategories,
              icon: const Icon(Icons.refresh),
            ),
          );
        }

        final category = controller.categories[index];
        return Card(
          child: ListTile(
            leading: CircleAvatar(child: Text('${category.id}')),
            title: Text(category.name),
            subtitle: Text('أُنشئ ${_formatDate(category.createdAt)}'),
            trailing: PopupMenuButton<String>(
              tooltip: 'خيارات القسم',
              onSelected: (value) {
                if (value == 'edit') {
                  _showCategoryForm(context, category: category);
                } else if (value == 'delete') {
                  _confirmDelete(context, category);
                }
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'edit', child: Text('تعديل')),
                PopupMenuItem(value: 'delete', child: Text('حذف')),
              ],
            ),
          ),
        );
      },
    );
  }

  String _formatDate(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';
}

class _CategoryFormDialog extends StatefulWidget {
  const _CategoryFormDialog({required this.category, required this.controller});

  final Category? category;
  final CategoryController controller;

  @override
  State<_CategoryFormDialog> createState() => _CategoryFormDialogState();
}

class _CategoryFormDialogState extends State<_CategoryFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _nameController = TextEditingController(
    text: widget.category?.name ?? '',
  );

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final name = _nameController.text.trim();
    final category = widget.category;
    final succeeded = category == null
        ? await widget.controller.createCategory(name)
        : await widget.controller.updateCategory(category.id, name);

    if (succeeded && mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final category = widget.category;

    return AlertDialog(
      title: Text(category == null ? 'إضافة قسم' : 'تعديل القسم'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nameController,
              autofocus: true,
              maxLength: 100,
              decoration: const InputDecoration(labelText: 'اسم القسم'),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'أدخل اسم القسم'
                  : null,
            ),
            Obx(() {
              if (controller.actionError.value.isEmpty) {
                return const SizedBox.shrink();
              }
              return Text(
                controller.actionError.value,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              );
            }),
          ],
        ),
      ),
      actions: [
        Obx(
          () => TextButton(
            onPressed: controller.isSubmitting.value
                ? null
                : () => Navigator.of(context).pop(),
            child: const Text('إلغاء'),
          ),
        ),
        Obx(
          () => FilledButton(
            onPressed: controller.isSubmitting.value ? null : _save,
            child: controller.isSubmitting.value
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('حفظ'),
          ),
        ),
      ],
    );
  }
}

class _StateMessage extends StatelessWidget {
  const _StateMessage({
    required this.icon,
    required this.message,
    required this.actionLabel,
    required this.onAction,
  });

  final IconData icon;
  final String message;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 48, color: Theme.of(context).colorScheme.primary),
          const SizedBox(height: 12),
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          OutlinedButton(onPressed: onAction, child: Text(actionLabel)),
        ],
      ),
    ),
  );
}
