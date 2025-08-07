import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/repositories/organisation_repository.dart';

final organisationRepositoryProvider = Provider<OrganisationRepository>((ref) {
  return OrganisationRepository();
});
