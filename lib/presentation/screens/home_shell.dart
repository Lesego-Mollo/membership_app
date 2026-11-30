import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/session_provider.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/show_message.dart';
import 'tabs/home_tab.dart';
import 'tabs/membership_tab.dart';
import 'tabs/upgrade_tab.dart';

enum _MenuAction { signOut, deleteProfile }

/// The signed-in layout: an app bar with a menu, and three tabs.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  static const _titles = ['Home', 'Membership', 'Upgrade Membership'];

  int _selectedIndex = 0;

  Future<void> _onMenuSelected(_MenuAction action) async {
    final session = context.read<SessionProvider>();

    switch (action) {
      case _MenuAction.signOut:
        session.signOut();
      case _MenuAction.deleteProfile:
        final confirmed = await showConfirmDialog(
          context,
          title: 'Delete your profile?',
          message:
              'This permanently deletes your profile. '
              'You will need to sign up again to use the app.',
          confirmLabel: 'Delete',
          isDestructive: true,
        );
        if (!confirmed) return;
        final success = await session.deleteProfile();
        if (!success && mounted) {
          showMessage(context, session.errorMessage ?? 'Delete failed.');
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_selectedIndex]),
        actions: [
          PopupMenuButton<_MenuAction>(
            tooltip: 'Account',
            icon: const Icon(Icons.account_circle_outlined),
            onSelected: _onMenuSelected,
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: _MenuAction.signOut,
                child: ListTile(
                  leading: Icon(Icons.logout),
                  title: Text('Sign out'),
                ),
              ),
              PopupMenuItem(
                value: _MenuAction.deleteProfile,
                child: ListTile(
                  leading: Icon(Icons.delete_outline),
                  title: Text('Delete profile'),
                ),
              ),
            ],
          ),
        ],
      ),
      // IndexedStack keeps all three tabs alive and shows one at a time.
      body: IndexedStack(
        index: _selectedIndex,
        children: const [HomeTab(), MembershipTab(), UpgradeTab()],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) =>
            setState(() => _selectedIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.card_membership_outlined),
            selectedIcon: Icon(Icons.card_membership),
            label: 'Membership',
          ),
          NavigationDestination(
            icon: Icon(Icons.upgrade_outlined),
            selectedIcon: Icon(Icons.upgrade),
            label: 'Upgrade',
          ),
        ],
      ),
    );
  }
}
