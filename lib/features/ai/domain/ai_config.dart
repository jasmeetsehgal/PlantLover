import 'dart:typed_data';

import 'package:plant_lover/core/errors/app_error.dart';
import 'package:plant_lover/features/diagnosis/domain/species.dart';

/// Supported BYOK (Bring Your Own Key) HTTP API protocols.
enum AiApiFormat {
  openAiCompatible(
    storageKey: 'openai_compatible',
    label: 'ChatGPT / OpenAI-compatible',
    defaultEndpoint: 'https://api.openai.com/v1',
    defaultModel: 'gpt-4o-mini',
    endpointHint: 'Works with OpenAI, OpenRouter, Groq, Ollama, or custom OpenAI-compatible endpoints.',
  ),
  gemini(
    storageKey: 'gemini',
    label: 'Google Gemini',
    defaultEndpoint: 'https://generativelanguage.googleapis.com/v1beta',
    defaultModel: 'gemini-2.5-flash',
    endpointHint: 'Works with Google AI Studio / Gemini API endpoints.',
  ),
  anthropic(
    storageKey: 'anthropic',
    label: 'Anthropic Claude',
    defaultEndpoint: 'https://api.anthropic.com/v1',
    defaultModel: 'claude-3-5-sonnet-latest',
    endpointHint: 'Works with Anthropic Messages API endpoints.',
  );

  const AiApiFormat({
    required this.storageKey,
    required this.label,
    required this.defaultEndpoint,
    required this.defaultModel,
    required this.endpointHint,
  });

  final String storageKey;
  final String label;
  final String defaultEndpoint;
  final String defaultModel;
  final String endpointHint;

  static AiApiFormat fromStorageKey(String? raw) {
    for (final value in AiApiFormat.values) {
      if (value.storageKey == raw) return value;
    }
    return AiApiFormat.openAiCompatible;
  }
}

/// User-configured AI endpoint, model, and API key.
final class AiProviderConfig {
  const AiProviderConfig({
    required this.format,
    required this.endpointUrl,
    required this.model,
    required this.apiKey,
  });

  factory AiProviderConfig.validated({
    required AiApiFormat format,
    required String endpointUrl,
    required String model,
    required String apiKey,
  }) {
    final trimmedUrl = endpointUrl.trim();
    final uri = Uri.tryParse(trimmedUrl);
    if (uri == null ||
        !(uri.scheme == 'http' || uri.scheme == 'https') ||
        uri.host.isEmpty) {
      throw const ValidationError(
        'Enter a valid http:// or https:// API endpoint URL.',
        field: 'endpointUrl',
      );
    }
    if (uri.userInfo.isNotEmpty) {
      throw const ValidationError(
        'Endpoint URL must not embed username or password credentials.',
        field: 'endpointUrl',
      );
    }

    final localHost = isLocalHost(uri.host);
    if (uri.scheme == 'http' && !localHost) {
      throw const ValidationError(
        'Use https:// for remote AI endpoints so your API key and plant photos stay encrypted in transit.',
        field: 'endpointUrl',
      );
    }

    final trimmedModel = model.trim();
    if (trimmedModel.isEmpty) {
      throw const ValidationError(
        'Model name is required (for example gpt-4o-mini or gemini-2.5-flash).',
        field: 'model',
      );
    }

    final trimmedKey = apiKey.trim();
    if (uri.scheme == 'http' &&
        !isLoopbackHost(uri.host) &&
        trimmedKey.isNotEmpty) {
      throw const ValidationError(
        'Use https:// before sending an API key over a local network.',
        field: 'endpointUrl',
      );
    }
    if (trimmedKey.isEmpty &&
        !(format == AiApiFormat.openAiCompatible && localHost)) {
      throw const ValidationError(
        'API key is required for this endpoint.',
        field: 'apiKey',
      );
    }

    return AiProviderConfig(
      format: format,
      endpointUrl: trimmedUrl,
      model: trimmedModel,
      apiKey: trimmedKey,
    );
  }

  final AiApiFormat format;
  final String endpointUrl;
  final String model;
  final String apiKey;

  bool get isConfigured {
    final uri = Uri.tryParse(endpointUrl);
    if (uri == null ||
        !(uri.scheme == 'http' || uri.scheme == 'https') ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty ||
        model.trim().isEmpty) {
      return false;
    }
    final localHost = isLocalHost(uri.host);
    if (uri.scheme == 'http' && !localHost) return false;
    if (uri.scheme == 'http' &&
        !isLoopbackHost(uri.host) &&
        apiKey.trim().isNotEmpty) {
      return false;
    }
    if (apiKey.trim().isNotEmpty) return true;
    return format == AiApiFormat.openAiCompatible && localHost;
  }

  /// Masked display form for UI without leaking the secret.
  String get maskedApiKey {
    final key = apiKey.trim();
    if (key.isEmpty) return 'None (local endpoint)';
    if (key.length <= 8) return '••••••••';
    return '${key.substring(0, 4)}••••${key.substring(key.length - 4)}';
  }

  static bool isLoopbackHost(String host) {
    final lower = host.toLowerCase();
    return lower == 'localhost' ||
        lower == '127.0.0.1' ||
        lower == '::1' ||
        lower == '10.0.2.2';
  }

  static bool isLocalHost(String host) {
    final lower = host.toLowerCase();
    return isLoopbackHost(lower) ||
        lower.startsWith('192.168.') ||
        lower.startsWith('10.');
  }
}

/// Confidence levels returned by AI plant identification/diagnosis.
enum AiConfidence {
  low('Low'),
  medium('Medium'),
  high('High');

  const AiConfidence(this.label);

  final String label;

  static AiConfidence fromString(String? raw) {
    return switch (raw?.trim().toLowerCase()) {
      'high' => AiConfidence.high,
      'medium' => AiConfidence.medium,
      _ => AiConfidence.low,
    };
  }
}

/// Structured result produced by scanning a plant photo with the user's AI.
final class AiPlantAnalysis {
  const AiPlantAnalysis({
    required this.identifiedName,
    this.scientificName,
    this.matchedSpeciesId,
    required this.confidence,
    required this.healthSummary,
    required this.possibleIssues,
    this.lightGuidance,
    this.wateringGuidance,
    required this.careSuggestions,
    required this.modelUsed,
  });

  final String identifiedName;
  final String? scientificName;
  final String? matchedSpeciesId;
  final AiConfidence confidence;
  final String healthSummary;
  final List<String> possibleIssues;
  final String? lightGuidance;
  final String? wateringGuidance;
  final List<String> careSuggestions;
  final String modelUsed;

  /// Formats a concise note summary suitable for saving on a plant record.
  String toPlantNoteSummary() {
    final buffer = StringBuffer()
      ..writeln('AI scan ($identifiedName • ${confidence.label} confidence):')
      ..writeln(healthSummary);
    if (possibleIssues.isNotEmpty) {
      buffer.writeln('Observations: ${possibleIssues.join('; ')}');
    }
    if (careSuggestions.isNotEmpty) {
      buffer.writeln('Suggestions: ${careSuggestions.join('; ')}');
    }
    return buffer.toString().trim();
  }
}

/// Persistence contract for user-supplied AI configuration and API key.
abstract interface class AiConfigRepository {
  Future<AiProviderConfig?> loadConfig();

  Future<void> saveConfig(AiProviderConfig config);

  Future<void> clearConfig();
}

/// Contract for testing AI connectivity and analyzing plant photos.
abstract interface class PlantAiAnalyzer {
  Future<String> testConnection(AiProviderConfig config);

  Future<AiPlantAnalysis> analyzePlantPhoto({
    required AiProviderConfig config,
    required Uint8List imageBytes,
    required String mimeType,
    required List<Species> bundledCatalogue,
    String? plantName,
    String? plantSpecies,
    String? plantLocation,
    String? plantNotes,
    String? userQuestion,
    String? previousAnalysisContext,
  });
}
