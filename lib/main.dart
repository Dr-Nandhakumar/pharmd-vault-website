import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'routes/app_routes.dart';
import 'core/widgets/vault_assistant.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(const PharmDVaultWebsite());
}

class PharmDVaultWebsite extends StatelessWidget {
  const PharmDVaultWebsite({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pharm.D Vault Organization',
      debugShowCheckedModeBanner: false,

      theme: AppTheme.lightTheme,

      initialRoute: AppRoutes.home,

      // Keep Buddy below Navigator's Overlay so tooltips can render safely.
      routes: AppRoutes.routes.map(
        (name, pageBuilder) => MapEntry(
          name,
          (context) => VaultAssistant(child: pageBuilder(context)),
        ),
      ),

    );
  }
}
