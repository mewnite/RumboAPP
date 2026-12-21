import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('es', 'UY'),
    Locale('es'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In es_UY, this message translates to:
  /// **'Rumbo'**
  String get appTitle;

  /// No description provided for @appSlogan.
  ///
  /// In es_UY, this message translates to:
  /// **'Tu ciudad, en movimiento.'**
  String get appSlogan;

  /// No description provided for @privacyMessage.
  ///
  /// In es_UY, this message translates to:
  /// **'Sin anuncios. Sin rastreadores.'**
  String get privacyMessage;

  /// No description provided for @privacyTitle.
  ///
  /// In es_UY, this message translates to:
  /// **'Privacidad y datos'**
  String get privacyTitle;

  /// No description provided for @privacyNetworkTitle.
  ///
  /// In es_UY, this message translates to:
  /// **'Datos que salen del dispositivo'**
  String get privacyNetworkTitle;

  /// No description provided for @privacyMapTitle.
  ///
  /// In es_UY, this message translates to:
  /// **'Mapa'**
  String get privacyMapTitle;

  /// No description provided for @privacyMapBody.
  ///
  /// In es_UY, this message translates to:
  /// **'Las solicitudes de estilos y teselas permiten al proveedor inferir la zona aproximada visible; Rumbo no adjunta tu coordenada GPS.'**
  String get privacyMapBody;

  /// No description provided for @privacyTransitTitle.
  ///
  /// In es_UY, this message translates to:
  /// **'Transporte'**
  String get privacyTransitTitle;

  /// No description provided for @privacyTransitBody.
  ///
  /// In es_UY, this message translates to:
  /// **'La app consulta {source} para descargar el feed y, si activás los buses en vivo, actualizar posiciones y ETA al abrir una parada o un viaje. No incluye tu ubicación precisa.'**
  String privacyTransitBody(String source);

  /// No description provided for @privacySearchTitle.
  ///
  /// In es_UY, this message translates to:
  /// **'Búsqueda de lugares en línea'**
  String get privacySearchTitle;

  /// No description provided for @privacySearchBody.
  ///
  /// In es_UY, this message translates to:
  /// **'Cuando activás la búsqueda en línea, cada texto que buscás se envía al servicio de lugares. El proveedor ve la consulta y la IP de conexión; tu ubicación GPS no se envía.'**
  String get privacySearchBody;

  /// No description provided for @privacyLiveTitle.
  ///
  /// In es_UY, this message translates to:
  /// **'Buses en vivo'**
  String get privacyLiveTitle;

  /// No description provided for @privacyLiveBody.
  ///
  /// In es_UY, this message translates to:
  /// **'Si lo activás, Rumbo consulta el proxy configurado para actualizar posiciones mientras el mapa está visible y arribos al abrir una parada o un viaje.'**
  String get privacyLiveBody;

  /// No description provided for @privacyIpNotice.
  ///
  /// In es_UY, this message translates to:
  /// **'Cualquier servicio conectado recibe la dirección IP necesaria para responder. La ubicación precisa del dispositivo no se envía.'**
  String get privacyIpNotice;

  /// No description provided for @privacyLocalTitle.
  ///
  /// In es_UY, this message translates to:
  /// **'Datos que no salen del dispositivo'**
  String get privacyLocalTitle;

  /// No description provided for @privacyLocalGpsTitle.
  ///
  /// In es_UY, this message translates to:
  /// **'Ubicación GPS'**
  String get privacyLocalGpsTitle;

  /// No description provided for @privacyLocalGpsBody.
  ///
  /// In es_UY, this message translates to:
  /// **'Se procesa localmente para centrar el mapa, buscar paradas y, durante un viaje activo iniciado por vos, calcular avisos de bajada.'**
  String get privacyLocalGpsBody;

  /// No description provided for @privacyLocalDataTitle.
  ///
  /// In es_UY, this message translates to:
  /// **'Tus datos guardados'**
  String get privacyLocalDataTitle;

  /// No description provided for @privacyLocalDataBody.
  ///
  /// In es_UY, this message translates to:
  /// **'Favoritos, Casa y Trabajo, búsquedas recientes y el origen/destino del planificador se guardan localmente. La búsqueda en línea envía el texto solo después de habilitarla y aceptar el consentimiento inicial.'**
  String get privacyLocalDataBody;

  /// No description provided for @privacyControlsTitle.
  ///
  /// In es_UY, this message translates to:
  /// **'Controles'**
  String get privacyControlsTitle;

  /// No description provided for @privacyLiveSwitchTitle.
  ///
  /// In es_UY, this message translates to:
  /// **'Mostrar buses en vivo'**
  String get privacyLiveSwitchTitle;

  /// No description provided for @privacyLiveSwitchDescription.
  ///
  /// In es_UY, this message translates to:
  /// **'Al apagarlo se detienen las consultas y se quitan los buses del mapa y los arribos.'**
  String get privacyLiveSwitchDescription;

  /// No description provided for @privacyClearButton.
  ///
  /// In es_UY, this message translates to:
  /// **'Borrar mis datos locales'**
  String get privacyClearButton;

  /// No description provided for @privacyClearConfirmTitle.
  ///
  /// In es_UY, this message translates to:
  /// **'¿Borrar tus datos locales?'**
  String get privacyClearConfirmTitle;

  /// No description provided for @privacyClearConfirmBody.
  ///
  /// In es_UY, this message translates to:
  /// **'Se borrarán favoritos, lugares guardados, búsquedas recientes y la caché del mapa. Los datos de transporte no se borrarán.'**
  String get privacyClearConfirmBody;

  /// No description provided for @privacyClearSuccess.
  ///
  /// In es_UY, this message translates to:
  /// **'Se borraron tus datos locales.'**
  String get privacyClearSuccess;

  /// No description provided for @privacyClearFailed.
  ///
  /// In es_UY, this message translates to:
  /// **'No se pudieron borrar todos los datos locales.'**
  String get privacyClearFailed;

  /// No description provided for @privacyAboutTitle.
  ///
  /// In es_UY, this message translates to:
  /// **'Acerca de y atribuciones'**
  String get privacyAboutTitle;

  /// No description provided for @privacyAttributionTitle.
  ///
  /// In es_UY, this message translates to:
  /// **'Datos del mapa y transporte'**
  String get privacyAttributionTitle;

  /// No description provided for @privacyDagTodo.
  ///
  /// In es_UY, this message translates to:
  /// **'TODO: confirmar el texto exacto de atribución exigido por la Licencia de Datos Abiertos – Uruguay antes de publicar.'**
  String get privacyDagTodo;

  /// No description provided for @privacyFontTitle.
  ///
  /// In es_UY, this message translates to:
  /// **'Tipografía Inter'**
  String get privacyFontTitle;

  /// No description provided for @privacyFontBody.
  ///
  /// In es_UY, this message translates to:
  /// **'Inter se distribuye con su licencia SIL Open Font License (OFL) y se incluye como archivo local.'**
  String get privacyFontBody;

  /// No description provided for @privacyLicensesButton.
  ///
  /// In es_UY, this message translates to:
  /// **'Ver licencias de código abierto'**
  String get privacyLicensesButton;

  /// No description provided for @privacyConfiguredSource.
  ///
  /// In es_UY, this message translates to:
  /// **'la fuente de transporte configurada'**
  String get privacyConfiguredSource;

  /// No description provided for @navigationMap.
  ///
  /// In es_UY, this message translates to:
  /// **'Mapa'**
  String get navigationMap;

  /// No description provided for @navigationFavorites.
  ///
  /// In es_UY, this message translates to:
  /// **'Favoritos'**
  String get navigationFavorites;

  /// No description provided for @navigationSettings.
  ///
  /// In es_UY, this message translates to:
  /// **'Ajustes'**
  String get navigationSettings;

  /// No description provided for @mapScreenTitle.
  ///
  /// In es_UY, this message translates to:
  /// **'Mapa'**
  String get mapScreenTitle;

  /// No description provided for @mapEmptyTitle.
  ///
  /// In es_UY, this message translates to:
  /// **'Tu ciudad te espera'**
  String get mapEmptyTitle;

  /// No description provided for @mapEmptyBody.
  ///
  /// In es_UY, this message translates to:
  /// **'Pronto vas a poder explorar el transporte público de Montevideo.'**
  String get mapEmptyBody;

  /// No description provided for @mapSearchPlaceholder.
  ///
  /// In es_UY, this message translates to:
  /// **'¿A dónde vamos?'**
  String get mapSearchPlaceholder;

  /// No description provided for @mapSearchTitle.
  ///
  /// In es_UY, this message translates to:
  /// **'Buscar un destino'**
  String get mapSearchTitle;

  /// No description provided for @comingSoon.
  ///
  /// In es_UY, this message translates to:
  /// **'Próximamente'**
  String get comingSoon;

  /// No description provided for @actionClose.
  ///
  /// In es_UY, this message translates to:
  /// **'Cerrar'**
  String get actionClose;

  /// No description provided for @actionCancel.
  ///
  /// In es_UY, this message translates to:
  /// **'Ahora no'**
  String get actionCancel;

  /// No description provided for @actionRetry.
  ///
  /// In es_UY, this message translates to:
  /// **'Reintentar'**
  String get actionRetry;

  /// No description provided for @mapLoading.
  ///
  /// In es_UY, this message translates to:
  /// **'Cargando el mapa'**
  String get mapLoading;

  /// No description provided for @mapErrorTitle.
  ///
  /// In es_UY, this message translates to:
  /// **'No se pudo cargar el mapa'**
  String get mapErrorTitle;

  /// No description provided for @mapErrorBody.
  ///
  /// In es_UY, this message translates to:
  /// **'Revisá tu conexión e intentá de nuevo.'**
  String get mapErrorBody;

  /// No description provided for @mapOffline.
  ///
  /// In es_UY, this message translates to:
  /// **'Sin conexión. Se usarán las teselas disponibles en caché.'**
  String get mapOffline;

  /// No description provided for @mapAttributionButton.
  ///
  /// In es_UY, this message translates to:
  /// **'Información y atribución del mapa'**
  String get mapAttributionButton;

  /// No description provided for @mapAttributionShort.
  ///
  /// In es_UY, this message translates to:
  /// **'© OpenStreetMap contributors · © OpenMapTiles · OpenFreeMap'**
  String get mapAttributionShort;

  /// No description provided for @mapAttributionTitle.
  ///
  /// In es_UY, this message translates to:
  /// **'Datos del mapa'**
  String get mapAttributionTitle;

  /// No description provided for @mapAttributionDetails.
  ///
  /// In es_UY, this message translates to:
  /// **'Mapa de OpenFreeMap con datos de OpenStreetMap y OpenMapTiles. La búsqueda de lugares usa OpenStreetMap/Nominatim. Las solicitudes de teselas muestran al proveedor el área aproximada que se está viendo.'**
  String get mapAttributionDetails;

  /// No description provided for @mapLocationPrivacy.
  ///
  /// In es_UY, this message translates to:
  /// **'La ubicación precisa se procesa en este dispositivo y Rumbo no la guarda ni la envía a un servidor. Al recentrar, el proveedor puede inferir la zona aproximada por las teselas solicitadas.'**
  String get mapLocationPrivacy;

  /// No description provided for @nearbyBuses.
  ///
  /// In es_UY, this message translates to:
  /// **'Próximos ómnibus'**
  String get nearbyBuses;

  /// No description provided for @mapStopsAndBuses.
  ///
  /// In es_UY, this message translates to:
  /// **'Próximos ómnibus'**
  String get mapStopsAndBuses;

  /// No description provided for @mapStopsNearby.
  ///
  /// In es_UY, this message translates to:
  /// **'Paradas cercanas'**
  String get mapStopsNearby;

  /// No description provided for @mapStopRouteCount.
  ///
  /// In es_UY, this message translates to:
  /// **'{count, plural, =1{1 línea} other{{count} líneas}}'**
  String mapStopRouteCount(int count);

  /// No description provided for @mapStopNoRoutes.
  ///
  /// In es_UY, this message translates to:
  /// **'No hay líneas asociadas en el horario.'**
  String get mapStopNoRoutes;

  /// No description provided for @mapStopExpandRoutes.
  ///
  /// In es_UY, this message translates to:
  /// **'Ver variantes de línea'**
  String get mapStopExpandRoutes;

  /// No description provided for @mapStopCollapseRoutes.
  ///
  /// In es_UY, this message translates to:
  /// **'Ocultar variantes'**
  String get mapStopCollapseRoutes;

  /// No description provided for @stopDetailCode.
  ///
  /// In es_UY, this message translates to:
  /// **'Código: {code}'**
  String stopDetailCode(String code);

  /// No description provided for @stopDetailRoutes.
  ///
  /// In es_UY, this message translates to:
  /// **'Líneas que pasan'**
  String get stopDetailRoutes;

  /// No description provided for @stopDetailArrivals.
  ///
  /// In es_UY, this message translates to:
  /// **'Próximos ómnibus'**
  String get stopDetailArrivals;

  /// No description provided for @stopArrivalGpsLegend.
  ///
  /// In es_UY, this message translates to:
  /// **'El símbolo ✓ indica que la respuesta incluye ubicación GPS y la variante GTFS sirve esta parada. La llegada es estimada y puede variar.'**
  String get stopArrivalGpsLegend;

  /// No description provided for @stopArrivalGpsRouteMatched.
  ///
  /// In es_UY, this message translates to:
  /// **'GPS informado · esta variante pasa por aquí'**
  String get stopArrivalGpsRouteMatched;

  /// No description provided for @stopArrivalApiGpsMinutes.
  ///
  /// In es_UY, this message translates to:
  /// **'Llega en {minutes} min · API STM + GPS (estimado)'**
  String stopArrivalApiGpsMinutes(int minutes);

  /// No description provided for @stopArrivalApiLoading.
  ///
  /// In es_UY, this message translates to:
  /// **'Consultando arribos en vivo…'**
  String get stopArrivalApiLoading;

  /// No description provided for @stopArrivalApiUnavailable.
  ///
  /// In es_UY, this message translates to:
  /// **'No se pudo consultar la API; se muestran GPS disponible y horarios.'**
  String get stopArrivalApiUnavailable;

  /// No description provided for @stopDetailOffline.
  ///
  /// In es_UY, this message translates to:
  /// **'Sin conexión. Los horarios disponibles pueden estar desactualizados.'**
  String get stopDetailOffline;

  /// No description provided for @stopDetailError.
  ///
  /// In es_UY, this message translates to:
  /// **'No se pudo cargar el detalle: {message}'**
  String stopDetailError(String message);

  /// No description provided for @stopDetailNoService.
  ///
  /// In es_UY, this message translates to:
  /// **'No hay servicio programado para hoy.'**
  String get stopDetailNoService;

  /// No description provided for @stopArrivalEstimated.
  ///
  /// In es_UY, this message translates to:
  /// **'{minutes} min · estimado'**
  String stopArrivalEstimated(int minutes);

  /// No description provided for @stopArrivalLiveEstimated.
  ///
  /// In es_UY, this message translates to:
  /// **'≈ {minutes} min · en vivo, estimado'**
  String stopArrivalLiveEstimated(int minutes);

  /// No description provided for @stopFavoriteComingSoon.
  ///
  /// In es_UY, this message translates to:
  /// **'Favorito · Próximamente'**
  String get stopFavoriteComingSoon;

  /// No description provided for @stopHowToGetThere.
  ///
  /// In es_UY, this message translates to:
  /// **'Cómo llegar'**
  String get stopHowToGetThere;

  /// No description provided for @mapNoStops.
  ///
  /// In es_UY, this message translates to:
  /// **'No encontramos paradas a menos de 1,5 km. Activá tu ubicación o acercá el mapa.'**
  String get mapNoStops;

  /// No description provided for @mapLiveSection.
  ///
  /// In es_UY, this message translates to:
  /// **'Ómnibus en vivo'**
  String get mapLiveSection;

  /// No description provided for @mapLiveBusCount.
  ///
  /// In es_UY, this message translates to:
  /// **'Ómnibus en el mapa: {count}'**
  String mapLiveBusCount(int count);

  /// No description provided for @mapLiveNotConfigured.
  ///
  /// In es_UY, this message translates to:
  /// **'El tiempo real no está conectado en esta instalación.'**
  String get mapLiveNotConfigured;

  /// No description provided for @mapLiveLoading.
  ///
  /// In es_UY, this message translates to:
  /// **'Consultando ómnibus en vivo…'**
  String get mapLiveLoading;

  /// No description provided for @mapLiveNeedsTrip.
  ///
  /// In es_UY, this message translates to:
  /// **'Indicá origen y destino para ver en vivo los ómnibus que te sirven.'**
  String get mapLiveNeedsTrip;

  /// No description provided for @mapLiveEmpty.
  ///
  /// In es_UY, this message translates to:
  /// **'El STM no reporta ómnibus en vivo cerca de este punto.'**
  String get mapLiveEmpty;

  /// No description provided for @mapLiveServiceDown.
  ///
  /// In es_UY, this message translates to:
  /// **'El servicio de ómnibus en vivo no está disponible.'**
  String get mapLiveServiceDown;

  /// No description provided for @mapRouteShapeUnavailable.
  ///
  /// In es_UY, this message translates to:
  /// **'El feed GTFS no trae un trazado válido para esta variante.'**
  String get mapRouteShapeUnavailable;

  /// No description provided for @mapBusAge.
  ///
  /// In es_UY, this message translates to:
  /// **'hace {seconds} s'**
  String mapBusAge(int seconds);

  /// No description provided for @mapBusCompany.
  ///
  /// In es_UY, this message translates to:
  /// **'Empresa: {company}'**
  String mapBusCompany(String company);

  /// No description provided for @mapBusVehicle.
  ///
  /// In es_UY, this message translates to:
  /// **'Vehículo: {vehicle}'**
  String mapBusVehicle(int vehicle);

  /// No description provided for @mapBusVariant.
  ///
  /// In es_UY, this message translates to:
  /// **'Variante: {variant}'**
  String mapBusVariant(int variant);

  /// No description provided for @mapBusDestinationUnavailable.
  ///
  /// In es_UY, this message translates to:
  /// **'Destino no informado por STM'**
  String get mapBusDestinationUnavailable;

  /// No description provided for @mapBusGpsLive.
  ///
  /// In es_UY, this message translates to:
  /// **'GPS en vivo · {speed} km/h'**
  String mapBusGpsLive(String speed);

  /// No description provided for @mapBusGpsStale.
  ///
  /// In es_UY, this message translates to:
  /// **'GPS antiguo · última transmisión hace {seconds} s'**
  String mapBusGpsStale(int seconds);

  /// No description provided for @mapBusEtaUnavailable.
  ///
  /// In es_UY, this message translates to:
  /// **'Estimación de llegada no disponible'**
  String get mapBusEtaUnavailable;

  /// No description provided for @mapBusFollow.
  ///
  /// In es_UY, this message translates to:
  /// **'Seguir ómnibus'**
  String get mapBusFollow;

  /// No description provided for @mapBusStopFollowing.
  ///
  /// In es_UY, this message translates to:
  /// **'Dejar de seguir'**
  String get mapBusStopFollowing;

  /// No description provided for @mapLiveError.
  ///
  /// In es_UY, this message translates to:
  /// **'No se pudo actualizar el tiempo real: {message}'**
  String mapLiveError(String message);

  /// No description provided for @mapLiveUpdated.
  ///
  /// In es_UY, this message translates to:
  /// **'Recibido a las {time}'**
  String mapLiveUpdated(String time);

  /// No description provided for @mapStopsLoading.
  ///
  /// In es_UY, this message translates to:
  /// **'Cargando paradas y recorridos oficiales…'**
  String get mapStopsLoading;

  /// No description provided for @mapStopsError.
  ///
  /// In es_UY, this message translates to:
  /// **'No se pudieron consultar las paradas: {message}'**
  String mapStopsError(String message);

  /// No description provided for @mapRoutesLoading.
  ///
  /// In es_UY, this message translates to:
  /// **'Buscando líneas y recorridos…'**
  String get mapRoutesLoading;

  /// No description provided for @mapRoutesError.
  ///
  /// In es_UY, this message translates to:
  /// **'No se pudieron consultar las líneas: {message}'**
  String mapRoutesError(String message);

  /// No description provided for @mapRouteNoVariants.
  ///
  /// In es_UY, this message translates to:
  /// **'No hay variantes de recorrido para esta línea.'**
  String get mapRouteNoVariants;

  /// No description provided for @mapRouteNoGeometry.
  ///
  /// In es_UY, this message translates to:
  /// **'El feed no incluye la geometría de este recorrido.'**
  String get mapRouteNoGeometry;

  /// No description provided for @mapRouteShowOnMap.
  ///
  /// In es_UY, this message translates to:
  /// **'Ver recorrido en el mapa'**
  String get mapRouteShowOnMap;

  /// No description provided for @mapFeedLoading.
  ///
  /// In es_UY, this message translates to:
  /// **'Descargando y preparando los datos oficiales…'**
  String get mapFeedLoading;

  /// No description provided for @mapFeedProgress.
  ///
  /// In es_UY, this message translates to:
  /// **'Preparando datos para planificar: {progress}%'**
  String mapFeedProgress(int progress);

  /// No description provided for @mapFeedDemoOnly.
  ///
  /// In es_UY, this message translates to:
  /// **'La muestra de prueba no contiene recorridos reales.'**
  String get mapFeedDemoOnly;

  /// No description provided for @mapFeedError.
  ///
  /// In es_UY, this message translates to:
  /// **'No se pudieron cargar los datos oficiales: {message}'**
  String mapFeedError(String message);

  /// No description provided for @mapFeedUnknownError.
  ///
  /// In es_UY, this message translates to:
  /// **'Revisá la conexión e intentá actualizar de nuevo.'**
  String get mapFeedUnknownError;

  /// No description provided for @mapFeedProxyHint.
  ///
  /// In es_UY, this message translates to:
  /// **'La app usa el servicio de Rumbo para cargar datos oficiales. Si no responde, reintentá más tarde.'**
  String get mapFeedProxyHint;

  /// No description provided for @locationRecenter.
  ///
  /// In es_UY, this message translates to:
  /// **'Usar mi ubicación'**
  String get locationRecenter;

  /// No description provided for @locationRationaleTitle.
  ///
  /// In es_UY, this message translates to:
  /// **'Usar tu ubicación'**
  String get locationRationaleTitle;

  /// No description provided for @locationRationaleBody.
  ///
  /// In es_UY, this message translates to:
  /// **'Rumbo la usa para centrar el mapa y planificar desde donde estás. La ubicación se procesa en este dispositivo y no se guarda. El proveedor de mapas puede inferir la zona aproximada por las teselas que se solicitan.'**
  String get locationRationaleBody;

  /// No description provided for @locationRationaleContinue.
  ///
  /// In es_UY, this message translates to:
  /// **'Continuar'**
  String get locationRationaleContinue;

  /// No description provided for @locationPermissionDenied.
  ///
  /// In es_UY, this message translates to:
  /// **'Sin permiso, el mapa sigue disponible desde Montevideo.'**
  String get locationPermissionDenied;

  /// No description provided for @locationPermissionDeniedForever.
  ///
  /// In es_UY, this message translates to:
  /// **'El permiso está bloqueado en los ajustes del sistema.'**
  String get locationPermissionDeniedForever;

  /// No description provided for @locationServiceDisabled.
  ///
  /// In es_UY, this message translates to:
  /// **'Los servicios de ubicación están desactivados.'**
  String get locationServiceDisabled;

  /// No description provided for @locationError.
  ///
  /// In es_UY, this message translates to:
  /// **'No pudimos obtener tu ubicación. Probá de nuevo.'**
  String get locationError;

  /// No description provided for @locationTimeout.
  ///
  /// In es_UY, this message translates to:
  /// **'La señal tardó demasiado. Revisá la ubicación y volvé a intentar.'**
  String get locationTimeout;

  /// No description provided for @locationFixStale.
  ///
  /// In es_UY, this message translates to:
  /// **'La ubicación recibida era antigua. Volvé a intentar.'**
  String get locationFixStale;

  /// No description provided for @locationFixInvalid.
  ///
  /// In es_UY, this message translates to:
  /// **'No pudimos validar la ubicación. Volvé a intentar.'**
  String get locationFixInvalid;

  /// No description provided for @locationRetry.
  ///
  /// In es_UY, this message translates to:
  /// **'Reintentar'**
  String get locationRetry;

  /// No description provided for @locationOpenSettings.
  ///
  /// In es_UY, this message translates to:
  /// **'Abrir ajustes'**
  String get locationOpenSettings;

  /// No description provided for @locationEnableService.
  ///
  /// In es_UY, this message translates to:
  /// **'Activar ubicación'**
  String get locationEnableService;

  /// No description provided for @mapLogoSemanticLabel.
  ///
  /// In es_UY, this message translates to:
  /// **'Símbolo provisional de Rumbo'**
  String get mapLogoSemanticLabel;

  /// No description provided for @favoritesScreenTitle.
  ///
  /// In es_UY, this message translates to:
  /// **'Favoritos'**
  String get favoritesScreenTitle;

  /// No description provided for @favoritesEmptyTitle.
  ///
  /// In es_UY, this message translates to:
  /// **'Todavía no guardaste favoritos'**
  String get favoritesEmptyTitle;

  /// No description provided for @favoritesEmptyBody.
  ///
  /// In es_UY, this message translates to:
  /// **'Guardá paradas o líneas desde el mapa y definí Casa y Trabajo para llegar más rápido.'**
  String get favoritesEmptyBody;

  /// No description provided for @favoritesLoading.
  ///
  /// In es_UY, this message translates to:
  /// **'Cargando favoritos…'**
  String get favoritesLoading;

  /// No description provided for @favoritesLoadErrorTitle.
  ///
  /// In es_UY, this message translates to:
  /// **'No se pudieron cargar tus favoritos'**
  String get favoritesLoadErrorTitle;

  /// No description provided for @favoritesLoadErrorBody.
  ///
  /// In es_UY, this message translates to:
  /// **'Revisá el almacenamiento del dispositivo e intentá de nuevo.'**
  String get favoritesLoadErrorBody;

  /// No description provided for @favoritesPlacesSection.
  ///
  /// In es_UY, this message translates to:
  /// **'Lugares'**
  String get favoritesPlacesSection;

  /// No description provided for @favoritesStopsSection.
  ///
  /// In es_UY, this message translates to:
  /// **'Paradas'**
  String get favoritesStopsSection;

  /// No description provided for @favoritesLinesSection.
  ///
  /// In es_UY, this message translates to:
  /// **'Líneas'**
  String get favoritesLinesSection;

  /// No description provided for @favoritesHome.
  ///
  /// In es_UY, this message translates to:
  /// **'Casa'**
  String get favoritesHome;

  /// No description provided for @favoritesWork.
  ///
  /// In es_UY, this message translates to:
  /// **'Trabajo'**
  String get favoritesWork;

  /// No description provided for @favoritesPlaceNotSet.
  ///
  /// In es_UY, this message translates to:
  /// **'Todavía sin definir'**
  String get favoritesPlaceNotSet;

  /// No description provided for @favoritesDefine.
  ///
  /// In es_UY, this message translates to:
  /// **'Definir'**
  String get favoritesDefine;

  /// No description provided for @favoritesDefinePlace.
  ///
  /// In es_UY, this message translates to:
  /// **'Definir {name}'**
  String favoritesDefinePlace(String name);

  /// No description provided for @favoritesEmptyStops.
  ///
  /// In es_UY, this message translates to:
  /// **'Todavía no guardaste paradas. Abrí una parada en el mapa y tocá el corazón.'**
  String get favoritesEmptyStops;

  /// No description provided for @favoritesEmptyLines.
  ///
  /// In es_UY, this message translates to:
  /// **'Todavía no guardaste líneas. Expandí una línea en el mapa y tocá el corazón.'**
  String get favoritesEmptyLines;

  /// No description provided for @favoritesHelp.
  ///
  /// In es_UY, this message translates to:
  /// **'Deslizá para eliminar. Mantené presionado para renombrar.'**
  String get favoritesHelp;

  /// No description provided for @favoritesRemoved.
  ///
  /// In es_UY, this message translates to:
  /// **'Se eliminó «{name}»'**
  String favoritesRemoved(String name);

  /// No description provided for @favoritesRenameTitle.
  ///
  /// In es_UY, this message translates to:
  /// **'Renombrar favorito'**
  String get favoritesRenameTitle;

  /// No description provided for @favoritesNameLabel.
  ///
  /// In es_UY, this message translates to:
  /// **'Nombre'**
  String get favoritesNameLabel;

  /// No description provided for @favoritesStopSubtitle.
  ///
  /// In es_UY, this message translates to:
  /// **'Parada'**
  String get favoritesStopSubtitle;

  /// No description provided for @favoritesLineSubtitle.
  ///
  /// In es_UY, this message translates to:
  /// **'Línea'**
  String get favoritesLineSubtitle;

  /// No description provided for @favoritesPlaceSubtitle.
  ///
  /// In es_UY, this message translates to:
  /// **'Lugar guardado'**
  String get favoritesPlaceSubtitle;

  /// No description provided for @favoritesPlanTo.
  ///
  /// In es_UY, this message translates to:
  /// **'Planificar viaje a {name}'**
  String favoritesPlanTo(String name);

  /// No description provided for @favoritesShowLineOnMap.
  ///
  /// In es_UY, this message translates to:
  /// **'Ver la línea {name} en el mapa'**
  String favoritesShowLineOnMap(String name);

  /// No description provided for @stopFavoriteSave.
  ///
  /// In es_UY, this message translates to:
  /// **'Guardar parada'**
  String get stopFavoriteSave;

  /// No description provided for @stopFavoriteRemove.
  ///
  /// In es_UY, this message translates to:
  /// **'Quitar de favoritos'**
  String get stopFavoriteRemove;

  /// No description provided for @lineFavoriteSave.
  ///
  /// In es_UY, this message translates to:
  /// **'Guardar línea'**
  String get lineFavoriteSave;

  /// No description provided for @lineFavoriteRemove.
  ///
  /// In es_UY, this message translates to:
  /// **'Quitar línea de favoritos'**
  String get lineFavoriteRemove;

  /// No description provided for @actionSave.
  ///
  /// In es_UY, this message translates to:
  /// **'Guardar'**
  String get actionSave;

  /// No description provided for @actionUndo.
  ///
  /// In es_UY, this message translates to:
  /// **'Deshacer'**
  String get actionUndo;

  /// No description provided for @settingsScreenTitle.
  ///
  /// In es_UY, this message translates to:
  /// **'Ajustes'**
  String get settingsScreenTitle;

  /// No description provided for @ticketsTitle.
  ///
  /// In es_UY, this message translates to:
  /// **'Tickets y colaboración'**
  String get ticketsTitle;

  /// No description provided for @ticketsSettingsDescription.
  ///
  /// In es_UY, this message translates to:
  /// **'Compartí una idea o contá cómo querés aportar.'**
  String get ticketsSettingsDescription;

  /// No description provided for @ticketsIntro.
  ///
  /// In es_UY, this message translates to:
  /// **'¿Tenés una idea o podés aportar algo a Rumbo? Contanos y lo revisamos.'**
  String get ticketsIntro;

  /// No description provided for @ticketsArea.
  ///
  /// In es_UY, this message translates to:
  /// **'Área'**
  String get ticketsArea;

  /// No description provided for @ticketsAreaIdea.
  ///
  /// In es_UY, this message translates to:
  /// **'Idea o mejora'**
  String get ticketsAreaIdea;

  /// No description provided for @ticketsAreaTransportData.
  ///
  /// In es_UY, this message translates to:
  /// **'Datos de transporte'**
  String get ticketsAreaTransportData;

  /// No description provided for @ticketsAreaDesign.
  ///
  /// In es_UY, this message translates to:
  /// **'Diseño y accesibilidad'**
  String get ticketsAreaDesign;

  /// No description provided for @ticketsAreaDevelopment.
  ///
  /// In es_UY, this message translates to:
  /// **'Desarrollo'**
  String get ticketsAreaDevelopment;

  /// No description provided for @ticketsAreaTesting.
  ///
  /// In es_UY, this message translates to:
  /// **'Pruebas y validación'**
  String get ticketsAreaTesting;

  /// No description provided for @ticketsAreaOther.
  ///
  /// In es_UY, this message translates to:
  /// **'Otra'**
  String get ticketsAreaOther;

  /// No description provided for @ticketsMessage.
  ///
  /// In es_UY, this message translates to:
  /// **'Tu propuesta'**
  String get ticketsMessage;

  /// No description provided for @ticketsMessageHint.
  ///
  /// In es_UY, this message translates to:
  /// **'¿Qué te gustaría mejorar o aportar?'**
  String get ticketsMessageHint;

  /// No description provided for @ticketsMessageRequired.
  ///
  /// In es_UY, this message translates to:
  /// **'Contanos brevemente tu propuesta.'**
  String get ticketsMessageRequired;

  /// No description provided for @ticketsContactOptional.
  ///
  /// In es_UY, this message translates to:
  /// **'Tu correo para responderte (opcional)'**
  String get ticketsContactOptional;

  /// No description provided for @ticketsContactHint.
  ///
  /// In es_UY, this message translates to:
  /// **'nombre@ejemplo.com'**
  String get ticketsContactHint;

  /// No description provided for @ticketsContactInvalid.
  ///
  /// In es_UY, this message translates to:
  /// **'Revisá el formato del correo.'**
  String get ticketsContactInvalid;

  /// No description provided for @ticketsEmailDisclosure.
  ///
  /// In es_UY, this message translates to:
  /// **'Al tocar el botón se abrirá tu app de correo con un borrador dirigido al creador de Rumbo. Revisalo y envialo desde ahí; Rumbo no envía ni guarda el ticket por sí sola.'**
  String get ticketsEmailDisclosure;

  /// No description provided for @ticketsPrepareEmail.
  ///
  /// In es_UY, this message translates to:
  /// **'Preparar ticket por correo'**
  String get ticketsPrepareEmail;

  /// No description provided for @ticketsEmailSubject.
  ///
  /// In es_UY, this message translates to:
  /// **'Rumbo · Colaboración: {area}'**
  String ticketsEmailSubject(String area);

  /// No description provided for @ticketsEmailArea.
  ///
  /// In es_UY, this message translates to:
  /// **'Área: {area}'**
  String ticketsEmailArea(String area);

  /// No description provided for @ticketsEmailContact.
  ///
  /// In es_UY, this message translates to:
  /// **'Contacto para responder: {email}'**
  String ticketsEmailContact(String email);

  /// No description provided for @ticketsEmailUnavailable.
  ///
  /// In es_UY, this message translates to:
  /// **'No encontramos una app de correo. Configurá Gmail u otra y probá de nuevo.'**
  String get ticketsEmailUnavailable;

  /// No description provided for @settingsIntro.
  ///
  /// In es_UY, this message translates to:
  /// **'Personalizá Rumbo a tu gusto.'**
  String get settingsIntro;

  /// No description provided for @themePreferenceTitle.
  ///
  /// In es_UY, this message translates to:
  /// **'Apariencia'**
  String get themePreferenceTitle;

  /// No description provided for @themePreferenceDescription.
  ///
  /// In es_UY, this message translates to:
  /// **'Elegí cómo se ve la app.'**
  String get themePreferenceDescription;

  /// No description provided for @themeLight.
  ///
  /// In es_UY, this message translates to:
  /// **'Claro'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In es_UY, this message translates to:
  /// **'Oscuro'**
  String get themeDark;

  /// No description provided for @themeSystem.
  ///
  /// In es_UY, this message translates to:
  /// **'Sistema'**
  String get themeSystem;

  /// No description provided for @settingsLoadError.
  ///
  /// In es_UY, this message translates to:
  /// **'No se pudo cargar la preferencia de apariencia.'**
  String get settingsLoadError;

  /// No description provided for @remotePlaceSearchTitle.
  ///
  /// In es_UY, this message translates to:
  /// **'Buscar direcciones en línea'**
  String get remotePlaceSearchTitle;

  /// No description provided for @remotePlaceSearchDescription.
  ///
  /// In es_UY, this message translates to:
  /// **'Al habilitarla, Rumbo combina paradas locales con lugares en línea mientras escribís. Se envía el texto, nunca tu ubicación precisa.'**
  String get remotePlaceSearchDescription;

  /// No description provided for @debugThemeSample.
  ///
  /// In es_UY, this message translates to:
  /// **'Muestra de identidad visual'**
  String get debugThemeSample;

  /// No description provided for @debugThemeSampleTitle.
  ///
  /// In es_UY, this message translates to:
  /// **'Identidad visual'**
  String get debugThemeSampleTitle;

  /// No description provided for @debugPaletteTitle.
  ///
  /// In es_UY, this message translates to:
  /// **'Paleta Rumbo'**
  String get debugPaletteTitle;

  /// No description provided for @debugTypographyTitle.
  ///
  /// In es_UY, this message translates to:
  /// **'Tipografía Inter'**
  String get debugTypographyTitle;

  /// No description provided for @debugTypographyBody.
  ///
  /// In es_UY, this message translates to:
  /// **'Texto de cuerpo con escala del sistema.'**
  String get debugTypographyBody;

  /// No description provided for @debugAccentLabel.
  ///
  /// In es_UY, this message translates to:
  /// **'Acento: destino'**
  String get debugAccentLabel;

  /// No description provided for @debugErrorLabel.
  ///
  /// In es_UY, this message translates to:
  /// **'Error'**
  String get debugErrorLabel;

  /// No description provided for @debugLineChipsTitle.
  ///
  /// In es_UY, this message translates to:
  /// **'Líneas de ejemplo'**
  String get debugLineChipsTitle;

  /// No description provided for @debugBodyText.
  ///
  /// In es_UY, this message translates to:
  /// **'Tu ciudad. Tu camino.'**
  String get debugBodyText;

  /// No description provided for @debugPaletteInk.
  ///
  /// In es_UY, this message translates to:
  /// **'Ink'**
  String get debugPaletteInk;

  /// No description provided for @debugPaletteIvory.
  ///
  /// In es_UY, this message translates to:
  /// **'Ivory'**
  String get debugPaletteIvory;

  /// No description provided for @debugPaletteRumbo.
  ///
  /// In es_UY, this message translates to:
  /// **'Rumbo'**
  String get debugPaletteRumbo;

  /// No description provided for @debugPaletteLime.
  ///
  /// In es_UY, this message translates to:
  /// **'Lima de identidad'**
  String get debugPaletteLime;

  /// No description provided for @debugPaletteSurface.
  ///
  /// In es_UY, this message translates to:
  /// **'Superficie'**
  String get debugPaletteSurface;

  /// No description provided for @debugPaletteDarkSurface.
  ///
  /// In es_UY, this message translates to:
  /// **'Superficie oscura'**
  String get debugPaletteDarkSurface;

  /// No description provided for @debugPaletteDarkElevated.
  ///
  /// In es_UY, this message translates to:
  /// **'Superficie elevada'**
  String get debugPaletteDarkElevated;

  /// No description provided for @transitDataTitle.
  ///
  /// In es_UY, this message translates to:
  /// **'Datos de transporte'**
  String get transitDataTitle;

  /// No description provided for @transitDataLoading.
  ///
  /// In es_UY, this message translates to:
  /// **'Cargando datos de prueba…'**
  String get transitDataLoading;

  /// No description provided for @transitDiagnosticsLoading.
  ///
  /// In es_UY, this message translates to:
  /// **'Leyendo diagnóstico local…'**
  String get transitDiagnosticsLoading;

  /// No description provided for @transitSourceLabel.
  ///
  /// In es_UY, this message translates to:
  /// **'Fuente'**
  String get transitSourceLabel;

  /// No description provided for @transitVersionLabel.
  ///
  /// In es_UY, this message translates to:
  /// **'Versión'**
  String get transitVersionLabel;

  /// No description provided for @transitDiagnosticsTitle.
  ///
  /// In es_UY, this message translates to:
  /// **'Diagnóstico local'**
  String get transitDiagnosticsTitle;

  /// No description provided for @transitDiagnosticsLocalNotice.
  ///
  /// In es_UY, this message translates to:
  /// **'Estos datos se leen del dispositivo y no hacen consultas de red.'**
  String get transitDiagnosticsLocalNotice;

  /// No description provided for @transitSchemaVersionLabel.
  ///
  /// In es_UY, this message translates to:
  /// **'Versión del esquema SQLite'**
  String get transitSchemaVersionLabel;

  /// No description provided for @transitLastCheckLabel.
  ///
  /// In es_UY, this message translates to:
  /// **'Último chequeo de actualización'**
  String get transitLastCheckLabel;

  /// No description provided for @transitDbSizeLabel.
  ///
  /// In es_UY, this message translates to:
  /// **'tamaño de la base'**
  String get transitDbSizeLabel;

  /// No description provided for @transitVariantsWithIdLabel.
  ///
  /// In es_UY, this message translates to:
  /// **'variantes con ID'**
  String get transitVariantsWithIdLabel;

  /// No description provided for @walkingRedTitle.
  ///
  /// In es_UY, this message translates to:
  /// **'Red peatonal'**
  String get walkingRedTitle;

  /// No description provided for @walkingRedCargada.
  ///
  /// In es_UY, this message translates to:
  /// **'cargada'**
  String get walkingRedCargada;

  /// No description provided for @walkingRedCargando.
  ///
  /// In es_UY, this message translates to:
  /// **'Cargando red peatonal…'**
  String get walkingRedCargando;

  /// No description provided for @walkingRedIndisponible.
  ///
  /// In es_UY, this message translates to:
  /// **'no disponible'**
  String get walkingRedIndisponible;

  /// No description provided for @walkingRedLoading.
  ///
  /// In es_UY, this message translates to:
  /// **'cargando'**
  String get walkingRedLoading;

  /// No description provided for @walkingRedMotivoPrefix.
  ///
  /// In es_UY, this message translates to:
  /// **'motivo: '**
  String get walkingRedMotivoPrefix;

  /// No description provided for @walkingRedMotivoSeedAusente.
  ///
  /// In es_UY, this message translates to:
  /// **'seed ausente'**
  String get walkingRedMotivoSeedAusente;

  /// No description provided for @walkingRedMotivoWorkerFallo.
  ///
  /// In es_UY, this message translates to:
  /// **'worker falló'**
  String get walkingRedMotivoWorkerFallo;

  /// No description provided for @walkingRedMotivoSnapNulo.
  ///
  /// In es_UY, this message translates to:
  /// **'snap nulo'**
  String get walkingRedMotivoSnapNulo;

  /// No description provided for @transitUpdatedLabel.
  ///
  /// In es_UY, this message translates to:
  /// **'Última actualización'**
  String get transitUpdatedLabel;

  /// No description provided for @transitValidityLabel.
  ///
  /// In es_UY, this message translates to:
  /// **'Vigencia'**
  String get transitValidityLabel;

  /// No description provided for @transitCurrent.
  ///
  /// In es_UY, this message translates to:
  /// **'Vigente'**
  String get transitCurrent;

  /// No description provided for @transitExpired.
  ///
  /// In es_UY, this message translates to:
  /// **'Desactualizado'**
  String get transitExpired;

  /// No description provided for @transitCounts.
  ///
  /// In es_UY, this message translates to:
  /// **'{stops, plural, =1{1 parada} other{{stops} paradas}} · {routes, plural, =1{1 línea} other{{routes} líneas}}'**
  String transitCounts(int stops, int routes);

  /// No description provided for @transitUpdateNow.
  ///
  /// In es_UY, this message translates to:
  /// **'Actualizar ahora'**
  String get transitUpdateNow;

  /// No description provided for @transitDemoNotice.
  ///
  /// In es_UY, this message translates to:
  /// **'Datos sintéticos para probar la app; no son datos reales del STM.'**
  String get transitDemoNotice;

  /// No description provided for @transitNoSource.
  ///
  /// In es_UY, this message translates to:
  /// **'La URL oficial del feed no está configurada.'**
  String get transitNoSource;

  /// No description provided for @transitAttributionLabel.
  ///
  /// In es_UY, this message translates to:
  /// **'Atribución'**
  String get transitAttributionLabel;

  /// No description provided for @transitLicenseLabel.
  ///
  /// In es_UY, this message translates to:
  /// **'Licencia'**
  String get transitLicenseLabel;

  /// No description provided for @transitNoData.
  ///
  /// In es_UY, this message translates to:
  /// **'No hay datos disponibles.'**
  String get transitNoData;

  /// No description provided for @transitUpdatedAtNone.
  ///
  /// In es_UY, this message translates to:
  /// **'Todavía no actualizado'**
  String get transitUpdatedAtNone;

  /// No description provided for @transitValidityWarning.
  ///
  /// In es_UY, this message translates to:
  /// **'Los datos vencen el {date} o ya vencieron. Priorizá una actualización antes de planificar.'**
  String transitValidityWarning(String date);

  /// No description provided for @transitUpdateError.
  ///
  /// In es_UY, this message translates to:
  /// **'No se pudo actualizar; se conservan los datos guardados.'**
  String get transitUpdateError;

  /// No description provided for @transitUnknownValue.
  ///
  /// In es_UY, this message translates to:
  /// **'—'**
  String get transitUnknownValue;

  /// No description provided for @tripSearchTitle.
  ///
  /// In es_UY, this message translates to:
  /// **'Planificá tu viaje'**
  String get tripSearchTitle;

  /// No description provided for @tripOriginLabel.
  ///
  /// In es_UY, this message translates to:
  /// **'Desde'**
  String get tripOriginLabel;

  /// No description provided for @tripDestinationLabel.
  ///
  /// In es_UY, this message translates to:
  /// **'Hasta'**
  String get tripDestinationLabel;

  /// No description provided for @tripOriginLocationHint.
  ///
  /// In es_UY, this message translates to:
  /// **'Mi ubicación actual'**
  String get tripOriginLocationHint;

  /// No description provided for @tripOriginLocationCurrent.
  ///
  /// In es_UY, this message translates to:
  /// **'Mi ubicación actual'**
  String get tripOriginLocationCurrent;

  /// No description provided for @tripOriginStopHint.
  ///
  /// In es_UY, this message translates to:
  /// **'Elegí una parada de origen'**
  String get tripOriginStopHint;

  /// No description provided for @tripDestinationHint.
  ///
  /// In es_UY, this message translates to:
  /// **'Buscá una parada'**
  String get tripDestinationHint;

  /// No description provided for @tripUseCurrentLocation.
  ///
  /// In es_UY, this message translates to:
  /// **'Usar mi ubicación actual'**
  String get tripUseCurrentLocation;

  /// No description provided for @tripGettingLocation.
  ///
  /// In es_UY, this message translates to:
  /// **'Obteniendo tu ubicación…'**
  String get tripGettingLocation;

  /// No description provided for @tripLocationAccuracy.
  ///
  /// In es_UY, this message translates to:
  /// **'Precisión informada: ±{meters} m'**
  String tripLocationAccuracy(int meters);

  /// No description provided for @tripLocationAccuracyApproximate.
  ///
  /// In es_UY, this message translates to:
  /// **'Tu ubicación puede ser aproximada · precisión informada: ±{meters} m'**
  String tripLocationAccuracyApproximate(int meters);

  /// No description provided for @tripTimingLabel.
  ///
  /// In es_UY, this message translates to:
  /// **'Horario del viaje'**
  String get tripTimingLabel;

  /// No description provided for @tripTimingNow.
  ///
  /// In es_UY, this message translates to:
  /// **'Salir ahora'**
  String get tripTimingNow;

  /// No description provided for @tripTimingDepartAt.
  ///
  /// In es_UY, this message translates to:
  /// **'Salir a las…'**
  String get tripTimingDepartAt;

  /// No description provided for @tripTimingArriveBy.
  ///
  /// In es_UY, this message translates to:
  /// **'Llegar a las…'**
  String get tripTimingArriveBy;

  /// No description provided for @tripTimingSummaryNow.
  ///
  /// In es_UY, this message translates to:
  /// **'Salida: ahora'**
  String get tripTimingSummaryNow;

  /// No description provided for @tripTimingSummaryDepart.
  ///
  /// In es_UY, this message translates to:
  /// **'Salida: {day} · {time}'**
  String tripTimingSummaryDepart(String day, String time);

  /// No description provided for @tripTimingSummaryArrive.
  ///
  /// In es_UY, this message translates to:
  /// **'Llegada: {day} · {time}'**
  String tripTimingSummaryArrive(String day, String time);

  /// No description provided for @tripDayToday.
  ///
  /// In es_UY, this message translates to:
  /// **'Hoy'**
  String get tripDayToday;

  /// No description provided for @tripDayTomorrow.
  ///
  /// In es_UY, this message translates to:
  /// **'Mañana'**
  String get tripDayTomorrow;

  /// No description provided for @tripPastTime.
  ///
  /// In es_UY, this message translates to:
  /// **'Esa hora ya pasó. Elegí una hora futura.'**
  String get tripPastTime;

  /// No description provided for @tripNoArrivalTrips.
  ///
  /// In es_UY, this message translates to:
  /// **'No hay viajes que lleguen a esa hora'**
  String get tripNoArrivalTrips;

  /// No description provided for @tripDepartureLabel.
  ///
  /// In es_UY, this message translates to:
  /// **'Salida'**
  String get tripDepartureLabel;

  /// No description provided for @tripChangeDate.
  ///
  /// In es_UY, this message translates to:
  /// **'Cambiar fecha'**
  String get tripChangeDate;

  /// No description provided for @tripChangeTime.
  ///
  /// In es_UY, this message translates to:
  /// **'Cambiar hora'**
  String get tripChangeTime;

  /// No description provided for @tripNoStops.
  ///
  /// In es_UY, this message translates to:
  /// **'No encontramos paradas o líneas. Si buscabas una dirección o un lugar, podés buscarlo en línea.'**
  String get tripNoStops;

  /// No description provided for @tripNoPlaces.
  ///
  /// In es_UY, this message translates to:
  /// **'No encontramos lugares o direcciones. Probá otra búsqueda o elegí una parada.'**
  String get tripNoPlaces;

  /// No description provided for @tripSearchError.
  ///
  /// In es_UY, this message translates to:
  /// **'No se pudo buscar: {error}'**
  String tripSearchError(String error);

  /// No description provided for @searchPlacesServiceError.
  ///
  /// In es_UY, this message translates to:
  /// **'El servicio no está disponible en este momento. Probá de nuevo en unos instantes.'**
  String get searchPlacesServiceError;

  /// No description provided for @searchPlacesOfflineError.
  ///
  /// In es_UY, this message translates to:
  /// **'No tenés conexión a internet. Revisá tu red e intentá de nuevo.'**
  String get searchPlacesOfflineError;

  /// No description provided for @tripShowTrips.
  ///
  /// In es_UY, this message translates to:
  /// **'Buscar ómnibus'**
  String get tripShowTrips;

  /// No description provided for @tripSearchingTrips.
  ///
  /// In es_UY, this message translates to:
  /// **'Buscando opciones…'**
  String get tripSearchingTrips;

  /// No description provided for @tripLocationUnavailable.
  ///
  /// In es_UY, this message translates to:
  /// **'Elegí una parada de origen o usá tu ubicación actual.'**
  String get tripLocationUnavailable;

  /// No description provided for @tripLocationRequestFailed.
  ///
  /// In es_UY, this message translates to:
  /// **'No pudimos obtener tu ubicación. Revisá los permisos y los servicios de ubicación e intentá de nuevo.'**
  String get tripLocationRequestFailed;

  /// No description provided for @tripNoTrips.
  ///
  /// In es_UY, this message translates to:
  /// **'No encontramos viajes con los horarios disponibles.'**
  String get tripNoTrips;

  /// No description provided for @tripStaticScheduleNotice.
  ///
  /// In es_UY, this message translates to:
  /// **'Opciones basadas en horarios programados; no son arribos en vivo.'**
  String get tripStaticScheduleNotice;

  /// No description provided for @tripOfficialDataUnavailable.
  ///
  /// In es_UY, this message translates to:
  /// **'Todavía no hay datos de horarios disponibles. Revisá tu conexión y reintentá la actualización.'**
  String get tripOfficialDataUnavailable;

  /// No description provided for @tripOriginRequired.
  ///
  /// In es_UY, this message translates to:
  /// **'Elegí una parada de origen o activá tu ubicación desde el mapa.'**
  String get tripOriginRequired;

  /// No description provided for @tripGeocodingConsentTitle.
  ///
  /// In es_UY, this message translates to:
  /// **'Buscar lugares en línea'**
  String get tripGeocodingConsentTitle;

  /// No description provided for @tripGeocodingConsentBody.
  ///
  /// In es_UY, this message translates to:
  /// **'Para encontrar shoppings, terminales y otros lugares, se enviará el texto que escribiste al servicio de búsqueda. El proveedor verá la consulta y la IP de conexión; tu ubicación GPS no se envía.'**
  String get tripGeocodingConsentBody;

  /// No description provided for @tripGeocodingConsentAction.
  ///
  /// In es_UY, this message translates to:
  /// **'Habilitar y buscar'**
  String get tripGeocodingConsentAction;

  /// No description provided for @searchRemoteButton.
  ///
  /// In es_UY, this message translates to:
  /// **'Buscar lugares en línea'**
  String get searchRemoteButton;

  /// No description provided for @cancel.
  ///
  /// In es_UY, this message translates to:
  /// **'Cancelar'**
  String get cancel;

  /// No description provided for @tripPlaceResult.
  ///
  /// In es_UY, this message translates to:
  /// **'Lugar o dirección · OpenStreetMap'**
  String get tripPlaceResult;

  /// No description provided for @tripPlaceApproximate.
  ///
  /// In es_UY, this message translates to:
  /// **'Ubicación aproximada; verificá el punto en el mapa.'**
  String get tripPlaceApproximate;

  /// No description provided for @tripStopResult.
  ///
  /// In es_UY, this message translates to:
  /// **'Parada del STM'**
  String get tripStopResult;

  /// No description provided for @tripGeocodingPrivacy.
  ///
  /// In es_UY, this message translates to:
  /// **'La búsqueda combina paradas y lugares. El texto se envía al servicio en línea; tu ubicación actual no se envía.'**
  String get tripGeocodingPrivacy;

  /// No description provided for @tripPlaceSearchUnavailable.
  ///
  /// In es_UY, this message translates to:
  /// **'La búsqueda de lugares no está configurada en esta instalación.'**
  String get tripPlaceSearchUnavailable;

  /// No description provided for @tripPlanError.
  ///
  /// In es_UY, this message translates to:
  /// **'No se pudo planificar: {error}'**
  String tripPlanError(String error);

  /// No description provided for @tripPlanErrorTitle.
  ///
  /// In es_UY, this message translates to:
  /// **'No se pudo calcular el viaje'**
  String get tripPlanErrorTitle;

  /// No description provided for @tripSwapEndpoints.
  ///
  /// In es_UY, this message translates to:
  /// **'Intercambiar origen y destino'**
  String get tripSwapEndpoints;

  /// No description provided for @tripSortLabel.
  ///
  /// In es_UY, this message translates to:
  /// **'Ordenar por'**
  String get tripSortLabel;

  /// No description provided for @tripSortFastest.
  ///
  /// In es_UY, this message translates to:
  /// **'Más rápido'**
  String get tripSortFastest;

  /// No description provided for @tripSortLeastWalking.
  ///
  /// In es_UY, this message translates to:
  /// **'Menos caminata'**
  String get tripSortLeastWalking;

  /// No description provided for @tripSortFewestTransfers.
  ///
  /// In es_UY, this message translates to:
  /// **'Menos transbordos'**
  String get tripSortFewestTransfers;

  /// No description provided for @tripWalkingLimitLabel.
  ///
  /// In es_UY, this message translates to:
  /// **'Caminata máxima'**
  String get tripWalkingLimitLabel;

  /// No description provided for @tripWalkingMeters.
  ///
  /// In es_UY, this message translates to:
  /// **'{meters} m'**
  String tripWalkingMeters(int meters);

  /// No description provided for @tripWalkOnly.
  ///
  /// In es_UY, this message translates to:
  /// **'Caminar {meters} m'**
  String tripWalkOnly(int meters);

  /// No description provided for @tripPlanTimes.
  ///
  /// In es_UY, this message translates to:
  /// **'{departure}–{arrival}'**
  String tripPlanTimes(String departure, String arrival);

  /// No description provided for @tripPlanDuration.
  ///
  /// In es_UY, this message translates to:
  /// **'{minutes} min'**
  String tripPlanDuration(int minutes);

  /// No description provided for @tripPlanWalkingMinutes.
  ///
  /// In es_UY, this message translates to:
  /// **'{minutes} min de caminata'**
  String tripPlanWalkingMinutes(int minutes);

  /// No description provided for @tripEtaBoardingStop.
  ///
  /// In es_UY, this message translates to:
  /// **'Línea {line} · subida en {stop}'**
  String tripEtaBoardingStop(String line, String stop);

  /// No description provided for @tripEtaGpsMinutes.
  ///
  /// In es_UY, this message translates to:
  /// **'Llega en {minutes} min · Estimado con GPS'**
  String tripEtaGpsMinutes(int minutes);

  /// No description provided for @tripEtaGpsRange.
  ///
  /// In es_UY, this message translates to:
  /// **'Llega en {min}-{max} min · Estimado con GPS'**
  String tripEtaGpsRange(int min, int max);

  /// No description provided for @tripEtaScheduledMinutes.
  ///
  /// In es_UY, this message translates to:
  /// **'Llega en {minutes} min · Horario programado'**
  String tripEtaScheduledMinutes(int minutes);

  /// No description provided for @tripEtaOfficialMinutes.
  ///
  /// In es_UY, this message translates to:
  /// **'Llega en {minutes} min · API STM (estimado)'**
  String tripEtaOfficialMinutes(int minutes);

  /// No description provided for @tripEtaFutureScheduledTime.
  ///
  /// In es_UY, this message translates to:
  /// **'Tramo posterior · horario programado: {time}'**
  String tripEtaFutureScheduledTime(String time);

  /// No description provided for @tripEtaFallback.
  ///
  /// In es_UY, this message translates to:
  /// **'Aproximado con velocidad de referencia de 18 km/h.'**
  String get tripEtaFallback;

  /// No description provided for @tripEtaMissed.
  ///
  /// In es_UY, this message translates to:
  /// **'No llegás a tiempo: la caminata real lleva {walkMinutes} min y el ómnibus llega en {etaMinutes} min (margen de 1 min).'**
  String tripEtaMissed(int walkMinutes, int etaMinutes);

  /// No description provided for @tripEtaNextScheduled.
  ///
  /// In es_UY, this message translates to:
  /// **'Siguiente bus según horario: {time}'**
  String tripEtaNextScheduled(String time);

  /// No description provided for @tripEtaNextOfficial.
  ///
  /// In es_UY, this message translates to:
  /// **'Siguiente ómnibus según STM: llega en {minutes} min · API STM (estimado)'**
  String tripEtaNextOfficial(int minutes);

  /// No description provided for @tripEtaNoNextScheduled.
  ///
  /// In es_UY, this message translates to:
  /// **'No hay otro horario programado para esta línea.'**
  String get tripEtaNoNextScheduled;

  /// No description provided for @tripEtaNextLoading.
  ///
  /// In es_UY, this message translates to:
  /// **'Buscando el siguiente horario…'**
  String get tripEtaNextLoading;

  /// No description provided for @tripEtaNextError.
  ///
  /// In es_UY, this message translates to:
  /// **'No se pudo consultar el siguiente horario: {message}'**
  String tripEtaNextError(String message);

  /// No description provided for @tripPlanTransfers.
  ///
  /// In es_UY, this message translates to:
  /// **'{count, plural, =0{Sin transbordos} one{1 transbordo} other{{count} transbordos}}'**
  String tripPlanTransfers(int count);

  /// No description provided for @tripPlanNoLines.
  ///
  /// In es_UY, this message translates to:
  /// **'ninguna'**
  String get tripPlanNoLines;

  /// No description provided for @tripPlanSemantics.
  ///
  /// In es_UY, this message translates to:
  /// **'Salida {departure}, llegada {arrival}. {minutes} min de viaje, {walking} min de caminata, {transfers, plural, =0{sin transbordos} one{1 transbordo} other{{transfers} transbordos}}. Líneas: {lines}. Horarios programados.'**
  String tripPlanSemantics(
    String departure,
    String arrival,
    int minutes,
    int walking,
    int transfers,
    String lines,
  );

  /// No description provided for @tripScheduledTimes.
  ///
  /// In es_UY, this message translates to:
  /// **'Horarios programados'**
  String get tripScheduledTimes;

  /// No description provided for @tripEmptySuggestions.
  ///
  /// In es_UY, this message translates to:
  /// **'Probá ampliar la caminata máxima o cambiar la hora.'**
  String get tripEmptySuggestions;

  /// No description provided for @tripEmptyExpandWalking.
  ///
  /// In es_UY, this message translates to:
  /// **'Ampliar caminata'**
  String get tripEmptyExpandWalking;

  /// No description provided for @tripEmptyChangeTime.
  ///
  /// In es_UY, this message translates to:
  /// **'Cambiar hora'**
  String get tripEmptyChangeTime;

  /// No description provided for @activeTripStart.
  ///
  /// In es_UY, this message translates to:
  /// **'Iniciar viaje con avisos'**
  String get activeTripStart;

  /// No description provided for @activeTripFinish.
  ///
  /// In es_UY, this message translates to:
  /// **'Finalizar viaje'**
  String get activeTripFinish;

  /// No description provided for @activeTripNoTransit.
  ///
  /// In es_UY, this message translates to:
  /// **'Este plan no tiene tramos en ómnibus para activar avisos.'**
  String get activeTripNoTransit;

  /// No description provided for @activeTripRouteUnavailable.
  ///
  /// In es_UY, this message translates to:
  /// **'No están disponibles las paradas de esta variante.'**
  String get activeTripRouteUnavailable;

  /// No description provided for @activeTripUnsupported.
  ///
  /// In es_UY, this message translates to:
  /// **'El viaje activo solo está disponible en Android y iOS.'**
  String get activeTripUnsupported;

  /// No description provided for @activeTripLocationDisabled.
  ///
  /// In es_UY, this message translates to:
  /// **'Activá la ubicación para iniciar el seguimiento.'**
  String get activeTripLocationDisabled;

  /// No description provided for @activeTripLocationPermission.
  ///
  /// In es_UY, this message translates to:
  /// **'Permití el acceso a la ubicación para iniciar y mantener este viaje activo.'**
  String get activeTripLocationPermission;

  /// No description provided for @activeTripLocationUnavailable.
  ///
  /// In es_UY, this message translates to:
  /// **'No se pudo obtener tu ubicación. Probá otra vez cuando el emulador o el teléfono tenga una posición disponible.'**
  String get activeTripLocationUnavailable;

  /// No description provided for @activeTripStorageUnavailable.
  ///
  /// In es_UY, this message translates to:
  /// **'No se pudo guardar este viaje en el dispositivo; no se inició el seguimiento.'**
  String get activeTripStorageUnavailable;

  /// No description provided for @activeTripNotificationsRequired.
  ///
  /// In es_UY, this message translates to:
  /// **'Habilitá las notificaciones de Rumbo para recibir avisos de bajada.'**
  String get activeTripNotificationsRequired;

  /// No description provided for @activeTripPermissionTitle.
  ///
  /// In es_UY, this message translates to:
  /// **'Permiso de ubicación en segundo plano'**
  String get activeTripPermissionTitle;

  /// No description provided for @activeTripPermissionBody.
  ///
  /// In es_UY, this message translates to:
  /// **'Para avisarte cuándo acercarte a bajar aunque uses otras aplicaciones, habilitá «Permitir siempre» en los ajustes. La ubicación se procesa en este dispositivo y el seguimiento se detiene al finalizar el viaje.'**
  String get activeTripPermissionBody;

  /// No description provided for @activeTripOpenSettings.
  ///
  /// In es_UY, this message translates to:
  /// **'Abrir ajustes'**
  String get activeTripOpenSettings;

  /// No description provided for @activeTripStarted.
  ///
  /// In es_UY, this message translates to:
  /// **'Seguimiento activo. Podés usar otras aplicaciones; Rumbo te avisará cuándo bajar.'**
  String get activeTripStarted;

  /// No description provided for @activeTripNotificationTitle.
  ///
  /// In es_UY, this message translates to:
  /// **'Rumbo · viaje activo'**
  String get activeTripNotificationTitle;

  /// No description provided for @activeTripNotificationProgress.
  ///
  /// In es_UY, this message translates to:
  /// **'Quedan {stops} paradas hasta {stop}'**
  String activeTripNotificationProgress(String stops, String stop);

  /// No description provided for @activeTripNotificationProgressOne.
  ///
  /// In es_UY, this message translates to:
  /// **'Queda 1 parada hasta {stop}'**
  String activeTripNotificationProgressOne(String stop);

  /// No description provided for @activeTripStopsRemaining.
  ///
  /// In es_UY, this message translates to:
  /// **'Quedan {stops} paradas hasta {stop}'**
  String activeTripStopsRemaining(int stops, String stop);

  /// No description provided for @activeTripStopsRemainingOne.
  ///
  /// In es_UY, this message translates to:
  /// **'Queda 1 parada hasta {stop}'**
  String activeTripStopsRemainingOne(String stop);

  /// No description provided for @activeTripArrived.
  ///
  /// In es_UY, this message translates to:
  /// **'Es hora de bajar en {stop}.'**
  String activeTripArrived(String stop);

  /// No description provided for @activeTripNextStop.
  ///
  /// In es_UY, this message translates to:
  /// **'Próxima parada: {stop}'**
  String activeTripNextStop(String stop);

  /// No description provided for @activeTripBusDetected.
  ///
  /// In es_UY, this message translates to:
  /// **'Bus {line} · coche {code}'**
  String activeTripBusDetected(String line, int code);

  /// No description provided for @activeTripConfirmBus.
  ///
  /// In es_UY, this message translates to:
  /// **'Hay varios buses cercanos de la línea {line}. Confirmá cuál estás tomando.'**
  String activeTripConfirmBus(String line);

  /// No description provided for @activeTripPhoneGpsFallback.
  ///
  /// In es_UY, this message translates to:
  /// **'Ómnibus no identificado; el avance usa el GPS del teléfono cuando hay señal.'**
  String get activeTripPhoneGpsFallback;

  /// No description provided for @activeTripAlertTitle.
  ///
  /// In es_UY, this message translates to:
  /// **'Próxima parada'**
  String get activeTripAlertTitle;

  /// No description provided for @activeTripAlertBody.
  ///
  /// In es_UY, this message translates to:
  /// **'Acercate a bajar en {stop}.'**
  String activeTripAlertBody(String stop);

  /// No description provided for @activeTripBackgroundNotice.
  ///
  /// In es_UY, this message translates to:
  /// **'Rumbo está siguiendo tu viaje en este dispositivo.'**
  String get activeTripBackgroundNotice;

  /// No description provided for @tripDetailTitle.
  ///
  /// In es_UY, this message translates to:
  /// **'Tu recorrido'**
  String get tripDetailTitle;

  /// No description provided for @tripDetailWalkInstructions.
  ///
  /// In es_UY, this message translates to:
  /// **'Desde {from}, caminá aprox. {meters} m en dirección a {to}. El tramo es una línea estimada y no incluye giros.'**
  String tripDetailWalkInstructions(String from, int meters, String to);

  /// No description provided for @tripDetailWalkingTotal.
  ///
  /// In es_UY, this message translates to:
  /// **'Caminata total: {meters} m'**
  String tripDetailWalkingTotal(int meters);

  /// No description provided for @tripDetailUnknownStop.
  ///
  /// In es_UY, this message translates to:
  /// **'Parada'**
  String get tripDetailUnknownStop;

  /// No description provided for @tripDetailStart.
  ///
  /// In es_UY, this message translates to:
  /// **'Salida'**
  String get tripDetailStart;

  /// No description provided for @tripDetailEnd.
  ///
  /// In es_UY, this message translates to:
  /// **'Llegada'**
  String get tripDetailEnd;

  /// No description provided for @tripDetailWalkStep.
  ///
  /// In es_UY, this message translates to:
  /// **'Caminata aprox. {meters} m'**
  String tripDetailWalkStep(int meters);

  /// No description provided for @tripDetailBoard.
  ///
  /// In es_UY, this message translates to:
  /// **'Tomar línea {line} en {stop}'**
  String tripDetailBoard(String line, String stop);

  /// No description provided for @tripDetailAlight.
  ///
  /// In es_UY, this message translates to:
  /// **'Bajar en {stop}'**
  String tripDetailAlight(String stop);

  /// No description provided for @tripDetailToward.
  ///
  /// In es_UY, this message translates to:
  /// **'Hacia {direction}'**
  String tripDetailToward(String direction);

  /// No description provided for @tripDetailEstimatedTime.
  ///
  /// In es_UY, this message translates to:
  /// **'{time} · estimado'**
  String tripDetailEstimatedTime(String time);

  /// No description provided for @tripDetailWalkingApproximate.
  ///
  /// In es_UY, this message translates to:
  /// **'Caminata aproximada, en línea recta.'**
  String get tripDetailWalkingApproximate;

  /// No description provided for @tripDetailScheduleNotice.
  ///
  /// In es_UY, this message translates to:
  /// **'El horario es programado; el ETA GPS es aproximado y no oficial. El trazo del ómnibus une paradas de forma esquemática y no es navegación guiada.'**
  String get tripDetailScheduleNotice;

  /// No description provided for @tripDetailChangeTrip.
  ///
  /// In es_UY, this message translates to:
  /// **'Cambiar viaje'**
  String get tripDetailChangeTrip;

  /// No description provided for @tripDetailClose.
  ///
  /// In es_UY, this message translates to:
  /// **'Cerrar recorrido'**
  String get tripDetailClose;

  /// No description provided for @searchHint.
  ///
  /// In es_UY, this message translates to:
  /// **'Calle y número, cruce, parada o lugar…'**
  String get searchHint;

  /// No description provided for @searchOnlinePlacesAction.
  ///
  /// In es_UY, this message translates to:
  /// **'Activar búsqueda en línea'**
  String get searchOnlinePlacesAction;

  /// No description provided for @searchOnlinePlacesHint.
  ///
  /// In es_UY, this message translates to:
  /// **'Activá la búsqueda en línea para buscar direcciones y lugares.'**
  String get searchOnlinePlacesHint;

  /// No description provided for @searchApproximateAddress.
  ///
  /// In es_UY, this message translates to:
  /// **'Número no confirmado · ubicación aproximada'**
  String get searchApproximateAddress;

  /// No description provided for @searchApproximateIntersection.
  ///
  /// In es_UY, this message translates to:
  /// **'Cruce aproximado · punto por tramo de calle'**
  String get searchApproximateIntersection;

  /// No description provided for @searchExactAddress.
  ///
  /// In es_UY, this message translates to:
  /// **'Dirección exacta'**
  String get searchExactAddress;

  /// No description provided for @searchConfirmedIntersection.
  ///
  /// In es_UY, this message translates to:
  /// **'Intersección confirmada'**
  String get searchConfirmedIntersection;

  /// No description provided for @searchIntersectionNotConfirmed.
  ///
  /// In es_UY, this message translates to:
  /// **'No pudimos confirmar esa esquina. Revisá los nombres de ambas calles.'**
  String get searchIntersectionNotConfirmed;

  /// No description provided for @searchRecent.
  ///
  /// In es_UY, this message translates to:
  /// **'Búsquedas recientes'**
  String get searchRecent;

  /// No description provided for @searchClearRecent.
  ///
  /// In es_UY, this message translates to:
  /// **'Borrar historial'**
  String get searchClearRecent;

  /// No description provided for @searchEmptyTitle.
  ///
  /// In es_UY, this message translates to:
  /// **'Sin resultados'**
  String get searchEmptyTitle;

  /// No description provided for @searchEmptyBody.
  ///
  /// In es_UY, this message translates to:
  /// **'No encontramos coincidencias para «{query}».'**
  String searchEmptyBody(String query);

  /// No description provided for @searchOfflineNotice.
  ///
  /// In es_UY, this message translates to:
  /// **'Sin conexión a internet. Mostrando solo paradas y datos locales.'**
  String get searchOfflineNotice;

  /// No description provided for @searchKindStop.
  ///
  /// In es_UY, this message translates to:
  /// **'Parada de ómnibus'**
  String get searchKindStop;

  /// No description provided for @searchKindAddress.
  ///
  /// In es_UY, this message translates to:
  /// **'Dirección'**
  String get searchKindAddress;

  /// No description provided for @searchKindIntersection.
  ///
  /// In es_UY, this message translates to:
  /// **'Esquina'**
  String get searchKindIntersection;

  /// No description provided for @searchKindPoi.
  ///
  /// In es_UY, this message translates to:
  /// **'Punto de interés'**
  String get searchKindPoi;

  /// No description provided for @searchKindNeighborhood.
  ///
  /// In es_UY, this message translates to:
  /// **'Barrio'**
  String get searchKindNeighborhood;

  /// No description provided for @searchKindRoute.
  ///
  /// In es_UY, this message translates to:
  /// **'Línea STM'**
  String get searchKindRoute;

  /// No description provided for @searchKindRecent.
  ///
  /// In es_UY, this message translates to:
  /// **'Reciente'**
  String get searchKindRecent;

  /// No description provided for @searchKindFavorite.
  ///
  /// In es_UY, this message translates to:
  /// **'Favorito'**
  String get searchKindFavorite;

  /// No description provided for @lineDetailTitle.
  ///
  /// In es_UY, this message translates to:
  /// **'Línea {name}'**
  String lineDetailTitle(String name);

  /// No description provided for @lineDetailVariant.
  ///
  /// In es_UY, this message translates to:
  /// **'Variante'**
  String get lineDetailVariant;

  /// No description provided for @lineDetailDirection.
  ///
  /// In es_UY, this message translates to:
  /// **'Hacia {destination}'**
  String lineDetailDirection(String destination);

  /// No description provided for @lineDetailStopsTitle.
  ///
  /// In es_UY, this message translates to:
  /// **'Paradas del recorrido'**
  String get lineDetailStopsTitle;

  /// No description provided for @lineDetailStopCount.
  ///
  /// In es_UY, this message translates to:
  /// **'{count, plural, =1{1 parada} other{{count} paradas}}'**
  String lineDetailStopCount(int count);

  /// No description provided for @lineDetailUpcomingDepartures.
  ///
  /// In es_UY, this message translates to:
  /// **'Próximas salidas estimadas'**
  String get lineDetailUpcomingDepartures;

  /// No description provided for @lineDetailNoDepartures.
  ///
  /// In es_UY, this message translates to:
  /// **'No hay más salidas estimadas para hoy.'**
  String get lineDetailNoDepartures;

  /// No description provided for @lineDetailDepartureEstimated.
  ///
  /// In es_UY, this message translates to:
  /// **'{time} · estimado'**
  String lineDetailDepartureEstimated(String time);

  /// No description provided for @lineDetailLiveBuses.
  ///
  /// In es_UY, this message translates to:
  /// **'Ómnibus en vivo'**
  String get lineDetailLiveBuses;

  /// No description provided for @lineDetailLiveBusesCount.
  ///
  /// In es_UY, this message translates to:
  /// **'{count, plural, =0{Sin ómnibus en vivo en este momento} one{1 ómnibus en circulación} other{{count} ómnibus en circulación}}'**
  String lineDetailLiveBusesCount(int count);

  /// No description provided for @lineDetailEmpty.
  ///
  /// In es_UY, this message translates to:
  /// **'No hay información disponible para esta línea.'**
  String get lineDetailEmpty;

  /// No description provided for @lineDetailNoVariants.
  ///
  /// In es_UY, this message translates to:
  /// **'No se encontraron recorridos para esta línea.'**
  String get lineDetailNoVariants;

  /// No description provided for @lineDetailError.
  ///
  /// In es_UY, this message translates to:
  /// **'No se pudo cargar el detalle de la línea: {message}'**
  String lineDetailError(String message);

  /// No description provided for @lineDetailOffline.
  ///
  /// In es_UY, this message translates to:
  /// **'Sin conexión. Los horarios y paradas mostrados son los guardados.'**
  String get lineDetailOffline;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+country codes are specified.
  switch (locale.languageCode) {
    case 'es':
      {
        switch (locale.countryCode) {
          case 'UY':
            return AppLocalizationsEsUy();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
