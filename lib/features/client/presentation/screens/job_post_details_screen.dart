import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import 'package:artisans_app/core/navigation/app_routes.dart';
import 'package:artisans_app/core/services/platform_service.dart';
import 'package:artisans_app/core/services/storage_service.dart';
import 'package:artisans_app/core/theme/app_colors.dart';
import 'package:artisans_app/core/theme/app_spacing.dart';
import 'package:artisans_app/core/theme/app_typography.dart';
import 'package:artisans_app/core/theme/design_tokens.dart';
import 'package:artisans_app/shared/widgets/app_toast.dart';
import 'package:artisans_app/shared/models/picked_media.dart';
import 'package:artisans_app/shared/widgets/picked_media_image.dart';
import 'package:artisans_app/features/client/presentation/models/client_job_draft.dart';
import 'package:artisans_app/features/client/presentation/models/job_post_wizard_step.dart';
import 'package:artisans_app/features/client/presentation/widgets/job_post_wizard_scaffold.dart';

/// Merged step 3: Title + Description + Photo upload + Adaptive Archetype.
class JobPostDetailsScreen extends StatefulWidget {
  const JobPostDetailsScreen({super.key, this.jobData});

  final Map<String, dynamic>? jobData;

  @override
  State<JobPostDetailsScreen> createState() => _JobPostDetailsScreenState();
}

class _JobPostDetailsScreenState extends State<JobPostDetailsScreen> {
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late ClientJobDraft _draft;
  late String _jobArchetype;
  final ImagePicker _picker = ImagePicker();
  final List<PickedMedia> _localPhotos = <PickedMedia>[];
  final List<String> _uploadedUrls = <String>[];
  bool _isUploadingPhoto = false;
  static const int _maxPhotos = 5;
  static const int _minDescriptionLength = 20;
  final int _maxTitleLength = 80;
  final int _maxDescriptionLength = 2000;

  String _cleanSubject(String raw) {
    if (raw.isEmpty) return 'service';
    String cleaned = raw.trim();
    final patterns = <RegExp>[
      RegExp(r'\s*&\s*Services?$', caseSensitive: false),
      RegExp(r'\s*&\s*Service$', caseSensitive: false),
      RegExp(r'\s*&\s*Maintenance$', caseSensitive: false),
      RegExp(r'\s*&\s*Repairs?$', caseSensitive: false),
      RegExp(r'\s*Repairs?$', caseSensitive: false),
      RegExp(r'\s*Works?$', caseSensitive: false),
      RegExp(r'\s*&\s*Water Systems?$', caseSensitive: false),
      RegExp(r'\s*&\s*Personal Services?$', caseSensitive: false),
      RegExp(r'\s*&\s*Power$', caseSensitive: false),
    ];
    for (final p in patterns) {
      cleaned = cleaned.replaceFirst(p, '').trim();
    }
    return cleaned.isNotEmpty ? cleaned : raw;
  }

  List<String> get _suggestions {
    final String rawTarget = _draft.displaySubcategory.isNotEmpty
        ? _draft.displaySubcategory
        : _draft.displayCategory;
    final String target = _cleanSubject(rawTarget);

    switch (_jobArchetype) {
      case 'diagnostic':
        return <String>[
          'Inspect & diagnose $target issue',
          'Troubleshoot fault / noise in $target',
          'Fault finding & assessment for $target',
          'Check non-working $target',
        ];
      case 'custom_build':
        return <String>[
          'Custom build & fabricate new $target',
          'Design & make bespoke $target',
          'Construct / assemble new $target to spec',
          'Custom $target installation',
        ];
      default: // 'fixed_scope'
        return <String>[
          'Repair / fix $target',
          'Install or replace $target',
          'Routine maintenance & servicing for $target',
          'Standard $target repair',
        ];
    }
  }

  String get _titleHint {
    switch (_jobArchetype) {
      case 'diagnostic':
        return 'e.g. AC running but not cooling, strange knocking noise';
      case 'custom_build':
        return 'e.g. Build 6-seater mahogany dining table & chairs';
      default:
        return 'e.g. Fix leaking kitchen faucet';
    }
  }

  String get _descriptionHint {
    switch (_jobArchetype) {
      case 'diagnostic':
        return 'Describe symptoms: what happens, when did it start, error lights, or unusual sounds/smells?';
      case 'custom_build':
        return 'Describe what you want built: dimensions, materials preferred, reference designs, and site readiness.';
      default:
        return 'What should the artisan do? Include scope, access details, and any deadlines.';
    }
  }

  String get _photoHint {
    switch (_jobArchetype) {
      case 'diagnostic':
        return 'Tip: Photos of the error lights, leaking spot, or equipment nameplate help artisans prepare the right diagnostic tools.';
      case 'custom_build':
        return 'Tip: Include inspiration photos, sketches, or room measurements to get accurate milestone quotes.';
      default:
        return 'Add photos of the item and workspace to help artisans assess the job (optional).';
    }
  }

  @override
  void initState() {
    super.initState();
    _draft = ClientJobDraft.fromMap(widget.jobData);
    _jobArchetype = _draft.jobArchetype;
    _titleController = TextEditingController(text: _draft.title ?? '');
    _descriptionController =
        TextEditingController(text: _draft.description ?? '');
    // Restore already-uploaded URLs from draft
    final existingUrls = _draft.photoUrls;
    if (existingUrls.isNotEmpty) {
      _uploadedUrls.addAll(existingUrls);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  int get _currentTotalPhotos =>
      _localPhotos.length > _uploadedUrls.length
          ? _localPhotos.length
          : _uploadedUrls.length;

  bool get _canContinue =>
      !_isUploadingPhoto &&
      _titleController.text.trim().length >= 3 &&
      _descriptionController.text.trim().length >= _minDescriptionLength;

  int get _descriptionLength => _descriptionController.text.trim().length;

  Future<void> _pickPhoto(ImageSource source) async {
    if (_currentTotalPhotos >= _maxPhotos) {
      AppToast.showInfo(context, 'Maximum $_maxPhotos photos allowed.');
      return;
    }

    final XFile? image = await _picker.pickImage(
      source: source,
      maxWidth: 1200,
      maxHeight: 1200,
      imageQuality: 85,
    );
    if (image == null || !mounted) return;

    final PickedMedia media = await PickedMedia.fromXFile(image);
    setState(() {
      _localPhotos.add(media);
      _isUploadingPhoto = true;
    });

    try {
      final String? url =
          await StorageService.instance.uploadJobPhoto(media);
      if (!mounted) return;
      if (url != null) {
        if (_localPhotos.contains(media)) {
          setState(() {
            _uploadedUrls.add(url);
            _isUploadingPhoto = false;
          });
        } else {
          // Photo was removed while upload was in flight
          setState(() {
            _isUploadingPhoto = false;
          });
        }
      } else {
        setState(() {
          _localPhotos.remove(media);
          _isUploadingPhoto = false;
        });
        if (mounted) {
          AppToast.showError(context, 'Upload failed', fallback: 'Could not upload photo.');
        }
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _localPhotos.remove(media);
        _isUploadingPhoto = false;
      });
      AppToast.showError(context, e, fallback: 'Could not upload photo.');
    }
  }

  void _removePhoto(int index) {
    setState(() {
      if (index < _localPhotos.length) {
        _localPhotos.removeAt(index);
      }
      if (index < _uploadedUrls.length) {
        _uploadedUrls.removeAt(index);
      }
    });
  }

  void _showPhotoSourcePicker() {
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (BuildContext ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              ListTile(
                leading:
                    Icon(PhosphorIcons.images, color: AppColors.primary),
                title: const Text('Choose from Gallery'),
                onTap: () {
                  Navigator.pop(ctx);
                  _pickPhoto(ImageSource.gallery);
                },
              ),
              if (PlatformService.supportsCamera)
                ListTile(
                  leading:
                      Icon(PhosphorIcons.camera, color: AppColors.primary),
                  title: const Text('Take a Photo'),
                  onTap: () {
                    Navigator.pop(ctx);
                    _pickPhoto(ImageSource.camera);
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _continue() {
    _draft.merge(<String, dynamic>{
      'jobArchetype': _jobArchetype,
      'title': _titleController.text.trim(),
      'description': _descriptionController.text.trim(),
      'photoUrls': List<String>.from(_uploadedUrls),
    });
    Navigator.pushNamed(
      context,
      AppRoutes.jobPostLocationSchedule,
      arguments: _draft.toMap(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final int totalPhotos = _currentTotalPhotos;

    return JobPostWizardScaffold(
      step: JobPostWizardStep.details,
      headline: 'Describe your job',
      primaryLabel: 'Next',
      primaryEnabled: _canContinue,
      onPrimary: _continue,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Help artisans understand exactly what you need.',
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.textSecondary,
            ),
          ),

          // ── Engagement Type / Archetype ───────────────────────
          const SizedBox(height: AppSpacing.lg),
          Text('What kind of job is this?', style: AppTypography.labelLarge),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Choose how you want the artisan to handle this engagement.',
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          _ArchetypeCard(
            id: 'fixed_scope',
            title: 'Standard / Known Fix',
            subtitle: 'Clear problem with a known scope. Standard protected booking.',
            icon: PhosphorIcons.wrench,
            isSelected: _jobArchetype == 'fixed_scope',
            onTap: () => setState(() => _jobArchetype = 'fixed_scope'),
          ),
          _ArchetypeCard(
            id: 'diagnostic',
            title: 'Inspection / Diagnostic Visit',
            subtitle: 'Not sure what the cause is? Artisan inspects on site and quotes before work starts.',
            icon: PhosphorIcons.magnifyingGlass,
            isSelected: _jobArchetype == 'diagnostic',
            onTap: () => setState(() => _jobArchetype = 'diagnostic'),
          ),
          _ArchetypeCard(
            id: 'custom_build',
            title: 'Custom Build & Milestone Project',
            subtitle: 'Bespoke carpentry, metal fabrication, or large project with staged payments.',
            icon: PhosphorIcons.hammer,
            isSelected: _jobArchetype == 'custom_build',
            onTap: () => setState(() => _jobArchetype = 'custom_build'),
          ),
          if (_jobArchetype == 'diagnostic') ...[
            const SizedBox(height: AppSpacing.xs),
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: DesignTokens.warmSurface,
                borderRadius: BorderRadius.circular(DesignTokens.radiusSm),
                border: Border.all(color: DesignTokens.warmBorder),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(PhosphorIcons.info, size: 16, color: DesignTokens.primary),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      'Diagnostic Visit: You only pay a GH₵40 protected callout deposit upfront. The artisan diagnoses the issue on site and gives you an itemized quote for materials and repair labor. Work only begins if you approve the quote.',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          // ── Title ─────────────────────────────────────────────
          const SizedBox(height: AppSpacing.lg),
          Text('Job title', style: AppTypography.labelLarge),
          const SizedBox(height: AppSpacing.sm),
          TextField(
            controller: _titleController,
            maxLength: _maxTitleLength,
            style: AppTypography.bodyLarge,
            decoration: InputDecoration(
              hintText: _titleHint,
              filled: true,
              fillColor: AppColors.surfaceContainerLowest,
              border: OutlineInputBorder(
                borderRadius:
                    BorderRadius.circular(AppSpacing.radiusMedium),
              ),
              counterText: '',
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: _suggestions.map((String s) {
              return ActionChip(
                label: Text(s, style: AppTypography.bodySmall),
                onPressed: () {
                  _titleController.text = s;
                  setState(() {});
                },
              );
            }).toList(),
          ),

          // ── Description ───────────────────────────────────────
          const SizedBox(height: AppSpacing.lg),
          Text('Description', style: AppTypography.labelLarge),
          const SizedBox(height: AppSpacing.sm),
          TextField(
            controller: _descriptionController,
            maxLength: _maxDescriptionLength,
            maxLines: 5,
            decoration: InputDecoration(
              hintText: _descriptionHint,
              filled: true,
              fillColor: AppColors.surfaceContainerLowest,
              border: OutlineInputBorder(
                borderRadius:
                    BorderRadius.circular(AppSpacing.radiusMedium),
              ),
              counterText: '',
            ),
            onChanged: (_) => setState(() {}),
          ),
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  _descriptionLength < _minDescriptionLength
                      ? 'Add at least $_minDescriptionLength characters so artisans understand the work.'
                      : 'Description length looks good.',
                  style: AppTypography.bodySmall.copyWith(
                    color: _descriptionLength < _minDescriptionLength
                        ? AppColors.error
                        : AppColors.success,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Text(
                '$_descriptionLength/$_maxDescriptionLength',
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          if (_jobArchetype != 'diagnostic') ...[
            const SizedBox(height: AppSpacing.xs),
            Align(
              alignment: Alignment.centerLeft,
              child: ActionChip(
                avatar: Icon(PhosphorIcons.question, size: 14, color: DesignTokens.primary),
                label: Text(
                  "Not sure of the cause? Switch to Inspection Visit",
                  style: AppTypography.bodySmall.copyWith(color: DesignTokens.primary),
                ),
                backgroundColor: DesignTokens.warmSurface,
                side: const BorderSide(color: DesignTokens.warmBorder),
                onPressed: () => setState(() => _jobArchetype = 'diagnostic'),
              ),
            ),
          ],

          // ── Photos ────────────────────────────────────────────
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              Text('Photos', style: AppTypography.labelLarge),
              const SizedBox(width: AppSpacing.sm),
              Text(
                '($totalPhotos / $_maxPhotos)',
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            _photoHint,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              // Show uploaded photos
              for (int i = 0; i < _localPhotos.length; i++)
                _PhotoThumb(
                  media: _localPhotos[i],
                  onRemove: () => _removePhoto(i),
                ),
              // Add button
              if (totalPhotos < _maxPhotos)
                InkWell(
                  onTap: _isUploadingPhoto ? null : _showPhotoSourcePicker,
                  borderRadius:
                      BorderRadius.circular(AppSpacing.radiusMedium),
                  child: Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      border:
                          Border.all(color: AppColors.outlineVariant),
                      borderRadius:
                          BorderRadius.circular(AppSpacing.radiusMedium),
                    ),
                    child: _isUploadingPhoto
                        ? const Padding(
                            padding: EdgeInsets.all(24),
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Icon(
                            PhosphorIcons.cameraPlus,
                            color: AppColors.textSecondary,
                          ),
                  ),
                ),
            ],
          ),

          // ── Tips ──────────────────────────────────────────────
          const SizedBox(height: AppSpacing.lg),
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(PhosphorIcons.lightbulb,
                        color: AppColors.primary, size: 18),
                    const SizedBox(width: AppSpacing.sm),
                    Text('Tips for a great job post',
                        style: AppTypography.labelMedium),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                _TipItem(
                  icon: PhosphorIcons.checkCircle,
                  color: AppColors.success,
                  text: 'Be specific: "Repair oak dining table leg"',
                ),
                const SizedBox(height: 4),
                _TipItem(
                  icon: PhosphorIcons.xCircle,
                  color: AppColors.error,
                  text: 'Avoid vague: "URGENT HELP NEEDED!!!"',
                ),
                const SizedBox(height: 4),
                _TipItem(
                  icon: PhosphorIcons.camera,
                  color: AppColors.primary,
                  text: 'Photos help artisans give better estimates',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PhotoThumb extends StatelessWidget {
  const _PhotoThumb({required this.media, required this.onRemove});

  final PickedMedia media;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
          child: PickedMediaImage(
            media: media,
            width: 80,
            height: 80,
            fit: BoxFit.cover,
          ),
        ),
        Positioned(
          top: 4,
          right: 4,
          child: GestureDetector(
            onTap: onRemove,
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: const BoxDecoration(
                color: Colors.black54,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.close, size: 14, color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }
}

class _TipItem extends StatelessWidget {
  const _TipItem({
    required this.icon,
    required this.color,
    required this.text,
  });

  final IconData icon;
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: color, size: 16),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            text,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}

class _ArchetypeCard extends StatelessWidget {
  const _ArchetypeCard({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: AppSpacing.sm),
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: isSelected
              ? DesignTokens.warmSurface
              : DesignTokens.surfaceCard,
          borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
          border: Border.all(
            color: isSelected ? DesignTokens.primary : DesignTokens.borderSubtle,
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected
              ? const [
                  BoxShadow(
                    color: DesignTokens.shadowMid,
                    blurRadius: 4,
                    offset: Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: isSelected
                    ? DesignTokens.primaryTint12
                    : AppColors.surfaceContainerLow,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: isSelected ? DesignTokens.primary : AppColors.textSecondary,
                size: 20,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTypography.labelLarge.copyWith(
                      color: isSelected ? DesignTokens.primary : AppColors.textPrimary,
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              Icon(
                PhosphorIcons.checkCircle,
                color: DesignTokens.primary,
                size: 20,
              ),
          ],
        ),
      ),
    );
  }
}
