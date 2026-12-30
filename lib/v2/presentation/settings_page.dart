import '../application/ai_gateway.dart';
import '../application/ai_usage.dart';
import 'material_compat.dart';
import 'storyyou_style.dart';
import 'storyyou_session.dart';

class V2SettingsPage extends StatefulWidget {
  const V2SettingsPage({super.key, required this.session});
  final StoryYouSession session;

  @override
  State<V2SettingsPage> createState() => _V2SettingsPageState();
}

class _V2SettingsPageState extends State<V2SettingsPage>
    with WidgetsBindingObserver {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _model;
  late final TextEditingController _endpoint;
  late final TextEditingController _key;
  late final TextEditingController _input;
  late final TextEditingController _output;
  late final TextEditingController _dailyCalls;
  late final TextEditingController _dailyTokens;
  late AiProvider _provider;
  late bool _dark, _extract, _json, _usage, _freeOnly;
  late double _temperature;
  late ResponseStyle _responseStyle;
  bool _showKey = false, _busy = false, _trustedEndpoint = false;
  bool? _hasKey;
  String? _notice, _error;
  List<AiModel> _models = const [];
  AiCancellation? _operation;
  int _credentialEpoch = 0;
  int _usageEpoch = 0;
  AiUsageSnapshot? _usageSnapshot;
  String? _usageError;
  bool _usageLoading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final preferences = widget.session.preferences;
    final profile = preferences.profile;
    _provider = profile?.provider ?? AiProvider.openRouter;
    _model = TextEditingController(text: profile?.model ?? 'openrouter/free');
    _endpoint = TextEditingController(
      text: profile?.provider == AiProvider.custom
          ? profile!.base.toString()
          : '',
    );
    _key = TextEditingController();
    _input = TextEditingController(text: '${preferences.inputTokenBudget}');
    _output = TextEditingController(text: '${preferences.maxOutputTokens}');
    _dailyCalls = TextEditingController(text: '${preferences.dailyCallLimit}');
    _dailyTokens = TextEditingController(
      text: '${preferences.dailyTokenLimit}',
    );
    _dark = preferences.darkMode;
    _extract = preferences.extractObservations;
    _temperature = preferences.temperature;
    _responseStyle = preferences.responseStyle;
    _json = profile?.supportsJson ?? false;
    _usage = profile?.includeStreamUsage ?? false;
    _freeOnly = profile?.freeOnly ?? true;
    _trustedEndpoint = profile?.provider == AiProvider.custom;
    _credentialStatus();
    _refreshUsage();
  }

  AiProfile _profile({bool forDiscovery = false}) {
    final previous = widget.session.preferences.profile;
    final id = previous?.provider == _provider
        ? previous!.id
        : 'primary-${_provider.name}';
    final model = _model.text.trim();
    return AiProfile(
      id: id,
      provider: _provider,
      model: forDiscovery
          ? (_provider == AiProvider.openRouter
                ? 'openrouter/free'
                : 'discovery')
          : model,
      customBaseUrl: _provider == AiProvider.custom
          ? _endpoint.text.trim()
          : null,
      freeOnly: _provider == AiProvider.openRouter && _freeOnly,
      supportsJson: _json,
      includeStreamUsage: _usage,
    );
  }

  Future<void> _credentialStatus() async {
    if (!mounted) return;
    final epoch = ++_credentialEpoch;
    bool? value;
    try {
      final profile = _profile(forDiscovery: true);
      value =
          profile.permitsCredential &&
          (await widget.session.secrets.read(profile))?.isNotEmpty == true;
    } catch (_) {
      value = null;
    }
    if (mounted && epoch == _credentialEpoch) setState(() => _hasKey = value);
  }

  Future<void> _refreshUsage() async {
    if (!mounted || widget.session.usage == null) return;
    final epoch = ++_usageEpoch;
    setState(() => _usageLoading = true);
    AiProfile? profile;
    try {
      profile = _profile(forDiscovery: true);
    } catch (_) {
      // An unfinished endpoint field does not hide the whole-app daily totals.
    }
    try {
      final snapshot = await widget.session.usage!.snapshot(profile: profile);
      if (!mounted || epoch != _usageEpoch) return;
      setState(() {
        _usageSnapshot = snapshot;
        _usageError = null;
      });
    } catch (failure) {
      if (!mounted || epoch != _usageEpoch) return;
      setState(() {
        _usageSnapshot = null;
        _usageError = safeUiError(failure);
      });
    } finally {
      if (mounted && epoch == _usageEpoch) {
        setState(() => _usageLoading = false);
      }
    }
  }

  Future<void> _repairUsage() async {
    final recovery = widget.session.usage;
    if (recovery is! AiUsageRecovery || _busy) return;
    final repair = recovery as AiUsageRecovery;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: const Text('Repair local usage history?'),
        content: const Text(
          'This clears unreadable local usage estimates and cooldowns. Provider charges and limits still apply. Your adventures, preferences and API keys are preserved.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            key: const Key('confirmUsageRepair'),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Repair history'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    await _run(() async {
      await repair.resetLedger();
      if (mounted) {
        setState(
          () => _notice =
              'Local usage history repaired. Provider usage was not reset.',
        );
      }
    });
  }

  void _providerChanged(AiProvider? provider) {
    if (provider == null) return;
    setState(() {
      _provider = provider;
      _model.text = provider == AiProvider.openRouter ? 'openrouter/free' : '';
      _key.clear();
      _freeOnly = provider == AiProvider.openRouter;
      _trustedEndpoint = false;
      _models = const [];
      _hasKey = null;
      _notice = null;
      _error = null;
    });
    _credentialStatus();
    _refreshUsage();
  }

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
      _notice = null;
    });
    try {
      await action();
    } catch (failure) {
      if (mounted) setState(() => _error = safeUiError(failure));
    } finally {
      _operation?.cancel();
      _operation = null;
      await _refreshUsage();
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    if (_provider == AiProvider.custom && !_trustedEndpoint) {
      setState(
        () => _error =
            'Confirm that you trust this endpoint to receive story context.',
      );
      return;
    }
    await _run(() async {
      final profile = _profile();
      final preferences = widget.session.preferences.copyWith(
        profile: profile,
        darkMode: _dark,
        extractObservations: _extract,
        inputTokenBudget: int.parse(_input.text),
        maxOutputTokens: int.parse(_output.text),
        temperature: _temperature,
        responseStyle: _responseStyle,
        dailyCallLimit: int.parse(_dailyCalls.text),
        dailyTokenLimit: int.parse(_dailyTokens.text),
      );
      final key = _key.text.trim();
      if (key.isNotEmpty) {
        await widget.session.secrets.write(profile, key);
        if (mounted) _key.clear();
      }
      await widget.session.savePreferences(preferences);
      await _credentialStatus();
      if (mounted) {
        setState(
          () => _notice = 'Settings saved. Your provider is used only when you request a scene or a test.',
        );
      }
    });
  }

  AiProfile? _savedProfile() {
    final saved = widget.session.preferences.profile;
    try {
      if (saved == null ||
          saved.credentialScope !=
              _profile(forDiscovery: true).credentialScope ||
          _key.text.isNotEmpty) {
        setState(
          () => _error = 'Save this provider and key before fetching models or testing the connection.',
        );
        return null;
      }
    } catch (_) {
      setState(() => _error = 'Save a valid provider configuration first.');
      return null;
    }
    return saved;
  }

  Future<void> _discover() async {
    if (_provider == AiProvider.custom && !_trustedEndpoint) {
      setState(
        () =>
            _error = 'Confirm that you trust this endpoint before connecting.',
      );
      return;
    }
    await _run(() async {
      final profile = _profile(forDiscovery: true);
      final key = _key.text.trim();
      final token = AiCancellation();
      _operation = token;
      if (key.isNotEmpty) {
        await widget.session.secrets.write(profile, key);
        if (mounted) _key.clear();
      }
      token.check();
      await _credentialStatus();
      token.check();
      final models = await widget.session.gateway.discover(profile, token);
      token.check();
      if (!mounted) return;
      setState(() {
        _models = List.unmodifiable(models.take(500));
        _notice = models.isEmpty
            ? 'No models were returned. You can still enter an exact model ID.'
            : 'Select a model below, then save your choice.';
      });
    });
  }

  Future<void> _testConnection() async {
    final profile = _savedProfile();
    if (profile == null) return;
    if (_model.text.trim() != profile.model) {
      setState(() => _error = 'Save your selected model before testing it.');
      return;
    }
    await _run(() async {
      final token = AiCancellation();
      _operation = token;
      var completed = false;
      await for (final event in widget.session.gateway.generate(
        AiRequest(
          id: widget.session.newId('connection'),
          profile: profile,
          task: AiTask.connectionTest,
          messages: [AiMessage(AiRole.user, 'Reply with OK.')],
          maxOutputTokens: 16,
          inputTokenBudget: 512,
          temperature: 0,
        ),
        token,
      )) {
        token.check();
        if (event is AiCompleted) completed = true;
      }
      token.check();
      if (!completed) throw const AiFailure(AiFailureKind.protocol);
      if (mounted) {
        setState(
          () => _notice = 'Connection successful. No adventure was changed.',
        );
      }
    });
  }

  Future<void> _removeKey() async {
    if (_hasKey != true) return;
    final AiProfile profile;
    try {
      profile = _profile(forDiscovery: true);
    } catch (failure) {
      setState(() => _error = safeUiError(failure));
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove saved API key?'),
        content: Text(
          'Remove the key for ${_providerName(profile.provider)} at ${profile.base}? '
          'You will need to enter it again before generating with this endpoint.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep key'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Remove key'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    await _run(() async {
      await widget.session.secrets.delete(profile);
      if (mounted) _key.clear();
      await _credentialStatus();
      if (mounted) {
        setState(
          () => _notice =
              'Saved key removed. Your stories are still on this device.',
        );
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      _operation?.cancel();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _operation?.cancel();
    for (final controller in [
      _model,
      _endpoint,
      _key,
      _input,
      _output,
      _dailyCalls,
      _dailyTokens,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  String _providerName(AiProvider provider) => switch (provider) {
    AiProvider.openRouter => 'OpenRouter',
    AiProvider.gemini => 'Google Gemini',
    AiProvider.groq => 'Groq',
    AiProvider.deepSeek => 'DeepSeek',
    AiProvider.custom => 'Custom compatible endpoint',
  };

  String? _integer(String? value, int min, int max) {
    final number = int.tryParse(value?.trim() ?? '');
    return number == null || number < min || number > max
        ? 'Enter a number from $min to $max.'
        : null;
  }

  Widget _usageCard() {
    final usage = _usageSnapshot;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Usage on this device',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (_usageLoading) const LinearProgressIndicator(),
            if (_usageError != null)
              Text(_usageError!, key: const Key('usageError')),
            if (usage != null) ...[
              const SizedBox(height: 8),
              Text('${aiUsageDay(usage.dayUtc)} · UTC day'),
              Text(
                'Reserved attempts: ${usage.reservedCalls}',
                key: const Key('reservedCalls'),
              ),
              Text(
                'Reserved tokens: ${usage.reservedTokens}',
                key: const Key('reservedTokens'),
              ),
              Text('Completed operations: ${usage.completedCalls}'),
              Text(
                'Failed or interrupted reserved attempts: ${usage.failedCalls}',
              ),
              Text('Active reserved attempts: ${usage.activeCalls}'),
              const SizedBox(height: 8),
              Text(
                'Provider-reported tokens: ${usage.reportedUsage.totalTokens ?? 'unknown'}',
                key: const Key('reportedTokens'),
              ),
              Text(
                'Input: ${usage.reportedUsage.inputTokens ?? 'unknown'} · Output: ${usage.reportedUsage.outputTokens ?? 'unknown'}',
              ),
              Text(
                'Reports received for ${usage.reportedUsageCalls} completed generations. Reserved attempts with unknown or incomplete usage: ${usage.unknownUsageCalls}. Actual usage may be higher.',
              ),
              if (usage.cooldownUntilUtc != null) ...[
                const SizedBox(height: 8),
                Text(
                  'Selected endpoint cooldown until ${usage.cooldownUntilUtc!.toIso8601String()} (UTC).',
                  key: const Key('usageCooldown'),
                ),
              ],
            ],
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                TextButton.icon(
                  key: const Key('refreshUsage'),
                  onPressed: _busy || _usageLoading ? null : _refreshUsage,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Refresh usage'),
                ),
                if (_usageError != null &&
                    widget.session.usage is AiUsageRecovery)
                  TextButton(
                    key: const Key('repairUsage'),
                    onPressed: _busy ? null : _repairUsage,
                    child: const Text('Repair usage history'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final visibleModels = _models
        .where(
          (model) =>
              !_freeOnly ||
              _provider != AiProvider.openRouter ||
              model.knownFree,
        )
        .toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Form(
              key: _form,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  const StoryYouSectionHeader(title: 'Your provider, your choice',
                    subtitle: 'AI connection and model', icon: Icons.auto_awesome),
                  const SizedBox(height: 8),
                  const Text(
                    'Stories are stored on this device. When you request a scene, relevant story context is sent to the provider you choose. API keys are stored securely for that provider and endpoint.',
                  ),
                  const SizedBox(height: 20),
                  DropdownButtonFormField<AiProvider>(
                    key: const Key('provider'),
                    initialValue: _provider,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'AI provider'),
                    items: AiProvider.values
                        .map(
                          (provider) => DropdownMenuItem(
                            value: provider,
                            child: Text(
                              _providerName(provider),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: _busy ? null : _providerChanged,
                  ),
                  if (_provider == AiProvider.custom) ...[
                    const SizedBox(height: 12),
                    TextFormField(
                      key: const Key('customEndpoint'),
                      controller: _endpoint,
                      enabled: !_busy,
                      keyboardType: TextInputType.url,
                      autocorrect: false,
                      decoration: const InputDecoration(
                        labelText: 'API base URL',
                        hintText: 'https://your-host.example/v1',
                      ),
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                          ? 'Enter the endpoint you trust.'
                          : null,
                      onChanged: (_) {
                        _trustedEndpoint = false;
                        _credentialStatus();
                        _refreshUsage();
                      },
                    ),
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      title: const Text(
                        'I trust this endpoint to receive my story context.',
                      ),
                      value: _trustedEndpoint,
                      onChanged: _busy
                          ? null
                          : (value) => setState(
                              () => _trustedEndpoint = value ?? false,
                            ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  TextFormField(
                    key: const Key('model'),
                    controller: _model,
                    enabled: !_busy,
                    autocorrect: false,
                    enableSuggestions: false,
                    decoration: const InputDecoration(
                      labelText: 'Model ID',
                      helperText: 'Enter an exact ID, or enter your key and fetch the model list.',
                      helperMaxLines: 4,
                    ),
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Enter a model ID.'
                        : null,
                  ),
                  if (_provider == AiProvider.openRouter)
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Only use OpenRouter free models'),
                      subtitle: const Text(
                        'Requires openrouter/free or an ID ending in :free. Provider rate limits still apply.',
                      ),
                      value: _freeOnly,
                      onChanged: _busy
                          ? null
                          : (value) => setState(() => _freeOnly = value),
                    ),
                  const SizedBox(height: 12),
                  TextFormField(
                    key: const Key('apiKey'),
                    controller: _key,
                    enabled: !_busy,
                    obscureText: !_showKey,
                    autocorrect: false,
                    enableSuggestions: false,
                    decoration: InputDecoration(
                      labelText: 'API key',
                      helperText: _hasKey == true
                          ? 'A key is saved. Leave blank to keep it.'
                          : 'Enter your key. Local unauthenticated endpoints can leave this blank.',
                      helperMaxLines: 4,
                      suffixIcon: IconButton(
                        tooltip: _showKey ? 'Hide API key' : 'Show API key',
                        onPressed: () => setState(() => _showKey = !_showKey),
                        icon: Icon(
                          _showKey ? Icons.visibility_off : Icons.visibility,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      OutlinedButton.icon(
                        key: const Key('discoverModels'),
                        onPressed: _busy ? null : _discover,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Save key and fetch models'),
                      ),
                      OutlinedButton.icon(
                        key: const Key('testConnection'),
                        onPressed: _busy ? null : _testConnection,
                        icon: const Icon(Icons.wifi_tethering),
                        label: const Text('Test connection'),
                      ),
                      if (_hasKey == true)
                        TextButton(
                          key: const Key('removeSavedKey'),
                          onPressed: _busy ? null : _removeKey,
                          child: const Text('Remove saved key'),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Fetching models securely saves an entered key for this endpoint. A connection test uses your saved model and may consume provider quota. Requests stay with your selected provider.',
                  ),
                  if (_models.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      key: ValueKey(
                        'models-${_models.map((model) => model.id).join()}-$_freeOnly',
                      ),
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Available models',
                      ),
                      items: visibleModels
                          .map(
                            (model) => DropdownMenuItem(
                              value: model.id,
                              child: Text(
                                '${model.id}${model.knownFree ? ' · Free' : ''}',
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: _busy
                          ? null
                          : (id) {
                              if (id != null) {
                                setState(() {
                                  final selected = visibleModels.firstWhere(
                                    (model) => model.id == id,
                                  );
                                  _model.text = selected.id;
                                  _json = selected.supportsJson;
                                });
                              }
                            },
                    ),
                    if (visibleModels.isEmpty)
                      const Text(
                        'No models match the free-model filter. Manual IDs remain available.',
                      ),
                  ],
                  const Divider(height: 40),
                  const StoryYouSectionHeader(title: 'Daily AI limits',
                    subtitle: 'Stay in control of your usage.', icon: Icons.speed_outlined),
                  const SizedBox(height: 8),
                  const Text(
                    'Optional limits for this app reset at midnight UTC. Enter 0 for no app limit. Your provider may have separate, lower limits.',
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    key: const Key('dailyCallLimit'),
                    controller: _dailyCalls,
                    enabled: !_busy,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Maximum daily reserved AI attempts',
                      helperText: 'Includes narration, optional extraction, connection tests and model discovery. Discovery reserves up to 10 attempts for its pages.',
                      helperMaxLines: 6,
                    ),
                    validator: (value) => _integer(value, 0, 100000),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    key: const Key('dailyTokenLimit'),
                    controller: _dailyTokens,
                    enabled: !_busy,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Maximum daily reserved tokens',
                      helperText: 'Each call reserves its estimated context plus maximum response. This is a conservative app estimate, not a provider bill.',
                      helperMaxLines: 6,
                    ),
                    validator: (value) => _integer(value, 0, 1000000000),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Limits are checked before each AI call. Failed, cancelled or interrupted calls can still consume provider quota, so their reservations are retained.',
                  ),
                  if (widget.session.usage != null) ...[
                    const SizedBox(height: 12),
                    _usageCard(),
                  ],
                  const Divider(height: 40),
                  const StoryYouSectionHeader(title: 'Reading and generation',
                    subtitle: 'Customize your story experience.', icon: Icons.tune),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Dark appearance'),
                    value: _dark,
                    onChanged: _busy
                        ? null
                        : (value) => setState(() => _dark = value),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Extract observed details'),
                    subtitle: const Text(
                      'Adds one extra AI call after narration to record observed details and relationships. Off uses one narration call.',
                    ),
                    value: _extract,
                    onChanged: _busy
                        ? null
                        : (value) => setState(() => _extract = value),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    key: const Key('inputBudget'),
                    controller: _input,
                    enabled: !_busy,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Context token budget',
                      helperText: 'Estimated locally; the provider may count tokens differently.',
                      helperMaxLines: 4,
                    ),
                    validator: (value) => _integer(value, 512, 1000000),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    key: const Key('outputTokens'),
                    controller: _output,
                    enabled: !_busy,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Maximum response tokens',
                    ),
                    validator: (value) => _integer(value, 64, 32768),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<ResponseStyle>(
                    key: const ValueKey('response-style'),
                    initialValue: _responseStyle,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Response style',
                      helperText: 'A flexible length preference, not a word limit.',
                      helperMaxLines: 2,
                    ),
                    items: [
                      for (final style in ResponseStyle.values)
                        DropdownMenuItem(value: style, child: Text(style.label)),
                    ],
                    onChanged: _busy ? null : (value) {
                      if (value != null) setState(() => _responseStyle = value);
                    },
                  ),
                  const SizedBox(height: 12),
                  Text('Creativity: ${_temperature.toStringAsFixed(1)}'),
                  Slider(
                    value: _temperature,
                    min: 0,
                    max: 2,
                    divisions: 20,
                    label: _temperature.toStringAsFixed(1),
                    onChanged: _busy
                        ? null
                        : (value) => setState(() => _temperature = value),
                  ),
                  ExpansionTile(
                    tilePadding: EdgeInsets.zero,
                    title: const Text('Provider capabilities'),
                    children: [
                      CheckboxListTile(
                        title: const Text(
                          'Model supports structured JSON output',
                        ),
                        value: _json,
                        onChanged: _busy
                            ? null
                            : (value) => setState(() => _json = value ?? false),
                      ),
                      CheckboxListTile(
                        title: const Text('Request streamed usage totals'),
                        value: _usage,
                        subtitle: const Text(
                          'Enable only when supported by this provider.',
                        ),
                        onChanged: _busy
                            ? null
                            : (value) =>
                                  setState(() => _usage = value ?? false),
                      ),
                    ],
                  ),
                  if (_busy) const LinearProgressIndicator(),
                  if (_operation != null)
                    TextButton(
                      onPressed: () => _operation?.cancel(),
                      child: const Text('Cancel provider request'),
                    ),
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Text(
                        _error!,
                        key: const Key('settingsError'),
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),
                  if (_notice != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Text(_notice!, key: const Key('settingsNotice')),
                    ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    key: const Key('saveSettings'),
                    onPressed: _busy ? null : _save,
                    icon: const Icon(Icons.check),
                    label: const Text('Save settings'),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
