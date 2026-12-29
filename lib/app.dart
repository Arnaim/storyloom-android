import 'v2/composition/presentation_bootstrap.dart';
import 'v2/presentation/home_page.dart';
import 'v2/presentation/material_compat.dart';
import 'v2/presentation/storyloom_session.dart';
import 'v2/presentation/storyyou_style.dart';

/// V2 owns one runtime and a distinct database. The original application root
/// remains in legacy_app.dart for the separate legacy entry point.
class StoryloomApp extends StatefulWidget {
  const StoryloomApp({super.key, this.openSession});

  final Future<StoryloomSession> Function()? openSession;

  @override
  State<StoryloomApp> createState() => _StoryloomAppState();
}

class _StoryloomAppState extends State<StoryloomApp>
    with WidgetsBindingObserver {
  StoryloomSession? _session;
  String? _failure;
  int _attempt = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _open();
  }

  Future<void> _open() async {
    final attempt = ++_attempt;
    if (mounted) setState(() => _failure = null);
    try {
      final session = await (widget.openSession ?? openStoryloomSession)();
      if (!mounted || attempt != _attempt) {
        await session.close();
        session.dispose();
        return;
      }
      setState(() => _session = session);
    } catch (_) {
      if (mounted && attempt == _attempt) {
        setState(
          () => _failure = 'Your local library could not be opened. Retry to reconnect; saved stories will not be reset.',
        );
      }
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      _session?.engine.cancelAll();
    }
  }

  @override
  void dispose() {
    _attempt++;
    WidgetsBinding.instance.removeObserver(this);
    _session?.dispose();
    super.dispose();
  }

  Widget _app(StoryloomSession? session) => MaterialApp(
    title: 'StoryYou',
    debugShowCheckedModeBanner: false,
    theme: session?.preferences.darkMode == false
        ? StoryYouTheme.light()
        : StoryYouTheme.dark(),
    home: session != null
        ? V2HomePage(session: session)
        : Scaffold(
            body: SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Image.asset(
                        'assets/branding/logo.png',
                        width: 80,
                        height: 80,
                        errorBuilder: (_, _, _) =>
                            const Icon(Icons.auto_stories_outlined, size: 64),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        _failure == null
                            ? 'Opening your story library…'
                            : 'StoryYou could not start',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      if (_failure == null)
                        const CircularProgressIndicator()
                      else ...[
                        Text(_failure!, textAlign: TextAlign.center),
                        const SizedBox(height: 16),
                        FilledButton(
                          onPressed: _open,
                          child: const Text('Retry startup'),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
  );

  @override
  Widget build(BuildContext context) {
    final session = _session;
    return session == null
        ? _app(null)
        : ListenableBuilder(
            listenable: session,
            builder: (context, _) => _app(session),
          );
  }
}
