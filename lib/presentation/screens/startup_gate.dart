import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/membership_provider.dart';
import '../providers/session_provider.dart';
import 'auth/sign_in_screen.dart';
import 'home_shell.dart';

/// First screen of the app. Loads data once, then shows sign-in or the
/// home screen depending on whether someone is signed in.
class StartupGate extends StatefulWidget {
  const StartupGate({super.key});

  @override
  State<StartupGate> createState() => _StartupGateState();
}

class _StartupGateState extends State<StartupGate> {
  late final Future<void> _startup;

  @override
  void initState() {
    super.initState();
    // Started once here, not in build(), so it never runs twice.
    _startup = Future.wait([
      context.read<MembershipProvider>().load(),
      context.read<SessionProvider>().initialize(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _startup,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasError) {
          return const Scaffold(
            body: Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'The app data could not be loaded. Please restart the app.',
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          );
        }

        final isSignedIn = context.select<SessionProvider, bool>(
          (s) => s.isSignedIn,
        );
        return isSignedIn ? const HomeShell() : const SignInScreen();
      },
    );
  }
}
