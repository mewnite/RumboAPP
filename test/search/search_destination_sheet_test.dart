import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rumbo/core/theme/app_theme.dart';
import 'package:rumbo/features/map/data/connectivity_provider.dart';
import 'package:rumbo/features/search/domain/place_search_service.dart';
import 'package:rumbo/features/search/domain/search_models.dart';
import 'package:rumbo/features/search/presentation/search_controller.dart';
import 'package:rumbo/features/search/presentation/search_destination_sheet.dart';
import 'package:rumbo/l10n/generated/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TestSearchService implements PlaceSearchService {
  TestSearchService({
    this.failRemote = false,
    this.unconfirmedAddress = false,
    this.emptyResults = false,
  });

  final bool failRemote;
  final bool unconfirmedAddress;
  final bool emptyResults;
  int remoteCalls = 0;

  @override
  Future<List<SearchResult>> search({
    required String query,
    double? userLatitude,
    double? userLongitude,
    bool allowRemote = true,
    Future<void>? remoteAbortTrigger,
  }) async {
    remoteCalls++;
    if (failRemote) {
      throw RemotePlaceSearchFailure(
        cause: Exception('Error remoto simulado'),
        localResults: await searchLocal(
          query: query,
          userLatitude: userLatitude,
          userLongitude: userLongitude,
        ),
      );
    }
    if (emptyResults) return const [];
    if (unconfirmedAddress) {
      return const [
        SearchResult(
          id: 'address-unconfirmed',
          kind: SearchEntityKind.address,
          title: 'faramiñán 801',
          subtitle: 'Nuevo París, Montevideo',
          latitude: -34.8412159,
          longitude: -56.2374153,
          precision: GeoPrecision.unconfirmedDoorNumber,
          source: SearchDataSource.openStreetMap,
        ),
      ];
    }
    return [
      SearchResult(
        id: 'stop-1',
        kind: SearchEntityKind.stop,
        title: 'Av. 18 de Julio y Ejido',
        subtitle: 'Parada STM · Código 3004',
        latitude: -34.905,
        longitude: -56.191,
        precision: GeoPrecision.stopCoordinates,
        source: SearchDataSource.stmGtfsLocal,
        stopCode: '3004',
        lines: const ['14', '21', '180'],
      ),
      const SearchResult(
        id: 'addr-1',
        kind: SearchEntityKind.address,
        title: 'Av. Italia 2450',
        subtitle: 'La Blanqueada',
        latitude: -34.888,
        longitude: -56.149,
        precision: GeoPrecision.exactDoorNumber,
        source: SearchDataSource.ideUruguay,
      ),
    ];
  }

  @override
  Future<List<SearchResult>> searchLocal({
    required String query,
    double? userLatitude,
    double? userLongitude,
  }) async {
    if (emptyResults) return const [];
    return [
      SearchResult(
        id: 'stop-1',
        kind: SearchEntityKind.stop,
        title: 'Av. 18 de Julio y Ejido',
        subtitle: 'Parada STM · Código 3004',
        latitude: -34.905,
        longitude: -56.191,
        precision: GeoPrecision.stopCoordinates,
        source: SearchDataSource.stmGtfsLocal,
        stopCode: '3004',
        lines: const ['14', '21', '180'],
      ),
    ];
  }

  @override
  Future<List<SearchResult>> getRecentSearches({int limit = 10}) async {
    return const [
      SearchResult(
        id: 'rec-1',
        kind: SearchEntityKind.recentSearch,
        title: 'Tres Cruces',
        subtitle: 'Terminal y Shopping',
        latitude: -34.89,
        longitude: -56.16,
        precision: GeoPrecision.rooftopPoi,
        source: SearchDataSource.openStreetMap,
      ),
    ];
  }

  @override
  Future<void> saveRecentSearch(SearchResult result) async {}

  @override
  Future<void> clearRecentSearches() async {}
}

void main() {
  testWidgets('muestra estado vacío en vez de dejar el indicador cargando', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final searchService = TestSearchService(emptyResults: true);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          searchServiceProvider.overrideWithValue(searchService),
          networkAvailableProvider.overrideWith(
            (ref) => Stream<bool>.value(true),
          ),
        ],
        child: MaterialApp(
          locale: const Locale('es', 'UY'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: AppTheme.light(),
          home: Scaffold(
            body: SearchDestinationSheet(onDestinationSelected: (_) {}),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'calle inexistente');
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pumpAndSettle();

    expect(find.text('Sin resultados'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsNothing);
  });

  testWidgets(
    'SearchDestinationSheet muestra recientes, permite buscar y seleccionar destino',
    (tester) async {
      SharedPreferences.setMockInitialValues({
        'remote_place_search_enabled': true,
      });
      final searchService = TestSearchService();
      SearchResult? selectedResult;

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            searchServiceProvider.overrideWithValue(searchService),
            networkAvailableProvider.overrideWith(
              (ref) => Stream<bool>.value(true),
            ),
          ],
          child: MaterialApp(
            locale: const Locale('es', 'UY'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: AppTheme.light(),
            home: Scaffold(
              body: SearchDestinationSheet(
                onDestinationSelected: (result) {
                  selectedResult = result;
                },
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // 1. Debe mostrar búsqueda reciente inicialmente
      expect(find.text('Búsquedas recientes'), findsOneWidget);
      expect(find.text('Tres Cruces'), findsOneWidget);

      // 2. Escribir en el campo de búsqueda
      await tester.enterText(find.byType(TextField), '18 de Julio');
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();

      // 3. Una autorización previa habilita la búsqueda remota al escribir.
      expect(find.text('Av. 18 de Julio y Ejido'), findsOneWidget);
      expect(find.text('14'), findsOneWidget);
      expect(find.text('21'), findsOneWidget);
      expect(find.text('180'), findsOneWidget);
      expect(find.text('Av. Italia 2450'), findsOneWidget);
      expect(find.text('Dirección exacta'), findsOneWidget);
      expect(searchService.remoteCalls, 1);
      await tester.pumpAndSettle();
      expect(find.text('Buscar lugares o direcciones'), findsNothing);

      // 4. Seleccionar un destino
      await tester.tap(find.byKey(const ValueKey('search-result-stop-1')));
      await tester.pumpAndSettle();

      expect(selectedResult, isNotNull);
      expect(selectedResult!.id, 'stop-1');
      expect(selectedResult!.title, 'Av. 18 de Julio y Ejido');
    },
  );

  testWidgets(
    'mantiene visibles los resultados locales si falla la búsqueda remota',
    (tester) async {
      SharedPreferences.setMockInitialValues({
        'remote_place_search_enabled': true,
      });
      final searchService = TestSearchService(failRemote: true);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            searchServiceProvider.overrideWithValue(searchService),
            networkAvailableProvider.overrideWith(
              (ref) => Stream<bool>.value(true),
            ),
          ],
          child: MaterialApp(
            locale: const Locale('es', 'UY'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: AppTheme.light(),
            home: Scaffold(
              body: SearchDestinationSheet(onDestinationSelected: (_) {}),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'Faramiñán 801');
      await tester.pumpAndSettle();

      expect(find.text('Av. 18 de Julio y Ejido'), findsOneWidget);
      expect(find.textContaining('Error remoto simulado'), findsOneWidget);
      expect(searchService.remoteCalls, 1);
    },
  );

  testWidgets(
    'marca como aproximada una dirección cuyo número no fue confirmado',
    (tester) async {
      SharedPreferences.setMockInitialValues({
        'remote_place_search_enabled': true,
      });
      final searchService = TestSearchService(unconfirmedAddress: true);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            searchServiceProvider.overrideWithValue(searchService),
            networkAvailableProvider.overrideWith(
              (ref) => Stream<bool>.value(true),
            ),
          ],
          child: MaterialApp(
            locale: const Locale('es', 'UY'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: AppTheme.light(),
            home: Scaffold(
              body: SearchDestinationSheet(onDestinationSelected: (_) {}),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'faramiñán 801');
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();

      final result = find.byKey(
        const ValueKey('search-result-address-unconfirmed'),
      );
      expect(
        find.descendant(of: result, matching: find.text('faramiñán 801')),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: result,
          matching: find.textContaining(
            'Número no confirmado · ubicación aproximada',
          ),
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets('avisa cuando no puede confirmar una esquina', (tester) async {
    SharedPreferences.setMockInitialValues({
      'remote_place_search_enabled': true,
    });
    final searchService = TestSearchService(emptyResults: true);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          searchServiceProvider.overrideWithValue(searchService),
          networkAvailableProvider.overrideWith(
            (ref) => Stream<bool>.value(true),
          ),
        ],
        child: MaterialApp(
          locale: const Locale('es', 'UY'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: AppTheme.light(),
          home: Scaffold(
            body: SearchDestinationSheet(onDestinationSelected: (_) {}),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Rivera esquina Soca');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'No pudimos confirmar esa esquina. Revisá los nombres de ambas calles.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('pide consentimiento después de solicitar la búsqueda en línea', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final searchService = TestSearchService();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          searchServiceProvider.overrideWithValue(searchService),
          networkAvailableProvider.overrideWith(
            (ref) => Stream<bool>.value(true),
          ),
        ],
        child: MaterialApp(
          locale: const Locale('es', 'UY'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: AppTheme.light(),
          home: Scaffold(
            body: SearchDestinationSheet(onDestinationSelected: (_) {}),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Shopping Nuevo Centro');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Activá la búsqueda en línea para buscar direcciones y lugares.',
      ),
      findsOneWidget,
    );
    expect(find.text('Activar búsqueda en línea'), findsOneWidget);
    expect(searchService.remoteCalls, 0);
    await tester.tap(find.byKey(const ValueKey('search-online-places')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Habilitar y buscar'));
    await tester.pumpAndSettle();

    expect(searchService.remoteCalls, 1);
    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getBool('remote_place_search_enabled'), isTrue);
    expect(find.text('Av. Italia 2450'), findsOneWidget);
    expect(find.text('Buscar lugares o direcciones'), findsNothing);
  });

  testWidgets(
    'al cancelar el permiso sigue la búsqueda local sin reabrir el cartel',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final searchService = TestSearchService();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            searchServiceProvider.overrideWithValue(searchService),
            networkAvailableProvider.overrideWith(
              (ref) => Stream<bool>.value(true),
            ),
          ],
          child: MaterialApp(
            locale: const Locale('es', 'UY'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: AppTheme.light(),
            home: Scaffold(
              body: SearchDestinationSheet(onDestinationSelected: (_) {}),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'Shopping Nuevo Centro');
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('search-online-places')));
      await tester.pumpAndSettle();
      expect(find.text('Buscar lugares en línea'), findsOneWidget);
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'Shopping Punta Carretas');
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsNothing);
      expect(
        find.byKey(const ValueKey('search-online-places')),
        findsOneWidget,
      );
      expect(searchService.remoteCalls, 0);
    },
  );
}
