import 'dart:async';

import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:uuid/uuid.dart';

import 'package:artisans_app/core/errors/api_exception.dart';
import 'package:artisans_app/core/offline/job_post_queue.dart';
import 'package:artisans_app/core/services/jobs_service.dart';
import 'package:artisans_app/core/services/pricing_service.dart';
import 'package:artisans_app/core/theme/app_colors.dart';
import 'package:artisans_app/core/theme/app_spacing.dart';
import 'package:artisans_app/core/theme/app_typography.dart';
import 'package:artisans_app/shared/widgets/app_toast.dart';
import 'package:artisans_app/shared/widgets/legal_agreement_text.dart';
import 'package:artisans_app/features/client/data/job_draft_store.dart';
import 'package:artisans_app/features/client/presentation/models/client_job_draft.dart';
import 'package:artisans_app/features/client/presentation/models/job_post_wizard_step.dart';
import 'package:artisans_app/features/client/presentation/navigation/client_navigation.dart';
import 'package:artisans_app/features/client/presentation/widgets/job_post_wizard_scaffold.dart';

class JobPostSummaryScreen extends StatefulWidget {
  const JobPostSummaryScreen({super.key, this.jobData});

  final Map<String, dynamic>? jobData;

  @override
  State<JobPostSummaryScreen> createState() => _JobPostSummaryScreenState();
}

class _JobPostSummaryScreenState extends State<JobPostSummaryScreen> {
  late ClientJobDraft _draft;
  bool _agreeToTerms = false;
  bool _isPosting = false;
  final JobsService _jobsService = JobsService();
  final PricingService _pricingService = PricingService();

  // Pricing state
  FeeEstimate? _estimate;
  bool _loadingPrice = true;
  String? _priceError;
  double _clientPremium = 0;

  @override
  void initState() {
    super.initState();
    _draft = ClientJobDraft.fromMap(widget.jobData);
    _fetchPricing();
  }

  Future<void> _fetchPricing() async {
    setState(() {
      _loadingPrice = true;
      _priceError = null;
    });

    try {
      final String categoryId = _draft.categoryId ?? '';
      final double? lat = _draft.locationLat;
      final double? lng = _draft.locationLng;
      if (lat == null || lng == null) {
        throw StateError('Select a job location before pricing.');
      }
      final String jobMode = (_draft.urgency ?? 'asap').toLowerCase();

      final estimate = await _pricingService.estimateFee(
        categoryId: categoryId,
        subcategoryId: _draft.subcategoryId,
        locationLat: lat,
        locationLng: lng,
        jobMode: jobMode,
        jobArchetype: _draft.jobArchetype,
      );

      if (!mounted) return;
      setState(() {
        _estimate = estimate;
        _loadingPrice = false;
        // Store in draft so payload uses it
        _draft.merge(<String, dynamic>{
          'recommendedFee': estimate.minimumFee,
          'clientPremium': _clientPremium,
          if (_draft.isDiagnostic) 'diagnosticFee': estimate.minimumFee,
        });
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loadingPrice = false;
        _priceError = e is StateError
            ? e.message
            : 'Could not calculate pricing. Using default.';
        // Use a fallback so the user can still post
        final double fallbackFee = _draft.isDiagnostic ? 40.0 : 50.0;
        _draft.merge(<String, dynamic>{
          'recommendedFee': fallbackFee,
          'clientPremium': 0.0,
          if (_draft.isDiagnostic) 'diagnosticFee': fallbackFee,
        });
      });
    }
  }

  void _saveDraft() {
    unawaited(_saveDraftLocally());
  }

  Future<void> _saveDraftLocally() async {
    try {
      await JobDraftStore.instance.save(_draft);
      if (!mounted) return;
      AppToast.showInfo(context, 'Draft saved locally');
      ClientNavigation.goToBookingsTab(context);
    } catch (e) {
      if (!mounted) return;
      AppToast.showError(context, e, fallback: 'Could not save draft.');
    }
  }

  Future<void> _postJob() async {
    if (!_agreeToTerms || _isPosting) return;

    // Ensure premium is synced
    _draft.merge(<String, dynamic>{'clientPremium': _clientPremium});

    setState(() => _isPosting = true);

    final idempotencyKey = const Uuid().v4();
    Map<String, dynamic>? payload;

    try {
      payload = _draft.toCreateJobPayload();
      final dynamic created = await _jobsService.createJob(
        payload,
        idempotencyKey: idempotencyKey,
      );
      final String? draftId = _draft.data['draftId'] as String?;
      if (draftId != null) {
        await JobDraftStore.instance.delete(draftId);
      }
      final Map<String, dynamic> jobData = _draft.toMap();
      String? createdJobId;
      if (created is Map<String, dynamic>) {
        createdJobId = created['id'] as String?;
        jobData['id'] = createdJobId;
        jobData['status'] = created['status'];
      }

      if (!mounted) return;
      if (_draft.urgency == 'scheduled') {
        AppToast.showSuccess(
          context,
          'Scheduled job posted. We will start matching before the appointment.',
        );
        ClientNavigation.goToBookingsTab(context);
      } else if (_draft.urgency == 'flexible' || _draft.isCustomBuild) {
        AppToast.showSuccess(
          context,
          'Job posted for bidding! Artisans will review and submit quotes.',
        );
        ClientNavigation.goToBookingsTab(context);
      } else {
        AppToast.showSuccess(context, 'Job posted — finding an artisan…');
        ClientNavigation.startFindingArtisan(context, jobData: jobData);
      }
    } catch (e) {
      if (!mounted) return;
      final bool offline = e is NetworkException;
      if (offline && payload != null) {
        await JobPostQueue.instance.enqueue(
          payload,
          idempotencyKey: idempotencyKey,
        );
        if (!mounted) return;
        AppToast.showInfo(
          context,
          'You are offline. Job queued and will post when connection returns.',
        );
        ClientNavigation.popToShell(context);
      } else {
        AppToast.showError(context, e,
            fallback: 'Failed to post job. Please try again.');
      }
    } finally {
      if (mounted) setState(() => _isPosting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final String dateStr = _draft.preferredDate != null
        ? '${_draft.preferredDate!.day}/${_draft.preferredDate!.month}/${_draft.preferredDate!.year}'
        : '—';

    final double totalFee = (_estimate?.minimumFee ?? 50) + _clientPremium;

    return JobPostWizardScaffold(
      step: JobPostWizardStep.summary,
      appBarTitle: 'Review & Post',
      headline: 'Review your job post',
      primaryLabel: _isPosting ? 'Posting…' : 'Post job',
      primaryLoading: _isPosting,
      primaryEnabled: _agreeToTerms &&
          !_isPosting &&
          !_loadingPrice &&
          _draft.isValidForStep(JobPostWizardStep.summary),
      onPrimary: _postJob,
      secondaryLabel: 'Save draft',
      onSecondary: _saveDraft,
      onBack: () => Navigator.pop(context),
      showDiscardOnBack: _draft.hasAnyData,
      onDiscard: () => ClientNavigation.popToShell(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          // ── Job details summary ─────────────────────────────────
          _SummaryRow(label: 'Engagement type', value: _draft.displayArchetype),
          _SummaryRow(label: 'Service mode', value: _draft.displayServiceMode),
          _SummaryRow(label: 'Category', value: _draft.displayCategory),
          _SummaryRow(
            label: 'Subcategory',
            value: _draft.displaySubcategory.isEmpty
                ? '—'
                : _draft.displaySubcategory,
          ),
          _SummaryRow(label: 'Title', value: _draft.displayTitle),
          _SummaryRow(label: 'Description', value: _draft.displayDescription),
          _SummaryRow(label: 'Location', value: _draft.displayLocation),
          if (_draft.landmarkDescription != null &&
              _draft.landmarkDescription!.trim().isNotEmpty)
            _SummaryRow(label: 'Landmark', value: _draft.landmarkDescription!),
          _SummaryRow(label: 'Urgency', value: _draft.displayUrgency),
          if (_draft.urgency == 'scheduled')
            _SummaryRow(label: 'Preferred date', value: dateStr),
          if (_draft.photoUrls.isNotEmpty)
            _SummaryRow(
              label: 'Photos',
              value: '${_draft.photoUrls.length} attached',
            ),

          // ── Pricing section ─────────────────────────────────────
          const SizedBox(height: AppSpacing.md),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.primaryContainer.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(AppSpacing.radiusLarge),
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.3),
              ),
            ),
            child: _loadingPrice
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: CircularProgressIndicator(),
                    ),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            _draft.isDiagnostic
                                ? PhosphorIcons.magnifyingGlass
                                : PhosphorIcons.currencyCircleDollar,
                            color: AppColors.primary,
                            size: 20,
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Text(
                            _draft.isDiagnostic
                                ? 'Diagnostic Pricing'
                                : _draft.isCustomBuild
                                    ? 'Milestone Bidding'
                                    : 'Smart pricing',
                            style: AppTypography.labelLarge.copyWith(
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                      if (_priceError != null) ...[
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          _priceError!,
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.error,
                          ),
                        ),
                      ],
                      if (_estimate != null) ...[
                        const SizedBox(height: AppSpacing.md),
                        _PriceBreakdownRow(
                          label: _draft.isDiagnostic
                              ? 'Inspection callout fee'
                              : 'Base service fee',
                          amount: _estimate!.baseServiceFee,
                        ),
                        if (_estimate!.urgencyPremium > 0)
                          _PriceBreakdownRow(
                            label: 'ASAP urgency premium',
                            amount: _estimate!.urgencyPremium,
                          ),
                        if (_estimate!.verificationPremium > 0)
                          _PriceBreakdownRow(
                            label: 'Verified client bonus',
                            amount: _estimate!.verificationPremium,
                          ),
                        if (_estimate!.verifiedWorkerMarketPremium > 0)
                          _PriceBreakdownRow(
                            label: 'Verified artisan premium',
                            amount: _estimate!.verifiedWorkerMarketPremium,
                          ),
                        const Divider(height: 20),
                        const SizedBox(height: AppSpacing.sm),
                      ],
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              _draft.isDiagnostic
                                  ? 'DIAGNOSTIC INSPECTION FEE'
                                  : _draft.isCustomBuild
                                      ? 'ESTIMATED STARTING BUDGET'
                                      : 'ESTIMATED STARTING FEE',
                              style: AppTypography.labelLarge,
                            ),
                          ),
                          Text(
                            ClientJobDraft.formatGhs(totalFee),
                            style: AppTypography.displaySmall.copyWith(
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.sm),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
                          border: Border.all(
                            color: AppColors.primary.withValues(alpha: 0.15),
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(PhosphorIcons.info, size: 16, color: AppColors.primary),
                            const SizedBox(width: AppSpacing.xs),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (_draft.isDiagnostic)
                                    Text(
                                      'Covers artisan travel and physical fault isolation on-site. Once diagnosed, the artisan provides an itemized quote for repair labor and parts. You approve the quote before work begins.',
                                      style: AppTypography.bodySmall.copyWith(
                                        color: AppColors.textSecondary,
                                        fontSize: 11,
                                      ),
                                    )
                                  else if (_draft.isCustomBuild)
                                    Text(
                                      'Artisans will review your project requirements and bid with phased milestone stages. Payment is deposited per milestone and released upon your inspection.',
                                      style: AppTypography.bodySmall.copyWith(
                                        color: AppColors.textSecondary,
                                        fontSize: 11,
                                      ),
                                    )
                                  else
                                    Text(
                                      'Travel cost is calculated separately for each artisan when they apply. This amount is only an estimate and may adjust based on scope and materials.',
                                      style: AppTypography.bodySmall.copyWith(
                                        color: AppColors.textSecondary,
                                        fontSize: 11,
                                      ),
                                    ),
                                  const SizedBox(height: AppSpacing.xs),
                                  Text(
                                    '🛡️ Payment Protection: Your payment is held securely and only released once the job is completed to your satisfaction.',
                                    style: AppTypography.bodySmall.copyWith(
                                      color: AppColors.textSecondary,
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
          ),

          // ── Terms ───────────────────────────────────────────────
          const SizedBox(height: AppSpacing.lg),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Checkbox(
                value: _agreeToTerms,
                onChanged: (bool? v) =>
                    setState(() => _agreeToTerms = v ?? false),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: LegalAgreementText(
                    prefix: 'I agree to the platform ',
                    includePrivacyPolicy: false,
                    suffix:
                        ' and understand artisans may contact me about this job.',
                    textStyle: AppTypography.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                    linkColor: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label.toUpperCase(),
            style: AppTypography.labelMedium.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          Text(value, style: AppTypography.bodyLarge),
        ],
      ),
    );
  }
}

class _PriceBreakdownRow extends StatelessWidget {
  const _PriceBreakdownRow({
    required this.label,
    required this.amount,
  });

  final String label;
  final double amount;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          Text(
            ClientJobDraft.formatGhs(amount),
            style: AppTypography.bodyMedium,
          ),
        ],
      ),
    );
  }
}
