import 'package:flutter/widgets.dart';
import 'package:flutter_template/shared/catalog/catalog_item.dart';

/// The tag a listing's photo flies under from a card to its page
/// (mobile#785): one per listing, whatever list it is in.
String listingPhotoTag(CatalogItem item) =>
    'listing-photo:${item.kind.name}:${item.id}';

/// Wraps a listing's photo so it carries over to the listing's page: the card
/// and the page both use it, and Flutter moves the photo between them.
///
/// A [Hero] tag must be unique on a screen, but a listing can be shown twice
/// on one (in two rows, say). Only the first copy on the screen carries over;
/// any other copy is shown as it is, so the screen never has two of one tag.
class ListingHero extends StatefulWidget {
  const ListingHero({required this.item, required this.child, super.key});

  final CatalogItem item;
  final Widget child;

  @override
  State<ListingHero> createState() => _ListingHeroState();
}

class _ListingHeroState extends State<ListingHero> {
  /// Which copy holds each tag, per screen (route).
  static final _holders = Expando<Map<String, _ListingHeroState>>();

  Object? _screen;
  String? _tag;

  bool get _holds =>
      _tag != null && _screen != null && _holders[_screen!]?[_tag] == this;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _claim();
  }

  @override
  void didUpdateWidget(ListingHero old) {
    super.didUpdateWidget(old);
    if (listingPhotoTag(old.item) != listingPhotoTag(widget.item)) _claim();
  }

  void _claim() {
    _release();
    // Outside a route (a test, a dialog's own tree) the widget's element
    // stands in for the screen.
    final screen = ModalRoute.of(context) ?? context;
    final tag = listingPhotoTag(widget.item);
    (_holders[screen] ??= {}).putIfAbsent(tag, () => this);
    _screen = screen;
    _tag = tag;
  }

  void _release() {
    if (_holds) _holders[_screen!]!.remove(_tag);
    _screen = null;
    _tag = null;
  }

  @override
  void dispose() {
    _release();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_holds) return widget.child;
    return Hero(tag: _tag!, child: widget.child);
  }
}
