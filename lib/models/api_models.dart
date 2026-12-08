/// Strongly-typed Dart data models matching FastAPI schemas.
library;

class UserResponse {
  final int id;
  final String name;
  final String email;

  const UserResponse({
    required this.id,
    required this.name,
    required this.email,
  });

  factory UserResponse.fromJson(Map<String, dynamic> json) {
    return UserResponse(
      id: json['id'] as int,
      name: json['name'] as String,
      email: json['email'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
      };
}

class TokenResponse {
  final String accessToken;
  final String tokenType;

  const TokenResponse({
    required this.accessToken,
    required this.tokenType,
  });

  factory TokenResponse.fromJson(Map<String, dynamic> json) {
    return TokenResponse(
      accessToken: json['access_token'] as String,
      tokenType: json['token_type'] as String,
    );
  }
}

class ProfileResponse {
  final int id;
  final int userId;
  final DateTime? dateOfBirth;
  final String? biologicalAssignment;
  final String? lifecycleStage;
  final String? pcosStatus;
  final DateTime? lastPeriodDate;
  final int? cycleLength;
  final int? periodLength;
  final String? mainConcerns;
  final bool onboardingCompleted;
  final bool tutorialSeen;

  const ProfileResponse({
    required this.id,
    required this.userId,
    this.dateOfBirth,
    this.biologicalAssignment,
    this.lifecycleStage,
    this.pcosStatus,
    this.lastPeriodDate,
    this.cycleLength,
    this.periodLength,
    this.mainConcerns,
    this.onboardingCompleted = false,
    this.tutorialSeen = false,
  });

  factory ProfileResponse.fromJson(Map<String, dynamic> json) {
    return ProfileResponse(
      id: json['id'] as int,
      userId: json['user_id'] as int,
      dateOfBirth: json['date_of_birth'] != null
          ? DateTime.tryParse(json['date_of_birth'] as String)
          : null,
      biologicalAssignment: json['biological_assignment'] as String?,
      lifecycleStage: json['lifecycle_stage'] as String?,
      pcosStatus: json['pcos_status'] as String?,
      lastPeriodDate: json['last_period_date'] != null
          ? DateTime.tryParse(json['last_period_date'] as String)
          : null,
      cycleLength: json['cycle_length'] as int?,
      periodLength: json['period_length'] as int?,
      mainConcerns: json['main_concerns'] as String?,
      onboardingCompleted: json['onboarding_completed'] as bool? ?? false,
      tutorialSeen: json['tutorial_seen'] as bool? ?? false,
    );
  }
}

class PeriodResponse {
  final int id;
  final DateTime startDate;
  final DateTime? endDate;

  const PeriodResponse({
    required this.id,
    required this.startDate,
    this.endDate,
  });

  factory PeriodResponse.fromJson(Map<String, dynamic> json) {
    return PeriodResponse(
      id: json['id'] as int,
      startDate: DateTime.parse(json['start_date'] as String),
      endDate: json['end_date'] != null
          ? DateTime.tryParse(json['end_date'] as String)
          : null,
    );
  }
}

class SymptomResponse {
  final int id;
  final DateTime recordedOn;
  final String name;
  final int? severity;

  const SymptomResponse({
    required this.id,
    required this.recordedOn,
    required this.name,
    this.severity,
  });

  factory SymptomResponse.fromJson(Map<String, dynamic> json) {
    return SymptomResponse(
      id: json['id'] as int,
      recordedOn: DateTime.parse(json['recorded_on'] as String),
      name: json['name'] as String,
      severity: json['severity'] as int?,
    );
  }
}

class CheckinResponse {
  final int id;
  final DateTime recordedOn;
  final String mood;
  final int? energy;
  final int? sleepQuality;
  final int? waterGlasses;
  final String? notes;

  const CheckinResponse({
    required this.id,
    required this.recordedOn,
    required this.mood,
    this.energy,
    this.sleepQuality,
    this.waterGlasses,
    this.notes,
  });

  factory CheckinResponse.fromJson(Map<String, dynamic> json) {
    return CheckinResponse(
      id: json['id'] as int,
      recordedOn: DateTime.parse(json['recorded_on'] as String),
      mood: json['mood'] as String,
      energy: json['energy'] as int?,
      sleepQuality: json['sleep_quality'] as int?,
      waterGlasses: json['water_glasses'] as int?,
      notes: json['notes'] as String?,
    );
  }
}

class InsightsResponse {
  final Map<String, dynamic> lifecycle;
  final Map<String, dynamic> cycle;
  final Map<String, dynamic> symptoms;
  final Map<String, dynamic> mood;
  final String safetyNote;

  const InsightsResponse({
    required this.lifecycle,
    required this.cycle,
    required this.symptoms,
    required this.mood,
    required this.safetyNote,
  });

  factory InsightsResponse.fromJson(Map<String, dynamic> json) {
    return InsightsResponse(
      lifecycle: Map<String, dynamic>.from(json['lifecycle'] as Map? ?? {}),
      cycle: Map<String, dynamic>.from(json['cycle'] as Map? ?? {}),
      symptoms: Map<String, dynamic>.from(json['symptoms'] as Map? ?? {}),
      mood: Map<String, dynamic>.from(json['mood'] as Map? ?? {}),
      safetyNote: json['safety_note'] as String? ?? '',
    );
  }
}

class EducationResponse {
  final int id;
  final String title;
  final String? summary;
  final String content;
  final String category;
  final String? lifecycleStage;
  final String? sourceName;
  final String? sourceUrl;
  final DateTime createdAt;

  const EducationResponse({
    required this.id,
    required this.title,
    this.summary,
    required this.content,
    required this.category,
    this.lifecycleStage,
    this.sourceName,
    this.sourceUrl,
    required this.createdAt,
  });

  factory EducationResponse.fromJson(Map<String, dynamic> json) {
    return EducationResponse(
      id: json['id'] as int,
      title: json['title'] as String,
      summary: json['summary'] as String?,
      content: json['content'] as String,
      category: json['category'] as String,
      lifecycleStage: json['lifecycle_stage'] as String?,
      sourceName: json['source_name'] as String?,
      sourceUrl: json['source_url'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
}

class ChatMessageItem {
  final String role;
  final String content;

  const ChatMessageItem({
    required this.role,
    required this.content,
  });

  Map<String, dynamic> toJson() => {
        'role': role,
        'content': content,
      };
}

class AskRequest {
  final String question;
  final List<ChatMessageItem> conversationHistory;

  const AskRequest({
    required this.question,
    this.conversationHistory = const [],
  });

  Map<String, dynamic> toJson() => {
        'question': question,
        'conversation_history':
            conversationHistory.map((item) => item.toJson()).toList(),
      };
}

class AskSourceResponse {
  final int id;
  final String title;
  final String? summary;
  final String category;
  final String? lifecycleStage;
  final String? sourceName;
  final String? sourceUrl;

  const AskSourceResponse({
    required this.id,
    required this.title,
    this.summary,
    required this.category,
    this.lifecycleStage,
    this.sourceName,
    this.sourceUrl,
  });

  factory AskSourceResponse.fromJson(Map<String, dynamic> json) {
    return AskSourceResponse(
      id: json['id'] as int,
      title: json['title'] as String,
      summary: json['summary'] as String?,
      category: json['category'] as String,
      lifecycleStage: json['lifecycle_stage'] as String?,
      sourceName: json['source_name'] as String?,
      sourceUrl: json['source_url'] as String?,
    );
  }
}

class AskResponse {
  final String question;
  final String intent;
  final String safetyLevel;
  final String answer;
  final List<AskSourceResponse> sources;
  final String disclaimer;

  const AskResponse({
    required this.question,
    this.intent = 'GENERAL_INFORMATION',
    this.safetyLevel = 'INFORMATIONAL',
    required this.answer,
    required this.sources,
    required this.disclaimer,
  });

  factory AskResponse.fromJson(Map<String, dynamic> json) {
    return AskResponse(
      question: json['question'] as String,
      intent: json['intent'] as String? ?? 'GENERAL_INFORMATION',
      safetyLevel: json['safety_level'] as String? ?? 'INFORMATIONAL',
      answer: json['answer'] as String,
      sources: (json['sources'] as List? ?? [])
          .map((item) => AskSourceResponse.fromJson(item as Map<String, dynamic>))
          .toList(),
      disclaimer: json['disclaimer'] as String,
    );
  }
}
