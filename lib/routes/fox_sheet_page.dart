import 'package:flutter/material.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/shared/widgets/fox/fox.dart';

/// A go_router page shown as a Fox bottom sheet, so a sheet has a route of
/// its own (a link opens it, Back closes it) and sits over whatever is open.
class FoxSheetPage<T> extends Page<T> {
  const FoxSheetPage({required this.child, super.key});

  final Widget child;

  @override
  Route<T> createRoute(BuildContext context) => ModalBottomSheetRoute<T>(
        settings: this,
        isScrollControlled: true,
        useSafeArea: true,
        // FoxSheet draws its own handle.
        showDragHandle: false,
        backgroundColor: Colors.transparent,
        modalBarrierColor: context.fox.scrim,
        builder: (_) => FoxSheet(child: child),
      );
}
