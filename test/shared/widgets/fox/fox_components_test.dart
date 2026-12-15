import 'package:flutter/material.dart';
import 'package:flutter_template/shared/widgets/fox/fox.dart';
import 'package:flutter_template/theme/tokens/fox_colors.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/pump_fox.dart';

const FoxColors _fox = FoxColors.light;

/// The fill of the nearest decorated box above [finder].
Color? _fillAbove(WidgetTester tester, Finder finder) {
  final box = tester.widget<Container>(
    find.ancestor(of: finder, matching: find.byType(Container)).first,
  );
  return (box.decoration as BoxDecoration?)?.color;
}

void main() {
  group('FoxIconButton', () {
    testWidgets('is labelled, at least 44 to tap, and taps', (tester) async {
      var taps = 0;
      await pumpFox(
        tester,
        FoxIconButton(
          icon: Icons.search_rounded,
          tooltip: 'Search',
          size: 40,
          onPressed: () => taps++,
        ),
      );
      expect(find.bySemanticsLabel('Search'), findsOneWidget);
      expect(tester.getSize(find.byType(FoxIconButton)).height, 44);
      await tester.tap(find.byType(FoxIconButton));
      expect(taps, 1);
    });

    testWidgets('filledPrimary is the red + button', (tester) async {
      await pumpFox(
        tester,
        FoxIconButton(
          icon: Icons.add_rounded,
          tooltip: 'New post',
          variant: FoxIconButtonVariant.filledPrimary,
          onPressed: () {},
        ),
      );
      expect(
        _fillAbove(tester, find.byIcon(Icons.add_rounded)),
        _fox.primaryStrong,
      );
    });
  });

  group('FoxButton', () {
    testWidgets('primary is primaryStrong at the asked height', (
      tester,
    ) async {
      var taps = 0;
      await pumpFox(
        tester,
        FoxButton(label: "I'm in", height: 52, onPressed: () => taps++),
      );
      expect(tester.getSize(find.byType(TextButton)).height, 52);
      final style = tester.widget<TextButton>(find.byType(TextButton)).style!;
      expect(style.backgroundColor!.resolve({}), _fox.primaryStrong);
      await tester.tap(find.text("I'm in"));
      expect(taps, 1);
    });

    testWidgets('danger outline is danger text on a line border', (
      tester,
    ) async {
      await pumpFox(
        tester,
        FoxButton(
          label: 'Decline',
          variant: FoxButtonVariant.dangerOutline,
          pill: false,
          onPressed: () {},
        ),
      );
      final style = tester.widget<TextButton>(find.byType(TextButton)).style!;
      expect(style.foregroundColor!.resolve({}), _fox.danger);
      final shape = style.shape!.resolve({})! as RoundedRectangleBorder;
      expect(shape.side.color, _fox.line);
    });
  });

  group('FoxChip', () {
    Color colorOf(WidgetTester tester, String label) => tester
        .widget<Material>(
          find
              .ancestor(of: find.text(label), matching: find.byType(Material))
              .first,
        )
        .color!;

    testWidgets('off is surface; ink style on is an ink fill', (
      tester,
    ) async {
      await pumpFox(
        tester,
        Column(
          children: [
            FoxChip(label: 'All', selected: false, onTap: () {}),
            FoxChip(label: 'Unread', selected: true, onTap: () {}),
          ],
        ),
      );
      expect(colorOf(tester, 'All'), _fox.surface);
      expect(colorOf(tester, 'Unread'), _fox.ink);
    });

    testWidgets('soft style and a count badge', (tester) async {
      await pumpFox(
        tester,
        FoxChip(
          label: 'Requests',
          selected: true,
          style: FoxChipStyle.soft,
          count: 3,
          onTap: () {},
        ),
      );
      expect(find.text('3'), findsOneWidget);
      expect(colorOf(tester, 'Requests'), _fox.primarySoft);
    });
  });

  testWidgets('RoleChip has a star for Foxers; StatusChip has none', (
    tester,
  ) async {
    await pumpFox(
      tester,
      Column(
        children: [
          RoleChip(label: 'Venue Foxer', colors: _fox.roleVenue),
          StatusChip(label: 'Live', colors: _fox.statusLive),
        ],
      ),
    );
    expect(find.byIcon(Icons.star_rounded), findsOneWidget);
    expect(
      tester.widget<Text>(find.text('Live')).style!.color,
      _fox.statusLive.foreground,
    );
  });

  group('FoxAvatar', () {
    testWidgets('initial without a photo, online dot', (tester) async {
      await pumpFox(tester, const FoxAvatar(name: 'ana', online: true));
      expect(find.text('A'), findsOneWidget);
      expect(find.byKey(const Key('fox-avatar-online')), findsOneWidget);
    });

    testWidgets('group icon without a name', (tester) async {
      await pumpFox(tester, const FoxAvatar(square: true));
      expect(find.byIcon(Icons.group_rounded), findsOneWidget);
    });
  });

  testWidgets('VerifiedTick is location blue and says Verified', (
    tester,
  ) async {
    await pumpFox(tester, const VerifiedTick());
    final icon = tester.widget<Icon>(find.byType(Icon));
    expect(icon.color, _fox.location);
    expect(icon.semanticLabel, 'Verified');
  });

  testWidgets('showFoxSheet opens a titled sheet over the scrim', (
    tester,
  ) async {
    await pumpFox(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () => showFoxSheet<void>(
            context: context,
            title: 'Switch space',
            builder: (_) => const Text('BODY'),
          ),
          child: const Text('open'),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('Switch space'), findsOneWidget);
    expect(find.text('BODY'), findsOneWidget);
    expect(find.byType(FoxSheet), findsOneWidget);
    expect(
      tester.widget<ModalBarrier>(find.byType(ModalBarrier).last).color,
      _fox.scrim,
    );
  });

  testWidgets('FoxPopoverMenu rows tap, destructive ones in danger', (
    tester,
  ) async {
    var picked = '';
    await pumpFox(
      tester,
      FoxPopoverMenu(
        items: [
          FoxMenuItem(
            label: 'Mute',
            icon: Icons.notifications_off_rounded,
            onTap: () => picked = 'mute',
          ),
          FoxMenuItem(
            label: 'Delete',
            destructive: true,
            onTap: () => picked = 'delete',
          ),
        ],
      ),
    );
    expect(tester.getSize(find.byType(InkWell).first).height, 52);
    expect(tester.widget<Text>(find.text('Delete')).style!.color, _fox.danger);
    await tester.tap(find.text('Mute'));
    expect(picked, 'mute');
  });

  testWidgets('EyebrowLabel is upper case and muted', (tester) async {
    await pumpFox(tester, const EyebrowLabel('Pinned'));
    expect(find.text('PINNED'), findsOneWidget);
    expect(tester.widget<Text>(find.text('PINNED')).style!.color, _fox.muted);
  });

  testWidgets('UnderlineTabBar: active ink, others muted, taps switch', (
    tester,
  ) async {
    var tab = 0;
    await pumpFox(
      tester,
      UnderlineTabBar(
        labels: const ['Posts', 'Stamps', 'Saved'],
        selected: 0,
        onChanged: (i) => tab = i,
      ),
    );
    expect(tester.widget<Text>(find.text('Posts')).style!.color, _fox.ink);
    expect(tester.widget<Text>(find.text('Saved')).style!.color, _fox.muted);
    await tester.tap(find.text('Stamps'));
    expect(tab, 1);
  });

  testWidgets('SegmentedControl: selected segment is surface', (tester) async {
    var picked = 1;
    await pumpFox(
      tester,
      SizedBox(
        width: 300,
        child: SegmentedControl(
          labels: const ['Story', 'Poll'],
          selected: 1,
          onChanged: (i) => picked = i,
        ),
      ),
    );
    await tester.pumpAndSettle();
    final segment = tester.widget<AnimatedContainer>(
      find.ancestor(
        of: find.text('Poll'),
        matching: find.byType(AnimatedContainer),
      ),
    );
    expect((segment.decoration! as BoxDecoration).color, _fox.surface);
    await tester.tap(find.text('Story'));
    expect(picked, 0);
  });

  testWidgets('ReactionPicker raises the held emoji with its label', (
    tester,
  ) async {
    FoxReaction? picked;
    const set = [FoxReaction('👍', 'Like'), FoxReaction('❤️', 'Love')];
    await pumpFox(
      tester,
      Padding(
        padding: const EdgeInsets.only(top: 120),
        child: ReactionPicker(
          reactions: set,
          highlighted: 1,
          onPick: (r) => picked = r,
        ),
      ),
    );
    // Only the raised one shows its label chip.
    expect(find.text('Love'), findsOneWidget);
    expect(find.text('Like'), findsNothing);
    expect(find.bySemanticsLabel('Like'), findsOneWidget);
    await tester.tap(find.text('👍'));
    expect(picked?.label, 'Like');
  });

  group('tiles', () {
    testWidgets('VideoTile is 9:16 with a duration chip', (tester) async {
      await pumpFox(
        tester,
        SizedBox(
          width: 180,
          child: VideoTile(
            title: 'Rooftop set',
            duration: const Duration(minutes: 1, seconds: 5),
            onTap: () {},
          ),
        ),
      );
      final size = tester.getSize(find.byType(AspectRatio));
      expect(size.height / size.width, closeTo(16 / 9, 0.01));
      expect(find.text('1:05'), findsOneWidget);
      expect(
        tester.widget<Text>(find.text('Rooftop set')).style!.color,
        _fox.onMedia,
      );
    });

    testWidgets('VideoTile reads its caption once and can be activated', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpFox(
        tester,
        SizedBox(
          width: 180,
          child: VideoTile(
            title: 'Rooftop set',
            subtitle: 'Bea Santos',
            onTap: () {},
          ),
        ),
      );
      expect(
        tester.getSemantics(find.byType(VideoTile)),
        matchesSemantics(
          label: 'Rooftop set\nBea Santos',
          isButton: true,
          hasTapAction: true,
        ),
      );
      handle.dispose();
    });

    test('VideoTile.formatDuration', () {
      expect(VideoTile.formatDuration(const Duration(seconds: 42)), '0:42');
      expect(
        VideoTile.formatDuration(const Duration(hours: 1, seconds: 9)),
        '1:00:09',
      );
    });

    testWidgets('StampTile shows code, date and place', (tester) async {
      await pumpFox(
        tester,
        const SizedBox(
          width: 160,
          child: StampTile(
            areaCode: 'BGC',
            date: '08.11.26',
            place: 'Sky Hall',
            event: 'Rooftop night',
          ),
        ),
      );
      for (final text in ['BGC', '08.11.26', 'Sky Hall', 'Rooftop night']) {
        expect(find.text(text), findsOneWidget, reason: text);
      }
      expect(
        tester.widget<Text>(find.text('BGC')).style!.color,
        _fox.socialText,
      );
    });

    testWidgets('InkCard is ink with white text', (tester) async {
      await pumpFox(tester, const InkCard(child: Text('Balance')));
      final material = tester.widget<Material>(
        find
            .ancestor(of: find.text('Balance'), matching: find.byType(Material))
            .first,
      );
      expect(material.color, _fox.ink);
      final style = DefaultTextStyle.of(tester.element(find.text('Balance')));
      expect(style.style.color, _fox.onMedia);
    });
  });
}
