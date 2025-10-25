import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:app_links/app_links.dart';
import 'link_event.dart';
import 'link_state.dart';

class LinkBloc extends Bloc<LinkEvent, LinkState> {
  LinkBloc() : super(LinkInitial()) {
    on<CheckDeepLink>((event, emit) async {
      // Cold start (uygulama kapalıyken açılma)
      try {
        final initialUri = await AppLinks().getInitialLink();
        if (initialUri != null) {
          emit(LinkOpenUrl(initialUri.toString()));
        }
      } catch (_) {
        // Hata durumunda yapılacak işlemler
      }

      // Hot start (uygulama açıkken link gelmesi)
      AppLinks().uriLinkStream.listen((uri) {
        emit(LinkOpenUrl(uri.toString()));
      });
    });
  }
}
