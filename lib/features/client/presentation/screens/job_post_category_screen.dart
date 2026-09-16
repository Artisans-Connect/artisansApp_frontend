import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:artisans_app/core/navigation/app_routes.dart';
import 'package:artisans_app/core/theme/app_colors.dart';
import 'package:artisans_app/core/theme/app_spacing.dart';
import 'package:artisans_app/core/theme/app_typography.dart';
import 'package:artisans_app/core/services/categories_service.dart';
import 'package:artisans_app/core/utils/icon_mapper.dart';
import 'package:artisans_app/core/utils/color_mapper.dart';
import 'package:artisans_app/features/client/presentation/models/client_job_draft.dart';
import 'package:artisans_app/features/client/presentation/models/job_post_wizard_step.dart';
import 'package:artisans_app/features/client/presentation/navigation/client_navigation.dart';
import 'package:artisans_app/features/client/presentation/widgets/job_post_wizard_scaffold.dart';

class JobPostCategoryScreen extends StatefulWidget {
  const JobPostCategoryScreen({super.key, this.jobData});

  final Map<String, dynamic>? jobData;

  @override
  State<JobPostCategoryScreen> createState() => _JobPostCategoryScreenState();
}

class _JobPostCategoryScreenState extends State<JobPostCategoryScreen> {
  String? _selectedCategoryId;
  late ClientJobDraft _draft;
  List<dynamic> _categories = [];
  bool _isLoading = true;
  late TextEditingController _searchController;
  final CategoriesService _categoriesService = CategoriesService();

  @override
  void initState() {
    super.initState();
    _draft = ClientJobDraft.fromMap(widget.jobData);
    _selectedCategoryId = _draft.categoryId;
    _searchController = TextEditingController();
    _fetchCategories();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<dynamic> get _filteredCategories {
    final String query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) return _categories;
    return _categories.where((dynamic c) {
      if (c is! Map) return false;
      final String name = (c['name'] ?? '').toString().toLowerCase();
      final String desc = (c['description'] ?? '').toString().toLowerCase();
      return name.contains(query) || desc.contains(query);
    }).toList();
  }

  Future<void> _fetchCategories() async {
    try {
      final data = await _categoriesService.listCategories();
      if (!mounted) return;
      setState(() {
        _categories = data;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });
    }
  }

  Map<String, dynamic>? get _selectedCategory {
    if (_selectedCategoryId == null) return null;
    for (final c in _categories) {
      if (c is Map && c['id'] == _selectedCategoryId) {
        return Map<String, dynamic>.from(c);
      }
    }
    return null;
  }

  void _continue() {
    final Map<String, dynamic>? cat = _selectedCategory;
    if (cat == null) return;
    _draft.merge(<String, dynamic>{
      'categoryId': cat['id'],
      'categorySlug': cat['slug'],
      'categoryName': cat['name'],
      'category': cat['name'],
      if (cat['subcategories'] is List)
        'categorySubcategories': cat['subcategories'],
    });
    Navigator.pushNamed(
      context,
      AppRoutes.jobPostSubcategory,
      arguments: _draft.toMap(),
    );
  }

  Widget _buildCategoryTile(Map<String, dynamic> category) {
    final String id = (category['id'] ?? '').toString();
    final bool isSelected = _selectedCategoryId == id;
    final String name = (category['name'] ?? 'Unknown').toString();
    final Color color = ColorMapper.fromHex(category['color_hex']?.toString());
    final IconData icon = PhosphorIconMapper.fromString(
      category['icon_name']?.toString(),
    );

    return GestureDetector(
      onTap: id.isEmpty ? null : () => setState(() => _selectedCategoryId = id),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(AppSpacing.radiusXLarge),
          border: Border.all(
            color: isSelected ? color : AppColors.borderSubtle,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: AppSpacing.sm),
            Text(
              name,
              style: AppTypography.labelLarge,
              textAlign: TextAlign.center,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
              child: Text(
                category['description'] ?? '',
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<dynamic> visibleCategories = _filteredCategories;

    return JobPostWizardScaffold(
      step: JobPostWizardStep.category,
      headline: 'What service do you need?',
      primaryLabel: 'Continue',
      primaryEnabled: _selectedCategoryId != null,
      onPrimary: _continue,
      showDiscardOnBack: _draft.hasAnyData,
      onDiscard: () => ClientNavigation.popToShell(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Choose a category to match with skilled artisans near you.',
            style: AppTypography.bodyLarge.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: _searchController,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Search services (e.g. plumbing, wiring, mechanic)…',
              prefixIcon: Icon(PhosphorIcons.magnifyingGlass),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: Icon(PhosphorIcons.xCircle),
                      onPressed: () {
                        _searchController.clear();
                        setState(() {});
                      },
                    )
                  : null,
              filled: true,
              fillColor: AppColors.surfaceContainerLowest,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppSpacing.radiusLarge),
                borderSide: const BorderSide(color: AppColors.outlineVariant),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          if (_isLoading)
            const Center(child: CircularProgressIndicator())
          else if (visibleCategories.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: AppColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(AppSpacing.radiusLarge),
                border: Border.all(color: AppColors.borderSubtle),
              ),
              child: Column(
                children: [
                  Icon(PhosphorIcons.magnifyingGlass,
                      size: 32, color: AppColors.textSecondary),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'No category matching "${_searchController.text.trim()}"',
                    style: AppTypography.labelLarge,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Try another keyword or clear search to browse all categories.',
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  OutlinedButton(
                    onPressed: () {
                      _searchController.clear();
                      setState(() {});
                    },
                    child: const Text('Clear search'),
                  ),
                ],
              ),
            )
          else
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: AppSpacing.md,
                mainAxisSpacing: AppSpacing.md,
                childAspectRatio: 0.9,
              ),
              itemCount: visibleCategories.length,
              itemBuilder: (BuildContext context, int index) {
                final Map<String, dynamic> category =
                    Map<String, dynamic>.from(visibleCategories[index] as Map);
                return _buildCategoryTile(category);
              },
            ),
        ],
      ),
    );
  }
}
