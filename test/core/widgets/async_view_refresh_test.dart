import 'package:center_net/core/errors/failure.dart';
import 'package:center_net/core/state/view_state.dart';
import 'package:center_net/core/widgets/async_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';

void main() {
  late ViewState<List<String>> state;
  late int refreshes;
  late StateSetter rebuild;

  Widget host({bool withRefresh = true}) {
    return StatefulBuilder(
      builder: (context, setState) {
        rebuild = setState;
        return AsyncView<List<String>>(
          state: state,
          emptyMessage: 'فاضي',
          onRetry: () {},
          onRefresh: withRefresh
              ? () async {
                  refreshes++;
                  // زي الـ cubit: تحميل ثم نجاح.
                  rebuild(() => state = const ViewLoading());
                  await Future<void>.delayed(const Duration(milliseconds: 50));
                  rebuild(() => state = const ViewSuccess(['أ', 'ب']));
                }
              : null,
          builder: (_, items) => ListView(
            children: [for (final i in items) ListTile(title: Text(i))],
          ),
        );
      },
    );
  }

  setUp(() {
    state = const ViewSuccess(['أ']);
    refreshes = 0;
  });

  testWidgets('السحب على قايمة قصيرة بينادي onRefresh وبيحدّث', (t) async {
    await t.pumpApp(host());
    await t.pumpAndSettle();
    await t.fling(find.byType(ListView), const Offset(0, 300), 1000);
    await t.pump();
    await t.pump(const Duration(milliseconds: 20));
    // أثناء التحميل القايمة القديمة لسه ظاهرة (مفيش دوّامة بدالها).
    expect(find.text('أ'), findsOneWidget);
    await t.pumpAndSettle();
    expect(refreshes, 1);
    expect(find.text('ب'), findsOneWidget);
  });

  testWidgets('الحالة الفاضية قابلة للسحب', (t) async {
    state = const ViewEmpty();
    await t.pumpApp(host());
    await t.pumpAndSettle();
    await t.fling(find.text('فاضي'), const Offset(0, 300), 1000);
    await t.pumpAndSettle();
    expect(refreshes, 1);
  });

  testWidgets('حالة الخطأ قابلة للسحب', (t) async {
    state = const ViewFailed(Failure.network());
    await t.pumpApp(host());
    await t.pumpAndSettle();
    await t.fling(find.byIcon(Icons.error_outline), const Offset(0, 300), 1000);
    await t.pumpAndSettle();
    expect(refreshes, 1);
  });

  testWidgets('من غير onRefresh مفيش RefreshIndicator', (t) async {
    await t.pumpApp(host(withRefresh: false));
    await t.pumpAndSettle();
    expect(find.byType(RefreshIndicator), findsNothing);
  });

  testWidgets('السحب مبيزحزحش المحتوى بعيد (فيزياء المنصة محفوظة)', (t) async {
    await t.pumpApp(
      AsyncView<List<String>>(
        state: const ViewSuccess(['أ']),
        onRefresh: () => Future<void>.delayed(const Duration(seconds: 1)),
        builder: (_, items) => ListView(
          children: [for (final i in items) ListTile(title: Text(i))],
        ),
      ),
    );
    await t.pumpAndSettle();
    final before = t.getTopLeft(find.text('أ')).dy;
    final g = await t.startGesture(const Offset(200, 200));
    await g.moveBy(const Offset(0, 100));
    await t.pump();
    await g.moveBy(const Offset(0, 100));
    await t.pump();
    await g.up();
    await t.pump(const Duration(seconds: 3));
    expect(t.getTopLeft(find.text('أ')).dy - before, lessThan(5));
    await t.pumpAndSettle();
  });
}
