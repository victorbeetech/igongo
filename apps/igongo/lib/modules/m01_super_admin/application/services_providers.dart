// Riverpod providers for the Services screen: every service and the save call.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/session/session_controller.dart';
import '../data/services_api.dart';

/// The services API, on the app's API client.
final servicesApiProvider = Provider((ref) => ServicesApi(ref.watch(apiClientProvider)));

/// Every service of every booking module, for the super admin. Reloads after sign-in changes.
final servicesProvider = FutureProvider.autoDispose<List<ServiceRow>>((ref) {
  ref.watch(sessionProvider);
  return ref.watch(servicesApiProvider).all();
});
