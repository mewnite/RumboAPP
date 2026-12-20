import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

abstract interface class TicketEmailLauncher {
  Future<bool> openComposer(Uri uri);
}

class UrlLauncherTicketEmailLauncher implements TicketEmailLauncher {
  const UrlLauncherTicketEmailLauncher();

  @override
  Future<bool> openComposer(Uri uri) =>
      launchUrl(uri, mode: LaunchMode.externalApplication);
}

final ticketEmailLauncherProvider = Provider<TicketEmailLauncher>(
  (ref) => const UrlLauncherTicketEmailLauncher(),
);
