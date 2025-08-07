import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kapssi/data/models/organisation.dart';
import 'package:kapssi/data/repositories/organisation_repository.dart';

import '../../providers/organisation_provider.dart';

class OrganisationState {
  final Organisation? organisation;
  final bool isLoading;
  final String? error;

  const OrganisationState({
    this.organisation,
    this.isLoading = false,
    this.error,
  });

  OrganisationState copyWith({
    Organisation? organisation,
    bool? isLoading,
    String? error,
  }) {
    return OrganisationState(
      organisation: organisation ?? this.organisation,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class OrganisationViewModel extends StateNotifier<OrganisationState> {
  final OrganisationRepository _repository;

  OrganisationViewModel(this._repository) : super(const OrganisationState());

  Future<void> fetchOrganisation(String orgId) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final org = await _repository.getOrganisationById(orgId);
      state = state.copyWith(organisation: org, isLoading: false);
    } catch (e) {
      state = state.copyWith(error: e.toString(), isLoading: false);
    }
  }
}

final organisationViewModelProvider = StateNotifierProvider.autoDispose<
    OrganisationViewModel, OrganisationState>((ref) {
  final repo = ref.read(organisationRepositoryProvider);
  return OrganisationViewModel(repo);
});
