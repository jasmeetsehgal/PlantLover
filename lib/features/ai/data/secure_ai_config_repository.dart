import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:plant_lover/core/errors/app_error.dart';
import 'package:plant_lover/features/ai/domain/ai_config.dart';

/// Secure key-value store backed by `FlutterSecureStorage` (Android Keystore /
/// encrypted ciphers) so the user's API key is never written in plain SQLite.
final class SecureAiConfigRepository implements AiConfigRepository {
  SecureAiConfigRepository({FlutterSecureStorage? storage})
    : _storage =
          storage ?? const FlutterSecureStorage(aOptions: AndroidOptions());

  static const String _keyFormat = 'plantlover_ai_format';
  static const String _keyEndpoint = 'plantlover_ai_endpoint';
  static const String _keyModel = 'plantlover_ai_model';
  static const String _keyApiKey = 'plantlover_ai_api_key';

  final FlutterSecureStorage _storage;

  @override
  Future<AiProviderConfig?> loadConfig() async {
    try {
      final formatRaw = await _storage.read(key: _keyFormat);
      final endpoint = await _storage.read(key: _keyEndpoint);
      final model = await _storage.read(key: _keyModel);
      final apiKey = await _storage.read(key: _keyApiKey);

      if (endpoint == null && model == null && apiKey == null) {
        return null;
      }

      final config = AiProviderConfig(
        format: AiApiFormat.fromStorageKey(formatRaw),
        endpointUrl: endpoint ?? '',
        model: model ?? '',
        apiKey: apiKey ?? '',
      );
      return config.isConfigured ? config : null;
    } catch (error) {
      throw AiServiceError(
        'Could not read saved AI configuration from secure storage.',
        cause: error,
      );
    }
  }

  @override
  Future<void> saveConfig(AiProviderConfig config) async {
    try {
      await _storage.write(key: _keyFormat, value: config.format.storageKey);
      await _storage.write(key: _keyEndpoint, value: config.endpointUrl);
      await _storage.write(key: _keyModel, value: config.model);
      await _storage.write(key: _keyApiKey, value: config.apiKey);
    } catch (error) {
      throw AiServiceError(
        'Could not save AI configuration to secure storage.',
        cause: error,
      );
    }
  }

  @override
  Future<void> clearConfig() async {
    try {
      await _storage.delete(key: _keyFormat);
      await _storage.delete(key: _keyEndpoint);
      await _storage.delete(key: _keyModel);
      await _storage.delete(key: _keyApiKey);
    } catch (error) {
      throw AiServiceError('Could not clear AI configuration.', cause: error);
    }
  }
}
