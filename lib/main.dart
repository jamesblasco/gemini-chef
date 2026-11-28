import 'dart:async';
import 'dart:developer' as dev;

import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'a2ui/a2ui.dart';
import 'features/cooking_session/bloc/bloc.dart';
import 'features/cooking_session/view/view.dart';
import 'firebase_options.dart';
import 'services/services.dart';
import 'theme/chef_theme.dart';

/// App Check debug token for local development across Web, iOS, macOS, and
/// Android. Pass via `--dart-define=APP_CHECK_DEBUG_TOKEN=<uuid>`.
const String kAppCheckDebugToken = String.fromEnvironment(
  'APP_CHECK_DEBUG_TOKEN',
  defaultValue: '',
);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    final hasDebugToken = kAppCheckDebugToken.trim().isNotEmpty;
    if (kDebugMode && !hasDebugToken) {
      debugPrint(
        'WARNING: APP_CHECK_DEBUG_TOKEN is empty. Pass '
        '--dart-define=APP_CHECK_DEBUG_TOKEN=<token> so Firebase AI requests '
        'pass App Check.',
      );
    }
    await FirebaseAppCheck.instance.activate(
      providerWeb: kDebugMode && hasDebugToken
          ? WebDebugProvider(debugToken: kAppCheckDebugToken)
          : null,
      providerAndroid: kDebugMode && hasDebugToken
          ? const AndroidDebugProvider(debugToken: kAppCheckDebugToken)
          : const AndroidPlayIntegrityProvider(),
      providerApple: kDebugMode && hasDebugToken
          ? const AppleDebugProvider(debugToken: kAppCheckDebugToken)
          : const AppleAppAttestWithDeviceCheckFallbackProvider(),
    );
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.macOS) {
      await FirebaseAppCheck.instance.setTokenAutoRefreshEnabled(false);
    }
  } catch (e, st) {
    dev.log('Firebase initialization warning', error: e, stackTrace: st);
  }
  runApp(const ChefGeminiApp());
}

/// Root widget for **Chef Gemini**, wiring the services and single
/// [CookingSessionCubit] from the top of the widget tree.
class ChefGeminiApp extends StatelessWidget {
  const ChefGeminiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<ImageGenerationService>(
          create: (_) => ImageGenerationService(),
          dispose: (service) => service.dispose(),
        ),
        RepositoryProvider<LiveAiService>(
          create: (_) => LiveAiService(),
          dispose: (service) => unawaited(service.dispose()),
        ),
        RepositoryProvider<ChefMessageProcessor>(
          create: (_) => ChefMessageProcessor(),
          dispose: (processor) => processor.dispose(),
        ),
      ],
      child: BlocProvider<CookingSessionCubit>(
        create: (context) => CookingSessionCubit(
          liveAiService: context.read<LiveAiService>(),
          imageService: context.read<ImageGenerationService>(),
          messageProcessor: context.read<ChefMessageProcessor>(),
        ),
        child: MaterialApp(
          title: 'Chef Gemini',
          debugShowCheckedModeBanner: false,
          theme: ChefTheme.dark(),
          home: const ChefHomeScreen(),
        ),
      ),
    );
  }
}
