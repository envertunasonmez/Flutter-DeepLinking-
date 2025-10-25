abstract class LinkState {}
class LinkInitial extends LinkState {}
class LinkOpenUrl extends LinkState {
  final String url;
  LinkOpenUrl(this.url);
}
