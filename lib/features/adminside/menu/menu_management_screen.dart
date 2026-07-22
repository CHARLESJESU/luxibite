import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:myfutureapp/core/utils/responsive.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/localization/app_localizations.dart';
import '../../userside/menu/models/food_item.dart';
import '../widgets/admin_drawer.dart';
import 'menu_management_controller.dart';
import 'menu_management_state.dart';

class MenuManagementScreen extends ConsumerStatefulWidget {
  const MenuManagementScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<MenuManagementScreen> createState() =>
      _MenuManagementScreenState();
}

class _MenuManagementScreenState extends ConsumerState<MenuManagementScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  bool _loadedData = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _loadedData) return;
      _loadedData = true;
      ref.read(menuManagementControllerProvider.notifier).loadItems();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(menuManagementControllerProvider);
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context)!;

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: theme.scaffoldBackgroundColor,
      endDrawer: const AdminDrawer(),
      appBar: AppBar(
        backgroundColor: theme.appBarTheme.backgroundColor ?? theme.cardColor,
        elevation: 0,
        title: Text(
          loc.menuManagementTitle,
          style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: AppColors.primary),
            onPressed: () =>
                ref.read(menuManagementControllerProvider.notifier).loadItems(),
          ),
          IconButton(
            icon: Icon(Icons.account_circle,
                color: theme.iconTheme.color?.withOpacity(0.6) ?? AppColors.muted),
            onPressed: () => _scaffoldKey.currentState?.openEndDrawer(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        onPressed: () => _showItemForm(context),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: _buildBody(context, state, loc),
    );
  }

  Widget _buildBody(BuildContext context, MenuManagementState state, AppLocalizations loc) {
    final theme = Theme.of(context);

    if (state.isLoading && state.items == null) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    if (state.errorMessage != null && state.items == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 8.w),
              child: Text(
                state.errorMessage!,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(color: Colors.red),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () =>
                  ref.read(menuManagementControllerProvider.notifier).loadItems(),
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
              child: const Text('Retry', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      );
    }

    if (state.items != null) {
      if (state.items!.isEmpty) {
        return RefreshIndicator(
          onRefresh: () =>
              ref.read(menuManagementControllerProvider.notifier).loadItems(),
          color: AppColors.primary,
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.restaurant_menu_outlined,
                          size: 48, color: AppColors.muted.withOpacity(0.5)),
                      SizedBox(height: 2.h),
                      Text(
                        loc.menuEmptyTitle,
                        style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: 1.h),
                      Text(
                        loc.menuEmptySubtitle,
                        style: theme.textTheme.bodySmall?.copyWith(color: AppColors.muted),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      }
      return RefreshIndicator(
        onRefresh: () =>
            ref.read(menuManagementControllerProvider.notifier).loadItems(),
        color: AppColors.primary,
        child: ListView.builder(
          padding: EdgeInsets.symmetric(vertical: 1.h, horizontal: 4.w).copyWith(bottom: 10.h),
          itemCount: state.items!.length,
          itemBuilder: (context, index) {
            final item = state.items![index];
            return _buildItemCard(context, item)
                .animate()
                .fadeIn(delay: (index * 50).ms);
          },
        ),
      );
    }

    return const SizedBox();
  }

  BoxDecoration _cardDecoration(BuildContext context, {double radius = 12}) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return BoxDecoration(
      color: theme.cardColor,
      borderRadius: BorderRadius.circular(radius),
      border: isDark ? null : Border.all(color: AppColors.borderLight, width: 1),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(isDark ? 0.25 : 0.05),
          blurRadius: 10,
          offset: const Offset(0, 3),
        ),
      ],
    );
  }

  Widget _buildItemCard(BuildContext context, FoodItem item) {
    final theme = Theme.of(context);
    return Container(
      padding: EdgeInsets.all(3.w),
      margin: EdgeInsets.symmetric(vertical: 0.5.h),
      decoration: _cardDecoration(context),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: item.foodImage.isNotEmpty
                ? Image.network(
                    item.foodImage,
                    width: 14.w,
                    height: 14.w,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _placeholderImage(),
                  )
                : _placeholderImage(),
          ),
          SizedBox(width: 3.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.foodName,
                  style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 0.5.h),
                Text(
                  item.foodCategory,
                  style: theme.textTheme.bodySmall?.copyWith(color: AppColors.muted),
                ),
                SizedBox(height: 0.5.h),
                Row(
                  children: [
                    _modeBadge(context, item.modeOfFood),
                    SizedBox(width: 2.w),
                    Text(
                      '₹${item.cost.toStringAsFixed(0)}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                    if (!item.isAvailable) ...[
                      SizedBox(width: 2.w),
                      Text(
                        'Unavailable',
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontSize: 10,
                          color: Colors.red,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.edit_outlined, color: AppColors.primary, size: 20),
            onPressed: () => _showItemForm(context, existing: item),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.red, size: 20),
            onPressed: () => _confirmDelete(context, item),
          ),
        ],
      ),
    );
  }

  Widget _placeholderImage() {
    return Container(
      width: 14.w,
      height: 14.w,
      color: AppColors.borderLight,
      child: const Icon(Icons.fastfood_outlined, color: AppColors.muted),
    );
  }

  Widget _modeBadge(BuildContext context, String mode) {
    final theme = Theme.of(context);
    final isVeg = mode.toLowerCase() == 'veg';
    final color = isVeg ? Colors.green : Colors.red;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color, width: 1),
      ),
      child: Text(
        isVeg ? 'Veg' : 'Non-Veg',
        style: theme.textTheme.bodySmall?.copyWith(
          fontSize: 9,
          color: color,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  void _showItemForm(BuildContext context, {FoodItem? existing}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _FoodItemFormModal(existing: existing),
    );
  }

  void _confirmDelete(BuildContext context, FoodItem item) {
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (dialogContext) => _DeleteConfirmDialog(
        theme: theme,
        loc: loc,
        item: item,
      ),
    );
  }
}

class _DeleteConfirmDialog extends ConsumerStatefulWidget {
  final ThemeData theme;
  final AppLocalizations loc;
  final FoodItem item;

  const _DeleteConfirmDialog({
    required this.theme,
    required this.loc,
    required this.item,
  });

  @override
  ConsumerState<_DeleteConfirmDialog> createState() => _DeleteConfirmDialogState();
}

class _DeleteConfirmDialogState extends ConsumerState<_DeleteConfirmDialog> {
  bool _deleting = false;

  @override
  Widget build(BuildContext context) {
    final theme = widget.theme;
    final loc = widget.loc;
    return AlertDialog(
      backgroundColor: theme.cardColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(
        loc.menuDeleteItemTitle,
        style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
      ),
      content: Text(
        loc.menuDeleteItemMessage,
        style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.muted),
      ),
      actions: [
        TextButton(
          onPressed: _deleting ? null : () => Navigator.pop(context),
          child: Text(
            loc.menuCancel,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: AppColors.muted,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        TextButton(
          onPressed: _deleting
              ? null
              : () async {
                  setState(() => _deleting = true);
                  final success = await ref
                      .read(menuManagementControllerProvider.notifier)
                      .deleteItem(widget.item.foodCode);
                  if (!mounted) return;
                  setState(() => _deleting = false);
                  if (success && context.mounted) {
                    Navigator.pop(context);
                  }
                },
          child: _deleting
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.red),
                )
              : Text(
                  loc.menuDelete,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                ),
        ),
      ],
    );
  }
}

class _FoodItemFormModal extends ConsumerStatefulWidget {
  final FoodItem? existing;

  const _FoodItemFormModal({this.existing});

  @override
  ConsumerState<_FoodItemFormModal> createState() => _FoodItemFormModalState();
}

class _FoodItemFormModalState extends ConsumerState<_FoodItemFormModal> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _categoryController;
  late TextEditingController _costController;
  late TextEditingController _imageController;
  late TextEditingController _descriptionController;
  bool _isVeg = true;
  bool _isAvailable = true;
  bool _saving = false;
  bool _generating = false;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _nameController = TextEditingController(text: existing?.foodName ?? '');
    _categoryController = TextEditingController(text: existing?.foodCategory ?? '');
    _costController = TextEditingController(
        text: existing != null ? existing.cost.toStringAsFixed(0) : '');
    _imageController = TextEditingController(text: existing?.foodImage ?? '');
    _descriptionController = TextEditingController(text: existing?.foodDescription ?? '');
    _isVeg = existing == null || existing.modeOfFood.toLowerCase() == 'veg';
    _isAvailable = existing?.isAvailable ?? true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _categoryController.dispose();
    _costController.dispose();
    _imageController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context)!;
    final isDark = theme.brightness == Brightness.dark;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        constraints: BoxConstraints(maxHeight: 90.h),
        decoration: BoxDecoration(
          color: theme.scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Container(
                margin: EdgeInsets.symmetric(vertical: 1.5.h),
                width: 10.w,
                height: 5,
                decoration: BoxDecoration(
                  color: isDark ? Colors.white.withOpacity(0.2) : AppColors.borderLight,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(6.w),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _isEditing ? loc.menuEditItem : loc.menuAddItem,
                        style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: 2.h),
                      _buildTextField(context, _nameController, loc.menuFoodName),
                      SizedBox(height: 2.h),
                      _buildTextField(context, _categoryController, loc.menuFoodCategory),
                      SizedBox(height: 2.h),
                      _buildTextField(
                        context,
                        _costController,
                        loc.menuCost,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      ),
                      SizedBox(height: 2.h),
                      _buildTextField(context, _imageController, loc.menuImageUrl,
                          required: false),
                      SizedBox(height: 2.h),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            loc.menuDescription,
                            style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          TextButton.icon(
                            onPressed: _generating ? null : _generateDescription,
                            icon: _generating
                                ? const SizedBox(
                                    width: 14,
                                    height: 14,
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  )
                                : const Icon(Icons.auto_awesome, size: 16, color: AppColors.primary),
                            label: Text(
                              loc.menuGenerateWithAi,
                              style: theme.textTheme.bodySmall?.copyWith(color: AppColors.primary),
                            ),
                          ),
                        ],
                      ),
                      TextFormField(
                        controller: _descriptionController,
                        maxLines: 4,
                        style: theme.textTheme.bodyMedium,
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: theme.cardColor,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: AppColors.borderLight),
                          ),
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Row(
                        children: [
                          Text(
                            'Veg',
                            style: theme.textTheme.bodyMedium,
                          ),
                          Switch(
                            value: !_isVeg,
                            activeColor: Colors.red,
                            inactiveThumbColor: Colors.green,
                            onChanged: (v) => setState(() => _isVeg = !v),
                          ),
                          Text(
                            'Non-Veg',
                            style: theme.textTheme.bodyMedium,
                          ),
                        ],
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            loc.menuIsAvailable,
                            style: theme.textTheme.bodyMedium,
                          ),
                          Switch(
                            value: _isAvailable,
                            activeColor: AppColors.primary,
                            onChanged: (v) => setState(() => _isAvailable = v),
                          ),
                        ],
                      ),
                      SizedBox(height: 2.h),
                      SizedBox(
                        width: double.infinity,
                        height: 6.h,
                        child: ElevatedButton(
                          onPressed: _saving ? null : _save,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: _saving
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : Text(
                                  loc.menuSave,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                        ),
                      ),
                      SizedBox(height: 2.h),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(
    BuildContext context,
    TextEditingController controller,
    String label, {
    TextInputType? keyboardType,
    bool required = true,
  }) {
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context)!;
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      style: theme.textTheme.bodyMedium,
      validator: required
          ? (value) => (value == null || value.trim().isEmpty) ? loc.menuFieldRequired : null
          : null,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: theme.cardColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.borderLight),
        ),
      ),
    );
  }

  Future<void> _generateDescription() async {
    if (_nameController.text.trim().isEmpty || _categoryController.text.trim().isEmpty) {
      return;
    }
    setState(() => _generating = true);
    final result = await ref.read(menuManagementControllerProvider.notifier).generateDescription(
          foodname: _nameController.text.trim(),
          foodcategory: _categoryController.text.trim(),
          modeoffood: _isVeg ? 'Veg' : 'Non-Veg',
        );
    if (!mounted) return;
    setState(() => _generating = false);
    if (result != null) {
      _descriptionController.text = result;
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final cost = double.tryParse(_costController.text.trim()) ?? 0;
    final controller = ref.read(menuManagementControllerProvider.notifier);
    bool success;
    if (_isEditing) {
      success = await controller.editItem(
        foodCode: widget.existing!.foodCode,
        foodname: _nameController.text.trim(),
        cost: cost,
        foodimage: _imageController.text.trim(),
        modeoffood: _isVeg ? 'Veg' : 'Non-Veg',
        foodcategory: _categoryController.text.trim(),
        fooddescription: _descriptionController.text.trim(),
        isAvailable: _isAvailable,
      );
    } else {
      success = await controller.addItem(
        foodname: _nameController.text.trim(),
        cost: cost,
        foodimage: _imageController.text.trim(),
        modeoffood: _isVeg ? 'Veg' : 'Non-Veg',
        foodcategory: _categoryController.text.trim(),
        fooddescription: _descriptionController.text.trim(),
        isAvailable: _isAvailable,
      );
    }
    if (!mounted) return;
    setState(() => _saving = false);
    if (success && context.mounted) {
      Navigator.pop(context);
    }
  }
}
