import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'domain/repositories/membership_repository.dart';
import 'domain/repositories/user_repository.dart';
import 'presentation/providers/membership_provider.dart';
import 'presentation/providers/session_provider.dart';
import 'presentation/screens/startup_gate.dart';

class MembershipApp extends StatelessWidget {
  const MembershipApp({
    super.key,
    required this.userRepository,
    required this.membershipRepository,
  });

  final UserRepository userRepository;
  final MembershipRepository membershipRepository;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => MembershipProvider(membershipRepository),
        ),
        ChangeNotifierProvider(
          create: (_) => SessionProvider(
            userRepository: userRepository,
            membershipRepository: membershipRepository,
          ),
        ),
      ],
      child: MaterialApp(
        title: 'Membership App',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        home: const StartupGate(),
      ),
    );
  }
}
