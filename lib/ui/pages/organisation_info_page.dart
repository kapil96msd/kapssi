import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kapssi/ui/view_models/organisation_view_model.dart';

class OrganisationInfoPage extends ConsumerStatefulWidget {
  final String organisationId; // You can pass this from route

  const OrganisationInfoPage({super.key, required this.organisationId});

  @override
  ConsumerState<OrganisationInfoPage> createState() => _OrganisationInfoPageState();
}

class _OrganisationInfoPageState extends ConsumerState<OrganisationInfoPage> {
  @override
  void initState() {
    super.initState();

    // Fetch organisation data on mount
    Future.microtask(() {
      ref.read(organisationViewModelProvider.notifier).fetchOrganisation(widget.organisationId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(organisationViewModelProvider);

    if (state.isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (state.error != null) {
      return Scaffold(
        appBar: AppBar(title: const Text("Organisation Info")),
        body: Center(child: Text("❌ Error: ${state.error}")),
      );
    }

    final org = state.organisation;

    return Scaffold(
      appBar: AppBar(title: const Text("Organisation Info")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("🏢 Name: ${org?.name ?? ''}", style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text("📍 Address: ${org?.address ?? ''}"),
            const SizedBox(height: 8),
            Text("📧 Email: ${org?.contactEmail ?? ''}"),
          ],
        ),
      ),
    );
  }
}
