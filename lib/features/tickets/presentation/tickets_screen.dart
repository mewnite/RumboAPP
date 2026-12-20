import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../core/config/support_config.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../data/ticket_email_launcher.dart';

enum _TicketArea { idea, transportData, design, development, testing, other }

class TicketsScreen extends ConsumerStatefulWidget {
  const TicketsScreen({super.key});

  @override
  ConsumerState<TicketsScreen> createState() => _TicketsScreenState();
}

class _TicketsScreenState extends ConsumerState<TicketsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _messageController = TextEditingController();
  final _contactController = TextEditingController();
  _TicketArea _area = _TicketArea.idea;
  bool _openingComposer = false;

  @override
  void dispose() {
    _messageController.dispose();
    _contactController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final ticketAreas = <(_TicketArea, String)>[
      (_TicketArea.idea, l10n.ticketsAreaIdea),
      (_TicketArea.transportData, l10n.ticketsAreaTransportData),
      (_TicketArea.design, l10n.ticketsAreaDesign),
      (_TicketArea.development, l10n.ticketsAreaDevelopment),
      (_TicketArea.testing, l10n.ticketsAreaTesting),
      (_TicketArea.other, l10n.ticketsAreaOther),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(l10n.ticketsTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            Icon(
              Symbols.volunteer_activism_rounded,
              size: 40,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 12),
            Text(l10n.ticketsIntro, style: theme.textTheme.bodyLarge),
            const SizedBox(height: 20),
            Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.ticketsArea, style: theme.textTheme.titleSmall),
                  const SizedBox(height: 8),
                  Semantics(
                    button: true,
                    label: l10n.ticketsArea,
                    value: ticketAreas
                        .firstWhere((option) => option.$1 == _area)
                        .$2,
                    child: OutlinedButton(
                      key: const ValueKey('ticket-area'),
                      style: OutlinedButton.styleFrom(
                        alignment: Alignment.centerLeft,
                        foregroundColor: theme.colorScheme.onSurface,
                        minimumSize: const Size.fromHeight(56),
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () async {
                        FocusScope.of(context).unfocus();
                        final selectedArea =
                            await showModalBottomSheet<_TicketArea>(
                              context: context,
                              useRootNavigator: true,
                              backgroundColor:
                                  theme.colorScheme.surfaceContainerHigh,
                              showDragHandle: true,
                              builder: (context) => SafeArea(
                                child: ListView(
                                  shrinkWrap: true,
                                  children: [
                                    for (final option in ticketAreas)
                                      ListTile(
                                        title: Text(
                                          option.$2,
                                          style: theme.textTheme.bodyMedium
                                              ?.copyWith(
                                                color:
                                                    theme.colorScheme.onSurface,
                                              ),
                                        ),
                                        trailing: option.$1 == _area
                                            ? Icon(
                                                Icons.check,
                                                color:
                                                    theme.colorScheme.primary,
                                              )
                                            : null,
                                        onTap: () =>
                                            Navigator.of(context)
                                                .pop(option.$1),
                                      ),
                                  ],
                                ),
                              ),
                            );
                        if (selectedArea != null) {
                          setState(() => _area = selectedArea);
                        }
                      },
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              ticketAreas
                                  .firstWhere((option) => option.$1 == _area)
                                  .$2,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurface,
                              ),
                            ),
                          ),
                          Icon(
                            Icons.arrow_drop_down,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(l10n.ticketsMessage, style: theme.textTheme.titleSmall),
                  const SizedBox(height: 8),
                  TextFormField(
                    key: const ValueKey('ticket-message'),
                    controller: _messageController,
                    minLines: 5,
                    maxLines: 10,
                    maxLength: 3000,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(
                      hintText: _messageController.text.isEmpty
                          ? l10n.ticketsMessageHint
                          : null,
                    ),
                    onChanged: (_) => setState(() {}),
                    validator: (value) => value == null || value.trim().isEmpty
                        ? l10n.ticketsMessageRequired
                        : null,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l10n.ticketsContactOptional,
                    style: theme.textTheme.titleSmall,
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    key: const ValueKey('ticket-contact'),
                    controller: _contactController,
                    keyboardType: TextInputType.emailAddress,
                    autofillHints: const [AutofillHints.email],
                    decoration: InputDecoration(
                      hintText: l10n.ticketsContactHint,
                    ),
                    validator: (value) {
                      final email = value?.trim() ?? '';
                      if (email.isEmpty ||
                          RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$')
                              .hasMatch(email)) {
                        return null;
                      }
                      return l10n.ticketsContactInvalid;
                    },
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l10n.ticketsEmailDisclosure,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      key: const ValueKey('ticket-submit'),
                      onPressed: _openingComposer ? null : _openEmailComposer,
                      icon: _openingComposer
                          ? const SizedBox.square(
                              dimension: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Symbols.mail_rounded),
                      label: Text(l10n.ticketsPrepareEmail),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openEmailComposer() async {
    final l10n = AppLocalizations.of(context);
    if (!_formKey.currentState!.validate()) return;
    setState(() => _openingComposer = true);

    final uri = Uri(
      scheme: 'mailto',
      path: supportTicketEmail,
      queryParameters: {
        'subject': l10n.ticketsEmailSubject(_areaLabel(l10n)),
        'body': _emailBody(l10n),
      },
    );

    try {
      final opened = await ref
          .read(ticketEmailLauncherProvider)
          .openComposer(uri);
      if (!mounted) return;
      if (!opened) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.ticketsEmailUnavailable)));
      }
    } on Exception {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.ticketsEmailUnavailable)));
    } finally {
      if (mounted) setState(() => _openingComposer = false);
    }
  }

  String _areaLabel(AppLocalizations l10n) => switch (_area) {
    _TicketArea.idea => l10n.ticketsAreaIdea,
    _TicketArea.transportData => l10n.ticketsAreaTransportData,
    _TicketArea.design => l10n.ticketsAreaDesign,
    _TicketArea.development => l10n.ticketsAreaDevelopment,
    _TicketArea.testing => l10n.ticketsAreaTesting,
    _TicketArea.other => l10n.ticketsAreaOther,
  };

  String _emailBody(AppLocalizations l10n) {
    final contact = _contactController.text.trim();
    return [
      l10n.ticketsEmailArea(_areaLabel(l10n)),
      '',
      _messageController.text.trim(),
      if (contact.isNotEmpty) ...['', l10n.ticketsEmailContact(contact)],
    ].join('\n');
  }
}
