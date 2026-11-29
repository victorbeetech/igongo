// The services (offerings) of every booking module: spa, pool, museum, shop, venues,
// tables, rooms and events. Each module keeps its own offerings under its own path,
// so this file lists them all and saves each one to its module. Items are taken off
// (switched off), never deleted, so past bookings keep their names.

import '../../../shared/api/api_client.dart';

/// One booking module that sells services: its API path and its name for people.
class ServiceModule {
  /// Creates a module entry.
  const ServiceModule(this.path, this.label);

  /// The module's API path (e.g. `spa` for `/api/spa`).
  final String path;

  /// The module's name for people.
  final String label;
}

/// Every booking module that sells services, in the order the screen lists them.
const serviceModules = <ServiceModule>[
  ServiceModule('spa', 'Spa'),
  ServiceModule('pool', 'Pool'),
  ServiceModule('museum', 'Museum'),
  ServiceModule('shop', 'Shop'),
  ServiceModule('venues', 'Venues & equipment'),
  ServiceModule('tables', 'Tables & dine-in'),
  ServiceModule('rooms', 'Rooms'),
  ServiceModule('events', 'Events & conferences'),
];

/// One service (offering) with the module it belongs to.
typedef ServiceRow = ({ServiceModule module, Json offering});

/// Calls the offerings endpoints of every booking module.
class ServicesApi {
  /// Creates the calls on [_api].
  const ServicesApi(this._api);

  final ApiClient _api;

  /// Every service of every module, switched off or not (staff view).
  Future<List<ServiceRow>> all() async {
    // Step 1: ask every module at once.
    final pages = await Future.wait([for (final m in serviceModules) _api.get('/api/${m.path}/offerings?all=1')]);
    // Step 2: pair each service with its module, in the module order.
    return [
      for (var i = 0; i < serviceModules.length; i++)
        for (final o in pages[i]['items'] as List<dynamic>) (module: serviceModules[i], offering: o as Json),
    ];
  }

  /// Adds (no id) or changes (with an id) [offering] in [module].
  Future<Json> save(ServiceModule module, Json offering) => offering['id'] == null
      ? _api.post('/api/${module.path}/offerings', offering)
      : _api.send('PATCH', '/api/${module.path}/offerings/${offering['id']}', offering);
}
