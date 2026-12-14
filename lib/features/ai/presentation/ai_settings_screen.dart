import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:plant_lover/app/providers.dart';
import 'package:plant_lover/app/theme/app_theme.dart';
import 'package:plant_lover/core/errors/app_error.dart';
import 'package:plant_lover/core/widgets/app_state_views.dart';
import 'package:plant_lover/features/ai/domain/ai_config.dart';

/// BYOK (Bring Your Own Key) configuration screen for ChatGPT/OpenAI-compatible,
/// Google Gemini, Anthropic Claude, or custom endpoints.
class AiSettingsScreen extends ConsumerStatefulWidget {
  const AiSettingsScreen({super.key});

  @override
  ConsumerState<AiSettingsScreen> createState() => _AiSettingsScreenState();
}

class _AiSettingsScreenState extends ConsumerState<AiSettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _endpointController = TextEditingController();
  final _modelController = TextEditingController();
  final _apiKeyController = TextEditingController();

  AiApiFormat _format = AiApiFormat.openAiCompatible;
  AiProviderConfig? _savedConfig;
  bool _obscureKey = true;
  bool _isLoading = true;
  bool _isTesting = false;
  bool _isSaving = false;
  String? _statusMessage;
  bool _statusIsError = false;

  @override
  void initState() {
    super.initState();
    _loadExisting();
  }

  @override
  void dispose() {
    _endpointController.dispose();
    _modelController.dispose();
    _apiKeyController.dispose();
    super.dispose();
  }

  Future<void> _loadExisting() async {
    setState(() {
      _isLoading = true;
      _statusMessage = null;
    });
    try {
      final config = await ref.read(aiConfigRepositoryProvider).loadConfig();
      if (!mounted) return;
      _savedConfig = config;
      if (config != null) {
        _format = config.format;
        _endpointController.text = config.endpointUrl;
        _modelController.text = config.model;
      } else {
        _applyPresetDefaults(AiApiFormat.openAiCompatible);
      }
      setState(() => _isLoading = false);
    } catch (error) {
      if (!mounted) return;
      _applyPresetDefaults(AiApiFormat.openAiCompatible);
      setState(() {
        _isLoading = false;
        _statusIsError = true;
        _statusMessage = error is AppError
            ? error.message
            : 'Could not load saved AI settings.';
      });
    }
  }

  void _applyPresetDefaults(AiApiFormat format) {
    _format = format;
    _endpointController.text = format.defaultEndpoint;
    _modelController.text = format.defaultModel;
  }

  void _onFormatChanged(AiApiFormat newFormat) {
    final currentUrl = _endpointController.text.trim();
    final currentModel = _modelController.text.trim();
    final wasPresetUrl =
        currentUrl.isEmpty ||
        AiApiFormat.values.any((f) => f.defaultEndpoint == currentUrl);
    final wasPresetModel =
        currentModel.isEmpty ||
        AiApiFormat.values.any((f) => f.defaultModel == currentModel);

    setState(() {
      _format = newFormat;
      _statusMessage = null;
      if (wasPresetUrl) {
        _endpointController.text = newFormat.defaultEndpoint;
      }
      if (wasPresetModel) {
        _modelController.text = newFormat.defaultModel;
      }
    });
  }

  AiProviderConfig _buildValidatedConfig() {
    final enteredKey = _apiKeyController.text.trim();
    final effectiveKey = enteredKey.isNotEmpty
        ? enteredKey
        : (_savedConfig?.apiKey ?? '');

    return AiProviderConfig.validated(
      format: _format,
      endpointUrl: _endpointController.text,
      model: _modelController.text,
      apiKey: effectiveKey,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('AI provider setup')),
      body: _isLoading
          ? const AppLoadingView(label: 'Loading AI configuration...')
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(AppTokens.spaceLg),
                children: [
                  Card(
                    color: AppTokens.surfaceMuted,
                    child: Padding(
                      padding: const EdgeInsets.all(AppTokens.spaceLg),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.key_outlined,
                                color: AppTokens.forestPrimary,
                              ),
                              const SizedBox(width: AppTokens.spaceSm),
                              Expanded(
                                child: Text(
                                  'Bring your own AI key',
                                  style: theme.textTheme.titleMedium,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppTokens.spaceXs),
                          Text(
                            'Connect your own ChatGPT/OpenAI, Google Gemini, Anthropic Claude, or any OpenAI-compatible endpoint (such as OpenRouter, Groq, or Ollama). Your key is encrypted locally on this device.',
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppTokens.spaceMd),
                  _AiSetupGuideCard(
                    onApplyPreset: (_isSaving || _isTesting)
                        ? null
                        : (format, endpoint, model) {
                            setState(() {
                              _format = format;
                              _endpointController.text = endpoint;
                              _modelController.text = model;
                              _statusMessage = null;
                            });
                          },
                  ),
                  const SizedBox(height: AppTokens.spaceLg),
                  DropdownButtonFormField<AiApiFormat>(
                    initialValue: _format,
                    decoration: const InputDecoration(
                      labelText: 'API format / provider',
                    ),
                    items: AiApiFormat.values
                        .map(
                          (format) => DropdownMenuItem(
                            value: format,
                            child: Text(format.label),
                          ),
                        )
                        .toList(growable: false),
                    onChanged: (_isSaving || _isTesting)
                        ? null
                        : (value) {
                            if (value != null) _onFormatChanged(value);
                          },
                  ),
                  const SizedBox(height: AppTokens.spaceXs),
                  Text(_format.endpointHint, style: theme.textTheme.bodySmall),
                  const SizedBox(height: AppTokens.spaceLg),
                  TextFormField(
                    controller: _endpointController,
                    keyboardType: TextInputType.url,
                    autocorrect: false,
                    decoration: InputDecoration(
                      labelText: 'API endpoint URL *',
                      hintText: _format.defaultEndpoint,
                      suffixIcon: IconButton(
                        tooltip: 'Reset to default endpoint',
                        onPressed: () => setState(() {
                          _endpointController.text = _format.defaultEndpoint;
                        }),
                        icon: const Icon(Icons.restart_alt),
                      ),
                    ),
                    validator: (value) {
                      final trimmed = value?.trim() ?? '';
                      final uri = Uri.tryParse(trimmed);
                      if (uri == null ||
                          !(uri.scheme == 'http' || uri.scheme == 'https') ||
                          uri.host.isEmpty) {
                        return 'Enter a valid http:// or https:// endpoint URL.';
                      }
                      if (uri.userInfo.isNotEmpty) {
                        return 'Endpoint URL must not include embedded credentials.';
                      }
                      if (uri.scheme == 'http' &&
                          !AiProviderConfig.isLocalHost(uri.host)) {
                        return 'Remote endpoints must use https://.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: AppTokens.spaceMd),
                  TextFormField(
                    controller: _modelController,
                    autocorrect: false,
                    decoration: InputDecoration(
                      labelText: 'Model name *',
                      hintText: _format.defaultModel,
                      helperText: 'Use a vision-capable model (e.g. gpt-4o-mini, gemini-2.5-flash, claude-3-5-sonnet-latest).',
                      helperMaxLines: 2,
                    ),
                    validator: (value) {
                      if ((value?.trim() ?? '').isEmpty) {
                        return 'Model name is required.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: AppTokens.spaceMd),
                  TextFormField(
                    controller: _apiKeyController,
                    obscureText: _obscureKey,
                    autocorrect: false,
                    enableSuggestions: false,
                    decoration: InputDecoration(
                      labelText: _savedConfig != null
                          ? 'API key (saved: ${_savedConfig!.maskedApiKey})'
                          : 'API key',
                      hintText: _savedConfig != null
                          ? 'Leave blank to keep existing key, or paste a new key'
                          : 'Paste your API key',
                      suffixIcon: IconButton(
                        tooltip: _obscureKey ? 'Show API key' : 'Hide API key',
                        onPressed: () =>
                            setState(() => _obscureKey = !_obscureKey),
                        icon: Icon(
                          _obscureKey
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                      ),
                    ),
                    validator: (value) {
                      final entered = value?.trim() ?? '';
                      final hasSaved =
                          (_savedConfig?.apiKey.trim().isNotEmpty ?? false);
                      final uri = Uri.tryParse(_endpointController.text.trim());
                      final host = uri?.host ?? '';
                      if (uri != null &&
                          uri.scheme == 'http' &&
                          !AiProviderConfig.isLoopbackHost(host) &&
                          (entered.isNotEmpty || hasSaved)) {
                        return 'Use https:// before sending an API key over a network.';
                      }
                      if (entered.isNotEmpty || hasSaved) return null;

                      if (_format == AiApiFormat.openAiCompatible &&
                          host.isNotEmpty &&
                          AiProviderConfig.isLocalHost(host)) {
                        return null;
                      }
                      return 'API key is required for this endpoint.';
                    },
                  ),
                  if (_statusMessage != null) ...[
                    const SizedBox(height: AppTokens.spaceLg),
                    Container(
                      padding: const EdgeInsets.all(AppTokens.spaceMd),
                      decoration: BoxDecoration(
                        color: _statusIsError
                            ? AppTokens.errorContainer
                            : AppTokens.successBg,
                        borderRadius: BorderRadius.circular(AppTokens.radiusMd),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            _statusIsError
                                ? Icons.error_outline
                                : Icons.check_circle_outline,
                            color: _statusIsError
                                ? AppTokens.errorColor
                                : AppTokens.successFg,
                          ),
                          const SizedBox(width: AppTokens.spaceSm),
                          Expanded(
                            child: Text(
                              _statusMessage!,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: _statusIsError
                                    ? AppTokens.errorColor
                                    : AppTokens.successFg,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: AppTokens.spaceXl),
                  OutlinedButton.icon(
                    onPressed: (_isTesting || _isSaving)
                        ? null
                        : _testConnection,
                    icon: _isTesting
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.wifi_tethering_outlined),
                    label: Text(
                      _isTesting ? 'Testing connection...' : 'Test connection',
                    ),
                  ),
                  const SizedBox(height: AppTokens.spaceMd),
                  FilledButton.icon(
                    onPressed: (_isSaving || _isTesting) ? null : _saveConfig,
                    icon: _isSaving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.save_outlined),
                    label: const Text('Save AI configuration'),
                  ),
                  if (_savedConfig != null) ...[
                    const SizedBox(height: AppTokens.spaceSm),
                    TextButton.icon(
                      onPressed: (_isSaving || _isTesting)
                          ? null
                          : _clearConfig,
                      icon: const Icon(
                        Icons.delete_outline,
                        color: AppTokens.errorColor,
                      ),
                      label: const Text(
                        'Remove saved AI configuration',
                        style: TextStyle(color: AppTokens.errorColor),
                      ),
                    ),
                  ],
                ],
              ),
            ),
    );
  }

  Future<void> _testConnection() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _isTesting = true;
      _statusMessage = null;
    });
    try {
      final config = _buildValidatedConfig();
      final result = await ref
          .read(plantAiAnalyzerProvider)
          .testConnection(config);
      if (!mounted) return;
      setState(() {
        _isTesting = false;
        _statusIsError = false;
        _statusMessage = result;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isTesting = false;
        _statusIsError = true;
        _statusMessage = error is AppError
            ? error.message
            : 'Connection test failed.';
      });
    }
  }

  Future<void> _saveConfig() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _isSaving = true;
      _statusMessage = null;
    });
    try {
      final config = _buildValidatedConfig();
      await ref.read(aiConfigRepositoryProvider).saveConfig(config);
      ref.invalidate(aiConfigProvider);
      if (!mounted) return;
      _savedConfig = config;
      _apiKeyController.clear();
      setState(() {
        _isSaving = false;
        _statusIsError = false;
        _statusMessage = 'AI configuration saved securely on this device.';
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _statusIsError = true;
        _statusMessage = error is AppError
            ? error.message
            : 'Could not save AI configuration.';
      });
    }
  }

  Future<void> _clearConfig() async {
    final confirmed = await showDestructiveConfirmDialog(
      context,
      title: 'Remove AI configuration?',
      message: 'This removes your saved API endpoint, model, and key from this device.',
      confirmLabel: 'Remove',
    );
    if (!confirmed || !mounted) return;

    setState(() => _isSaving = true);
    try {
      await ref.read(aiConfigRepositoryProvider).clearConfig();
      ref.invalidate(aiConfigProvider);
      if (!mounted) return;
      _savedConfig = null;
      _apiKeyController.clear();
      _applyPresetDefaults(AiApiFormat.openAiCompatible);
      setState(() {
        _isSaving = false;
        _statusIsError = false;
        _statusMessage = 'Saved AI configuration removed.';
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _statusIsError = true;
        _statusMessage = error is AppError
            ? error.message
            : 'Could not remove AI configuration.';
      });
    }
  }
}

class _AiSetupGuideCard extends StatelessWidget {
  const _AiSetupGuideCard({required this.onApplyPreset});

  final void Function(AiApiFormat format, String endpoint, String model)?
  onApplyPreset;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppTokens.spaceLg,
              AppTokens.spaceLg,
              AppTokens.spaceLg,
              AppTokens.spaceSm,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'How to connect your AI',
                  style: theme.textTheme.titleSmall,
                ),
                const SizedBox(height: AppTokens.spaceXs),
                Text(
                  '1. Choose an API format matching your provider.\n'
                  '2. Confirm the endpoint URL and a vision-capable model.\n'
                  '3. Paste your personal API key (paid or free-tier API key from your provider portal — not a ChatGPT/Gemini web subscription login).\n'
                  '4. Tap Test connection, then Save AI configuration.',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          ExpansionTile(
            tilePadding: const EdgeInsets.symmetric(
              horizontal: AppTokens.spaceLg,
            ),
            childrenPadding: const EdgeInsets.fromLTRB(
              AppTokens.spaceLg,
              0,
              AppTokens.spaceLg,
              AppTokens.spaceMd,
            ),
            title: Text(
              'Provider examples & quick fill',
              style: theme.textTheme.titleSmall?.copyWith(
                color: AppTokens.forestPrimary,
              ),
            ),
            children: [
              _PresetExampleRow(
                title: 'OpenAI (ChatGPT API)',
                details: 'Endpoint: https://api.openai.com/v1\nModel: gpt-4o-mini\nKey: platform.openai.com/api-keys',
                onUse: onApplyPreset == null
                    ? null
                    : () => onApplyPreset!(
                        AiApiFormat.openAiCompatible,
                        'https://api.openai.com/v1',
                        'gpt-4o-mini',
                      ),
              ),
              const Divider(height: 1),
              _PresetExampleRow(
                title: 'Google Gemini API',
                details: 'Endpoint: https://generativelanguage.googleapis.com/v1beta\nModel: gemini-2.5-flash\nKey: aistudio.google.com/apikey',
                onUse: onApplyPreset == null
                    ? null
                    : () => onApplyPreset!(
                        AiApiFormat.gemini,
                        'https://generativelanguage.googleapis.com/v1beta',
                        'gemini-2.5-flash',
                      ),
              ),
              const Divider(height: 1),
              _PresetExampleRow(
                title: 'Anthropic Claude API',
                details: 'Endpoint: https://api.anthropic.com/v1\nModel: claude-3-5-sonnet-latest\nKey: console.anthropic.com',
                onUse: onApplyPreset == null
                    ? null
                    : () => onApplyPreset!(
                        AiApiFormat.anthropic,
                        'https://api.anthropic.com/v1',
                        'claude-3-5-sonnet-latest',
                      ),
              ),
              const Divider(height: 1),
              _PresetExampleRow(
                title: 'OpenRouter (multi-model gateway)',
                details: 'Endpoint: https://openrouter.ai/api/v1\nModel: openai/gpt-4o-mini\nKey: openrouter.ai/keys',
                onUse: onApplyPreset == null
                    ? null
                    : () => onApplyPreset!(
                        AiApiFormat.openAiCompatible,
                        'https://openrouter.ai/api/v1',
                        'openai/gpt-4o-mini',
                      ),
              ),
              const Divider(height: 1),
              _PresetExampleRow(
                title: 'Ollama (self-hosted, no key)',
                details: 'Endpoint: http://10.0.2.2:11434/v1 (or your LAN IP)\nModel: llava\nKey: leave blank for local hosts',
                onUse: onApplyPreset == null
                    ? null
                    : () => onApplyPreset!(
                        AiApiFormat.openAiCompatible,
                        'http://10.0.2.2:11434/v1',
                        'llava',
                      ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PresetExampleRow extends StatelessWidget {
  const _PresetExampleRow({
    required this.title,
    required this.details,
    required this.onUse,
  });

  final String title;
  final String details;
  final VoidCallback? onUse;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppTokens.spaceSm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.titleSmall),
                const SizedBox(height: 2),
                Text(details, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
          const SizedBox(width: AppTokens.spaceSm),
          TextButton(onPressed: onUse, child: const Text('Use')),
        ],
      ),
    );
  }
}
