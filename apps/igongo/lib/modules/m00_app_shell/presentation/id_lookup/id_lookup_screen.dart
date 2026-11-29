// The super admin's ID lookup: type a person's ID (from their profile or
// their staff card), see their details fill in, pick a role and give it.
// Names are never typed here; the ID finds the one person.

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:igongo_tokens/igongo_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../shared/api/api_exception.dart';
import '../../../../shared/layout/igongo_scaffold.dart';
import '../../../../shared/screens/parts/screen_list_view.dart';
import '../../../../shared/session/session_controller.dart';
import '../../../../shared/theme/theme.dart';
import '../../../../shared/ui/button/igongo_button.dart';
import '../../../../shared/ui/card/igongo_card.dart';
import '../../../../shared/ui/toast/igongo_toast.dart';
import '../../data/id_lookup_api.dart';
import '../../domain/found_person.dart';
import '../../domain/role_option.dart';

/// The ID lookup screen for the super admin.
class IdLookupScreen extends ConsumerStatefulWidget {
  /// Creates the screen.
  const IdLookupScreen({super.key});

  @override
  ConsumerState<IdLookupScreen> createState() => _IdLookupScreenState();
}

class _IdLookupScreenState extends ConsumerState<IdLookupScreen> {
  /// The ID the super admin types.
  final _idController = TextEditingController();

  /// The person found, or null before a search and after a miss.
  FoundPerson? _person;

  /// The roles that can be given, loaded with the person.
  List<RoleOption> _roles = const [];

  /// The role picked in the list.
  String? _roleId;

  /// True while a call is running (shows a spinner, stops double taps).
  bool _busy = false;

  /// A message for the super admin when the search or the give fails.
  String? _message;

  @override
  void dispose() {
    _idController.dispose();
    super.dispose();
  }

  /// Step 1: look up the ID, then load the roles to give.
  Future<void> _find() async {
    final id = _idController.text.trim();
    setState(() {
      _busy = true;
      _message = null;
      _person = null;
    });
    try {
      final api = ref.read(apiClientProvider);
      final person = await findPersonById(api, id);
      final roles = await listRoles(api);
      if (!mounted) return;
      setState(() {
        _person = person;
        _roles = roles;
        _roleId = roles.isEmpty ? null : roles.first.id;
      });
    } on ApiException catch (e) {
      if (mounted) setState(() => _message = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Step 2: give the picked role to the person found.
  Future<void> _give() async {
    final person = _person;
    final roleId = _roleId;
    if (person == null || roleId == null) return;
    setState(() => _busy = true);
    try {
      await giveRole(ref.read(apiClientProvider), person.id, roleId);
      if (mounted) showIgongoToast(context, '${person.name} now has the role.');
    } on ApiException catch (e) {
      if (mounted) showIgongoToast(context, e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final person = _person;
    return IgongoScaffold(
      title: 'Find a person by ID',
      body: ScreenListView(
        children: [
          // Step 3: the ID field, digits only, 6 to 10 of them.
          TextField(
            controller: _idController,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(10)],
            textInputAction: TextInputAction.search,
            onSubmitted: (_) => _busy ? null : _find(),
            decoration: const InputDecoration(labelText: 'ID (6 to 10 digits)', helperText: 'Ask the person for the ID on their profile.'),
          ),
          const SizedBox(height: IgongoSpace.sm),
          IgongoButton(label: 'Find', expand: true, onPressed: _busy ? null : _find),
          if (_busy) const Padding(padding: EdgeInsets.all(IgongoSpace.md), child: Center(child: CircularProgressIndicator())),
          // Step 4: a message when the search fails (bad ID, or nobody has it).
          if (_message != null)
            Padding(
              padding: const EdgeInsets.only(top: IgongoSpace.md),
              child: Text(_message!, style: context.text.bodyMedium?.copyWith(color: p.error)),
            ),
          // Step 5: the person found, with the details filled in.
          if (person != null) ...[
            const SizedBox(height: IgongoSpace.md),
            IgongoCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(person.name.isEmpty ? 'No name yet' : person.name, style: context.text.titleMedium),
                  if (person.email.isNotEmpty) Text(person.email, style: context.text.bodySmall),
                  Text('ID ${person.displayId}', style: context.text.labelMedium?.copyWith(color: p.textMuted)),
                  Text('${person.kind} account, ${person.status}', style: context.text.labelMedium?.copyWith(color: p.textMuted)),
                ],
              ),
            ),
            const SizedBox(height: IgongoSpace.md),
            // Step 6: the role to give, then give it.
            if (_roles.isEmpty)
              Text('There are no roles to give yet. Make one in Roles & Permissions first.', style: context.text.bodyMedium)
            else ...[
              DropdownButtonFormField<String>(
                initialValue: _roleId,
                decoration: const InputDecoration(labelText: 'Role'),
                items: [for (final r in _roles) DropdownMenuItem<String>(value: r.id, child: Text(r.name))],
                onChanged: _busy ? null : (v) => setState(() => _roleId = v),
              ),
              const SizedBox(height: IgongoSpace.sm),
              IgongoButton(label: 'Give this role', expand: true, onPressed: _busy || _roleId == null ? null : _give),
            ],
          ],
        ],
      ),
    );
  }
}
