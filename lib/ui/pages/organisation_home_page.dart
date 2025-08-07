import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_button_styles.dart';
import '../../providers/theme_provider.dart';
import '../../providers/auth_provider.dart';
import '../view_models/organisation_view_model.dart';
import '../widgets/responsive_scaffold.dart';

class OrganisationHomePage extends ConsumerStatefulWidget {
  const OrganisationHomePage({super.key});

  @override
  ConsumerState<OrganisationHomePage> createState() => _OrganisationHomePageState();
}

class _OrganisationHomePageState extends ConsumerState<OrganisationHomePage> {
  @override
  void initState() {
    super.initState();
    // ⏳ Defer fetchOrganisation after widget tree has built
    Future.microtask(() {
      ref.read(organisationViewModelProvider.notifier).fetchOrganisation("your_org_id_here");
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(organisationViewModelProvider);
    final themeMode = ref.watch(themeViewModelProvider);
    final isDarkMode = themeMode == ThemeMode.dark ||
        (themeMode == ThemeMode.system &&
            MediaQuery.of(context).platformBrightness == Brightness.dark);
    final accentColor = isDarkMode ? AppColors.darkAccent : AppColors.accent;

    return Scaffold(
      backgroundColor: isDarkMode ? Colors.black : Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Image.asset(
          'assets/logo/logo.png',
          height: 40,
          errorBuilder: (_, __, ___) =>
          const Text('Logo', style: TextStyle(fontSize: 20)),
        ),
        actions: [
          IconButton(
            tooltip: "Toggle Theme",
            icon: Icon(
              isDarkMode ? Icons.light_mode : Icons.dark_mode,
              color: accentColor,
            ),
            onPressed: () => ref.read(themeViewModelProvider.notifier).toggleTheme(),
          ),
          IconButton(
            tooltip: "Logout",
            icon: Icon(Icons.logout, color: accentColor),
            onPressed: () async {
              await ref.read(authRepositoryProvider).logout();
              if (context.mounted) context.go('/login');
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: AppSpacing.lg),
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  child: ResponsiveScaffold(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          'Organisation Dashboard 🏢',
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: isDarkMode ? Colors.white : Colors.black,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: AppSpacing.lg),

                        if (state.isLoading)
                          const CircularProgressIndicator()
                        else if (state.error != null)
                          Text(
                            '❌ Error: ${state.error}',
                            style: const TextStyle(
                              color: Colors.redAccent,
                              fontSize: 16,
                            ),
                          )
                        else if (state.organisation != null) ...[
                            Text(
                              "Name: ${state.organisation!.name}",
                              style: TextStyle(
                                fontSize: 16,
                                color: isDarkMode ? Colors.white : Colors.black,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              "Email: ${state.organisation!.contactEmail}",
                              style: TextStyle(
                                fontSize: 14,
                                color: isDarkMode ? Colors.grey[300] : Colors.grey[700],
                              ),
                            ),
                            const SizedBox(height: AppSpacing.lg),
                          ],

                        const SizedBox(height: AppSpacing.xxl),
                        OutlinedButton.icon(
                          onPressed: () {
                            context.go('/organisation-info/${state.organisation!.id}');
                          },
                          style: AppButtonStyles.outlined(accentColor),
                          icon: const Icon(Icons.info_outline),
                          label: const Text("Organisation Info"),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        OutlinedButton.icon(
                          onPressed: () {
                            // Feature logic
                          },
                          style: AppButtonStyles.outlined(accentColor),
                          icon: const Icon(Icons.add_chart),
                          label: const Text("View Reports"),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        OutlinedButton.icon(
                          onPressed: () {
                            // Feature logic
                          },
                          style: AppButtonStyles.outlined(accentColor),
                          icon: const Icon(Icons.group),
                          label: const Text("Manage Team"),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
