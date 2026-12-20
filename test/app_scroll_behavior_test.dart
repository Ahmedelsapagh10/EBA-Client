import 'package:eba_client/config/themes/app_scroll_behavior.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
    for (final short in [false, true]) {
      testWidgets(
        '$platform pins the top, refreshes and bounces at the bottom (short: $short)',
        (t) async {
          final controller = ScrollController();
          addTearDown(controller.dispose);
          var refreshes = 0;
          const header = Key('header');
          await t.pumpWidget(
            MaterialApp(
              scrollBehavior: const AppScrollBehavior(),
              theme: ThemeData(platform: platform),
              home: Scaffold(
                body: RefreshIndicator(
                  onRefresh: () async {
                    refreshes++;
                  },
                  child: CustomScrollView(
                    controller: controller,
                    physics: const AlwaysScrollableScrollPhysics(),
                    slivers: [
                      const SliverToBoxAdapter(
                        child: SizedBox(key: header, height: 64),
                      ),
                      if (!short)
                        const SliverToBoxAdapter(child: SizedBox(height: 1400)),
                    ],
                  ),
                ),
              ),
            ),
          );
          final start = t.getTopLeft(find.byKey(header));
          final pull = await t.startGesture(const Offset(200, 80));
          await pull.moveBy(const Offset(0, 30));
          await pull.moveBy(const Offset(0, 300));
          await t.pump();
          expect(controller.offset, controller.position.minScrollExtent);
          expect(t.getTopLeft(find.byKey(header)), start);
          expect(find.byType(StretchingOverscrollIndicator), findsNothing);
          await pull.up();
          await t.pumpAndSettle();
          expect(refreshes, 1);

          final bottom = controller.position.maxScrollExtent;
          controller.jumpTo(bottom);
          await t.pump();
          final push = await t.startGesture(const Offset(200, 480));
          await push.moveBy(const Offset(0, -30));
          await push.moveBy(const Offset(0, -100));
          await t.pump();
          expect(controller.offset, greaterThan(bottom));
          await push.up();
          await t.pumpAndSettle();
          expect(controller.offset, closeTo(bottom, .01));
          expect(refreshes, 1);
        },
      );
    }

    testWidgets('$platform preserves native horizontal scrolling', (t) async {
      final controller = ScrollController();
      addTearDown(controller.dispose);
      await t.pumpWidget(
        MaterialApp(
          scrollBehavior: const AppScrollBehavior(),
          theme: ThemeData(platform: platform),
          home: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            controller: controller,
            child: const SizedBox(width: 1600),
          ),
        ),
      );
      final gesture = await t.startGesture(const Offset(200, 200));
      await gesture.moveBy(const Offset(30, 0));
      await gesture.moveBy(const Offset(120, 0));
      await t.pump();
      expect(
        controller.offset,
        platform == TargetPlatform.iOS ? lessThan(0) : equals(0),
      );
      await gesture.up();
      await t.pumpAndSettle();
    });
  }

  testWidgets('reversed lists clamp a fling at the physical top', (t) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await t.pumpWidget(
      MaterialApp(
        scrollBehavior: const AppScrollBehavior(),
        home: ListView(
          reverse: true,
          controller: controller,
          children: const [SizedBox(height: 1400)],
        ),
      ),
    );
    final top = controller.position.maxScrollExtent;
    controller.jumpTo(top - 180);
    var furthest = controller.offset;
    controller.addListener(() {
      if (controller.offset > furthest) furthest = controller.offset;
    });
    await t.fling(find.byType(ListView), const Offset(0, 120), 2000);
    await t.pumpAndSettle();
    expect(furthest, top);
    expect(controller.offset, top);
  });
}
