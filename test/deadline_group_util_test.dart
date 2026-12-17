import 'package:flutter_test/flutter_test.dart';
import 'package:scheduly/app/core/utils/deadline_group_util.dart';
import 'package:scheduly/app/models/enums.dart';

void main() {
  final fixedNow = DateTime(2026, 12, 8, 10, 0); // Tuesday

  test('classifies null, overdue, today, this week, and later correctly', () {
    expect(
      DeadlineGroupUtil.classify(deadlineMs: null, hasTime: false, now: fixedNow),
      DeadlineGroup.noDeadline,
    );
    expect(
      DeadlineGroupUtil.classify(
        deadlineMs: DateTime(2026, 12, 7, 23, 59).millisecondsSinceEpoch,
        hasTime: false,
        now: fixedNow,
      ),
      DeadlineGroup.overdue,
    );
    expect(
      DeadlineGroupUtil.classify(
        deadlineMs: DateTime(2026, 12, 8, 18, 0).millisecondsSinceEpoch,
        hasTime: true,
        now: fixedNow,
      ),
      DeadlineGroup.today,
    );
    expect(
      DeadlineGroupUtil.classify(
        deadlineMs: DateTime(2026, 12, 11, 23, 59).millisecondsSinceEpoch,
        hasTime: false,
        now: fixedNow,
      ),
      DeadlineGroup.thisWeek,
    );
    expect(
      DeadlineGroupUtil.classify(
        deadlineMs: DateTime(2026, 12, 20, 23, 59).millisecondsSinceEpoch,
        hasTime: false,
        now: fixedNow,
      ),
      DeadlineGroup.later,
    );
  });
}
