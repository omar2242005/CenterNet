import 'package:center_net/features/attendance/models/attendance.dart';
import 'package:center_net/features/grades/models/exam.dart';
import 'package:center_net/features/grades/models/score.dart';
import 'package:center_net/features/groups/models/group.dart';
import 'package:center_net/features/sessions/models/session.dart';
import 'package:center_net/features/student_area/models/child_data.dart';
import 'package:flutter_test/flutter_test.dart';

Group makeGroup(String id, String name, List<Map<String, dynamic>> slots,
    {String status = 'active'}) {
  return Group.fromMap(id, <String, dynamic>{
    'centerId': 'c1',
    'name': name,
    'teacherId': 't1',
    'createdBy': 'a1',
    'slots': slots,
    'status': status,
  });
}

Exam exam(String id, double max, {bool published = true, int day = 1}) {
  return Exam.fromMap(id, <String, dynamic>{
    'centerId': 'c1',
    'groupId': 'g1',
    'title': 'امتحان $id',
    'date': DateTime(2026, 11, day),
    'maxScore': max,
    'published': published,
    'createdBy': 'a1',
  });
}

Score score(String examId, String state, {double? value}) {
  return Score.fromMap('${examId}_s1', <String, dynamic>{
    'centerId': 'c1',
    'examId': examId,
    'studentId': 's1',
    'state': state,
    'score': value,
    'comment': '',
    'createdBy': 't1',
  });
}

Attendance att(String sessionId, String status, {bool voided = false}) {
  return Attendance.fromMap('${sessionId}_s1', <String, dynamic>{
    'centerId': 'c1',
    'sessionId': sessionId,
    'studentId': 's1',
    'status': status,
    'method': 'manual',
    'recordedBy': 't1',
    'voided': voided,
  });
}

void main() {
  group('buildSchedule', () {
    test('بيرتب من السبت وبعدين بالوقت، وبيتخطى المؤرشف', () {
      final entries = buildSchedule([
        makeGroup('g1', 'جبر', [
          {'weekday': 1, 'startMinutes': 600, 'durationMinutes': 60}, // اثنين
          {'weekday': 6, 'startMinutes': 900, 'durationMinutes': 60}, // سبت
        ]),
        makeGroup('g2', 'هندسة', [
          {'weekday': 6, 'startMinutes': 600, 'durationMinutes': 60}, // سبت أبكر
        ]),
        makeGroup('g3', 'قديمة', [
          {'weekday': 7, 'startMinutes': 600, 'durationMinutes': 60},
        ], status: 'archived'),
      ]);

      expect(
        entries.map((e) => '${e.group.name}:${e.slot.weekday}:${e.slot.startMinutes}'),
        ['هندسة:6:600', 'جبر:6:900', 'جبر:1:600'],
      );
    });
  });

  group('parseSessionWhen', () {
    test('صيغة سليمة', () {
      expect(parseSessionWhen('g1_20261119_1730'), DateTime(2026, 11, 19, 17, 30));
    });

    test('صيغة غريبة = null', () {
      expect(parseSessionWhen('abc'), isNull);
      expect(parseSessionWhen('g1_2026_1730'), isNull);
      expect(parseSessionWhen('g1_20261119_17xx'), isNull);
    });
  });

  group('buildAttendanceHistory', () {
    test('بيستبعد الملغي ويرتب الأحدث أولًا ويحسب الحضور', () {
      final history = buildAttendanceHistory(
        [
          att('g1_20261101_1700', 'present'),
          att('g1_20261108_1700', 'late'),
          att('g1_20261115_1700', 'excused'),
          att('g1_20261122_1700', 'present', voided: true),
        ],
        {'g1': 'جبر'},
      );

      expect(history.total, 3);
      expect(history.attended, 2); // حاضر + متأخر
      expect(history.rows.first.attendance.sessionId, 'g1_20261115_1700');
      expect(history.rows.first.groupName, 'جبر');
    });
  });

  group('buildUpdates', () {
    ChildSummary summary({
      required AttendanceHistory attendance,
      List<SessionEntry> sessions = const [],
    }) => ChildSummary(
      attendance: attendance,
      results: const ResultsData(items: [], average: null),
      sessions: sessions,
    );

    final now = DateTime(2026, 11, 30, 12);

    test('الحضور الملغي مش سطر حضور في آخر التحديثات', () {
      final history = buildAttendanceHistory(
        [
          att('g1_20261122_1700', 'present', voided: true),
          att('g1_20261115_1700', 'present'),
        ],
        {'g1': 'جبر'},
        sessions: const [],
        now: now,
      );
      // الملغي مش سطر ومش في العد، والسليم زي ما هو.
      expect(history.rows, hasLength(1));
      expect(history.rows.single.attendance.sessionId, 'g1_20261115_1700');
      expect(history.total, 1);
      expect(history.attended, 1);

      final items = buildUpdates(summary(attendance: history), now);
      final attendanceItems = items
          .where((i) => i.kind == UpdateKind.attendance)
          .toList();
      expect(attendanceItems, hasLength(1));
      expect(
        attendanceItems.single.when,
        parseSessionWhen('g1_20261115_1700'),
      );
    });

    test('الحضور السليم بيظهر سطر حضور ومفيش غياب', () {
      final history = buildAttendanceHistory(
        [att('g1_20261122_1700', 'present')],
        {'g1': 'جبر'},
        sessions: const [],
        now: now,
      );
      expect(history.absences, isEmpty);

      final items = buildUpdates(summary(attendance: history), now);
      expect(items.where((i) => i.kind == UpdateKind.attendance), hasLength(1));
      expect(items.where((i) => i.kind == UpdateKind.absence), isEmpty);
    });
  });

  group('امتحان قادم', () {
    final now = DateTime(2026, 11, 15, 12);
    Exam future(String id, int day, {DateTime? createdAt}) =>
        Exam.fromMap(id, <String, dynamic>{
          'centerId': 'c1',
          'groupId': 'g1',
          'title': 'امتحان $id',
          'date': DateTime(2026, 11, day),
          'maxScore': 20,
          'published': true,
          'createdBy': 'a1',
          'createdAt': ?createdAt,
        });

    test('buildUpdates بيطلّع القادم الأقرب أولًا والفايت مش قادم', () {
      final results = buildResults(
        [future('e1', 25), future('e2', 20), future('e3', 10)],
        const <Score>[],
      );
      final s = ChildSummary(
        attendance: const AttendanceHistory([], []),
        results: results,
        sessions: const [],
      );
      final items = buildUpdates(s, now)
          .where((i) => i.kind == UpdateKind.exam)
          .toList();
      expect(items.map((i) => i.title), ['امتحان e2', 'امتحان e1']);
      expect(s.nextExam(now)?.exam.id, 'e2');
    });

    test('isUnread: الجديد من وقت الإعلان مش من ميعاد الامتحان', () {
      UpdateItem item(DateTime? announced) => UpdateItem(
        kind: UpdateKind.exam,
        title: 'x',
        when: DateTime(2026, 11, 25),
        announcedAt: announced,
      );
      final seen = DateTime(2026, 11, 10);
      expect(isUnread(item(DateTime(2026, 11, 12)), seen, now), isTrue);
      expect(isUnread(item(DateTime(2026, 11, 9)), seen, now), isFalse);
      expect(isUnread(item(null), null, now), isTrue);
      expect(isUnread(item(null), seen, now), isFalse);
    });
  });

  group('buildResults', () {
    test('المتوسط من الدرجات المحسوبة بس في الامتحانات المنشورة', () {
      final data = buildResults(
        [
          exam('e1', 20, day: 1),
          exam('e2', 10, day: 2),
          exam('e3', 50, published: false, day: 3),
        ],
        [
          score('e1', 'scored', value: 15),
          score('e2', 'absent'),
          score('e3', 'scored', value: 50),
        ],
      );

      expect(data.items.map((r) => r.exam.id), ['e2', 'e1']); // الأحدث أولًا، من غير المسودة
      expect(data.average, closeTo(75, 0.0001)); // 15 من 20
      expect(data.items.first.score?.state, ScoreState.absent);
    });

    test('من غير درجات = متوسط null والامتحان لسه', () {
      final data = buildResults([exam('e1', 20)], const <Score>[]);
      expect(data.average, isNull);
      expect(data.items.single.score, isNull);
    });
  });

  group('الحصص بتواريخها', () {
    Session sess(String id) {
      return Session.fromMap(id, <String, dynamic>{
        'centerId': 'c1',
        'groupId': 'g1',
        'startAt': DateTime(2026, 11, 1, 17),
        'endAt': DateTime(2026, 11, 1, 18, 30),
        'status': 'scheduled',
        'createdBy': 'a1',
      });
    }

    final groups = {'g1': makeGroup('g1', 'جبر', [])};
    // 15 نوفمبر 2026 = الأحد، فأسبوعه بيبدأ السبت 14.
    final now = DateTime(2026, 11, 15, 10);
    final entries = buildSessionEntries(
      [
        sess('g1_20261128_1700'),
        sess('g1_20261114_1700'),
        sess('g1_20261121_1700'),
      ],
      groups,
    );

    test('weekStart بيرجع السبت', () {
      expect(weekStart(now), DateTime(2026, 11, 14));
    });

    test('الترتيب بالوقت والفلتر بالأسبوع', () {
      expect(entries.map((e) => e.when.day), [14, 21, 28]);
      expect(filterByWeek(entries, WeekFilter.thisWeek, now).length, 1);
      expect(filterByWeek(entries, WeekFilter.nextWeek, now).single.when.day, 21);
      expect(filterByWeek(entries, WeekFilter.all, now).length, 3);
    });

    test('أقرب حصة لسه مخلصتش', () {
      expect(nextSession(entries, now)?.when.day, 21);
      expect(nextSession(entries, DateTime(2026, 12, 1)), isNull);
    });

    test('الحصة الفاتتة من غير حضور = غياب', () {
      final past = buildSessionEntries(
        [sess('g1_20261110_1700'), sess('g1_20261112_1700')],
        groups,
      );
      final history = buildAttendanceHistory(
        [att('g1_20261112_1700', 'present')],
        {'g1': 'جبر'},
        sessions: past,
        now: now,
      );
      expect(history.absences.single.when.day, 10);
      expect(history.total, 2);
      expect(history.attended, 1);
    });
  });
  group('isUnread', () {
    final now = DateTime(2026, 11, 15, 12);
    UpdateItem item(DateTime? when) =>
        UpdateItem(kind: UpdateKind.attendance, title: 'جبر', when: when);

    test('عمره ما فتح الشاشة: كل اللي حصل يعتبر جديد', () {
      expect(isUnread(item(DateTime(2026, 11, 1)), null, now), isTrue);
    });

    test('اللي حصل بعد آخر فتح جديد، وقبله مقروء', () {
      final seen = DateTime(2026, 11, 10);
      expect(isUnread(item(DateTime(2026, 11, 12)), seen, now), isTrue);
      expect(isUnread(item(DateTime(2026, 11, 9)), seen, now), isFalse);
    });

    test('الحصة الجاية وسطر من غير تاريخ مش جديد', () {
      expect(isUnread(item(DateTime(2026, 11, 20)), null, now), isFalse);
      expect(isUnread(item(null), null, now), isFalse);
    });
  });
}
