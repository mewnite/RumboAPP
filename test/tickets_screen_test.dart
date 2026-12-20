import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rumbo/core/config/support_config.dart';
import 'package:rumbo/core/theme/app_theme.dart';
import 'package:rumbo/features/tickets/data/ticket_email_launcher.dart';
import 'package:rumbo/features/tickets/presentation/tickets_screen.dart';
import 'package:rumbo/l10n/generated/app_localizations.dart';

void main() {
  testWidgets('ticket category options are readable when the menu opens', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          locale: const Locale('es', 'UY'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: AppTheme.dark(),
          home: const TicketsScreen(),
        ),
      ),
    );

    await tester.tap(find.byKey(const ValueKey('ticket-area')));
    await tester.pumpAndSettle();

    final option = find.text('Diseño y accesibilidad');
    expect(option, findsOneWidget);
    expect(
      tester.widget<Text>(option).style?.color,
      AppTheme.darkColorScheme.onSurface,
    );

    await tester.tap(option);
    await tester.pumpAndSettle();

    expect(find.text('Diseño y accesibilidad'), findsOneWidget);
  });

  testWidgets('message placeholder disappears as soon as text is entered', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          locale: const Locale('es', 'UY'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: AppTheme.light(),
          home: const TicketsScreen(),
        ),
      ),
    );

    expect(find.text('¿Qué te gustaría mejorar o aportar?'), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey('ticket-message')),
      'Una mejora para probar',
    );
    await tester.pump();

    expect(find.text('¿Qué te gustaría mejorar o aportar?'), findsNothing);
    expect(find.text('Una mejora para probar'), findsOneWidget);
  });

  testWidgets('prepares a reviewable mail draft from the collaboration form', (
    tester,
  ) async {
    final launcher = _FakeTicketEmailLauncher();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [ticketEmailLauncherProvider.overrideWithValue(launcher)],
        child: MaterialApp(
          locale: const Locale('es', 'UY'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: AppTheme.light(),
          home: const TicketsScreen(),
        ),
      ),
    );

    await tester.enterText(
      find.byKey(const ValueKey('ticket-message')),
      'Puedo ayudar a validar recorridos en mi barrio.',
    );
    await tester.enterText(
      find.byKey(const ValueKey('ticket-contact')),
      'persona@example.com',
    );
    await tester.ensureVisible(find.byKey(const ValueKey('ticket-submit')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('ticket-submit')));
    await tester.pumpAndSettle();

    expect(launcher.opened, isNotNull);
    expect(launcher.opened!.scheme, 'mailto');
    expect(launcher.opened!.path, supportTicketEmail);
    expect(
      launcher.opened!.queryParameters['subject'],
      contains('Idea o mejora'),
    );
    expect(
      launcher.opened!.queryParameters['body'],
      contains('Puedo ayudar a validar recorridos en mi barrio.'),
    );
    expect(
      launcher.opened!.queryParameters['body'],
      contains('persona@example.com'),
    );
  });

  testWidgets('requires a message before opening the mail app', (tester) async {
    final launcher = _FakeTicketEmailLauncher();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [ticketEmailLauncherProvider.overrideWithValue(launcher)],
        child: MaterialApp(
          locale: const Locale('es', 'UY'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: AppTheme.light(),
          home: const TicketsScreen(),
        ),
      ),
    );

    await tester.ensureVisible(find.byKey(const ValueKey('ticket-submit')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('ticket-submit')));
    await tester.pumpAndSettle();

    expect(find.text('Contanos brevemente tu propuesta.'), findsOneWidget);
    expect(launcher.opened, isNull);
  });
}

class _FakeTicketEmailLauncher implements TicketEmailLauncher {
  Uri? opened;

  @override
  Future<bool> openComposer(Uri uri) async {
    opened = uri;
    return true;
  }
}
