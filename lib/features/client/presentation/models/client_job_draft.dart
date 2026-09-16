import 'package:artisans_app/features/client/presentation/models/job_post_wizard_step.dart';

/// In-memory job post draft passed through the client job wizard.
class ClientJobDraft {
  ClientJobDraft([Map<String, dynamic>? initial])
      : data = Map<String, dynamic>.from(initial ?? {});

  final Map<String, dynamic> data;

  factory ClientJobDraft.fromMap(Map<String, dynamic>? map) =>
      ClientJobDraft(map);

  static ClientJobDraft fromArguments(Object? args) {
    if (args is ClientJobDraft) return args;
    if (args is Map<String, dynamic>) return ClientJobDraft.fromMap(args);
    return ClientJobDraft();
  }

  Map<String, dynamic> toMap() => Map<String, dynamic>.from(data);

  void merge(Map<String, dynamic> patch) => data.addAll(patch);

  String? get categoryId =>
      data['categoryId'] as String? ?? data['category'] as String?;

  String? get categoryName => data['categoryName'] as String?;

  String? get categorySlug =>
      data['categorySlug'] as String? ??
      data['category_slug'] as String? ??
      data['categoryKey'] as String?;

  String? get subcategoryId =>
      data['subcategoryId'] as String? ?? data['subcategory'] as String?;

  String? get subcategoryName => data['subcategoryName'] as String?;

  List<dynamic> get categorySubcategories {
    final Object? raw = data['categorySubcategories'];
    if (raw is List) return raw;
    return const <dynamic>[];
  }

  String? get title => data['title'] as String?;

  String? get description => data['description'] as String?;

  String? get address => data['address'] as String?;

  double? get locationLat => (data['locationLat'] as num?)?.toDouble();

  double? get locationLng => (data['locationLng'] as num?)?.toDouble();

  bool get hasUsableLocation => locationLat != null && locationLng != null;

  String? get urgency => data['urgency'] as String?;

  String? get timeWindow => data['timeWindow'] as String?;

  DateTime? get preferredDate {
    final Object? raw = data['preferredDate'];
    if (raw is DateTime) return raw;
    if (raw is String) return DateTime.tryParse(raw);
    return null;
  }

  double get recommendedFee {
    final value = data['recommendedFee'];
    if (value is num) return value.toDouble();
    return 0;
  }

  double get clientPremium {
    final value = data['clientPremium'];
    if (value is num) return value.toDouble();
    return 0;
  }

  double get totalFee => recommendedFee + clientPremium;

  double get budgetMin => totalFee > 0 ? totalFee : 50;

  double get budgetMax => totalFee > 0 ? totalFee : 50;

  List<String> get photoUrls {
    final Object? raw = data['photoUrls'];
    if (raw is List) return raw.cast<String>();
    return <String>[];
  }

  String get displayTitle =>
      title?.trim().isNotEmpty == true ? title!.trim() : 'Untitled job request';

  String get displayDescription => description?.trim().isNotEmpty == true
      ? description!.trim()
      : 'No description provided.';

  String get displayCategory =>
      categoryName?.trim().isNotEmpty == true
          ? categoryName!.trim()
          : _humanizeId(categoryId) ?? 'General';

  String get displaySubcategory =>
      subcategoryName?.trim().isNotEmpty == true
          ? subcategoryName!.trim()
          : _humanizeId(subcategoryId) ?? '';

  String get displayLocation =>
      address?.trim().isNotEmpty == true ? address!.trim() : 'Location TBD';

  String get displayUrgency {
    switch (urgency) {
      case 'asap':
        return 'As soon as possible';
      case 'scheduled':
        return 'Scheduled';
      default:
        return urgency ?? 'Standard';
    }
  }

  bool get hasAnyData =>
      categoryId != null ||
      title?.isNotEmpty == true ||
      description?.isNotEmpty == true;

  bool isValidForStep(JobPostWizardStep step) {
    switch (step) {
      case JobPostWizardStep.category:
        return categoryId != null && categoryId!.isNotEmpty;
      case JobPostWizardStep.subcategory:
        return subcategoryId != null && subcategoryId!.isNotEmpty;
      case JobPostWizardStep.details:
        return (title != null && title!.trim().length >= 3) &&
            (description != null && description!.trim().length >= 20);
      case JobPostWizardStep.locationSchedule:
        final bool hasLoc =
            address != null && address!.trim().isNotEmpty && hasUsableLocation;
        if (!hasLoc) return false;
        if (urgency == 'scheduled') return preferredDate != null;
        return true;
      case JobPostWizardStep.summary:
        return isValidForStep(JobPostWizardStep.details) &&
            isValidForStep(JobPostWizardStep.locationSchedule);
    }
  }

  String get jobArchetype =>
      (data['jobArchetype'] as String?) ??
      (data['job_archetype'] as String?) ??
      'fixed_scope';

  set jobArchetype(String val) => data['jobArchetype'] = val;

  bool get isDiagnostic => jobArchetype == 'diagnostic';

  bool get isCustomBuild => jobArchetype == 'custom_build';

  bool get isFixedScope => jobArchetype == 'fixed_scope';

  double get diagnosticFee =>
      (data['diagnosticFee'] as num?)?.toDouble() ?? 40.0;

  set diagnosticFee(double val) => data['diagnosticFee'] = val;

  String get serviceMode =>
      (data['serviceMode'] as String?) ??
      (data['service_type'] as String?) ??
      'home_visit';

  set serviceMode(String val) => data['serviceMode'] = val;

  String? get landmarkDescription =>
      data['landmarkDescription'] as String? ??
      data['landmark_description'] as String?;

  set landmarkDescription(String? val) => data['landmarkDescription'] = val;

  Map<String, dynamic> get archetypePayload {
    final raw = data['archetypePayload'] ?? data['archetype_payload'];
    if (raw is Map) return Map<String, dynamic>.from(raw);
    return <String, dynamic>{};
  }

  List<dynamic>? get milestoneStages {
    final raw = data['milestoneStages'] ?? data['milestone_stages'];
    if (raw is List) return raw;
    return null;
  }

  set milestoneStages(List<dynamic>? val) => data['milestoneStages'] = val;

  set archetypePayload(Map<String, dynamic> val) =>
      data['archetypePayload'] = val;

  String get displayArchetype => switch (jobArchetype) {
        'diagnostic' => 'Inspection / Diagnostic Visit',
        'custom_build' => 'Custom Build & Fabrication',
        'rapid_repair' => 'Emergency / Rapid Repair',
        _ => 'Fixed-Scope Task',
      };

  String get displayServiceMode => switch (serviceMode) {
        'workshop' => 'Drop-off at Workshop',
        'pickup_delivery' => 'Pick-up & Delivery',
        _ => 'Home / Site Visit',
      };

  static String? _humanizeId(String? id) {
    if (id == null || id.isEmpty) return null;
    return id
        .split('_')
        .map((String w) =>
            w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ');
  }

  static String formatGhs(double amount) => 'GH₵${amount.toStringAsFixed(0)}';

  /// Maps wizard draft fields to the Express `POST /jobs/create` body.
  Map<String, dynamic> toCreateJobPayload() {
    final double? lat = locationLat;
    final double? lng = locationLng;
    if (lat == null || lng == null) {
      throw StateError('Select the job location on the map before posting.');
    }

    final String urgencyValue = (urgency ?? 'asap').toLowerCase();
    final String jobMode = switch (urgencyValue) {
      'scheduled' => 'scheduled',
      'flexible' => 'flexible',
      _ => 'asap',
    };

    final double fee = isDiagnostic
        ? diagnosticFee
        : (totalFee >= 50 ? totalFee : 50);

    final Map<String, dynamic> payload = <String, dynamic>{
      'category_id': categoryId,
      'title': displayTitle,
      'description': displayDescription,
      'photo_urls': photoUrls,
      'location_lat': lat,
      'location_lng': lng,
      'address_label': displayLocation,
      'job_mode': jobMode,
      'job_archetype': jobArchetype,
      'budget_type': 'fixed',
      'budget_fixed': fee,
      'budget_min': fee,
      'budget_max': fee,
      'service_type': serviceMode,
    };

    if (isDiagnostic) {
      payload['diagnostic_fee'] = diagnosticFee;
    }

    if (landmarkDescription != null && landmarkDescription!.trim().isNotEmpty) {
      payload['landmark_description'] = landmarkDescription!.trim();
    }

    if (archetypePayload.isNotEmpty) {
      payload['archetype_payload'] = archetypePayload;
    }

    if (jobMode == 'scheduled' && preferredDate != null) {
      payload['scheduled_for'] = _scheduledDateTime().toUtc().toIso8601String();
    }

    return payload;
  }

  DateTime _scheduledDateTime() {
    final DateTime date = preferredDate!;
    final int hour = switch (timeWindow) {
      'Afternoon (12pm - 5pm)' => 12,
      'Evening (5pm - 9pm)' => 17,
      _ => 8,
    };
    return DateTime(date.year, date.month, date.day, hour);
  }
}
