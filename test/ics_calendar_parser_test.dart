import 'package:flutter_test/flutter_test.dart';
import 'package:scheduly/app/core/utils/ics_calendar_parser.dart';
import 'package:scheduly/app/models/enums.dart';

void main() {
  final parser = IcsCalendarParser();

  test('parses unfolded RFC-5545 VEVENT blocks into course and task candidates', () {
    const ics = 'BEGIN:VCALENDAR\r\n'
        'BEGIN:VEVENT\r\n'
        'UID:ev1@eldiru\r\n'
        'SUMMARY:UTS Pemrograman\r\n'
        ' Mobile Lanjut\r\n'
        'CATEGORIES:Pemrograman Mobile\r\n'
        'DTSTART:20261215T090000Z\r\n'
        'DESCRIPTION:Kumpul PDF\\, maksimal 5MB\r\n'
        'END:VEVENT\r\n'
        'END:VCALENDAR\r\n';

    final bundle = parser.parse(ics);
    expect(bundle.courses.length, 1);
    expect(bundle.courses.first.name, 'Pemrograman Mobile');
    expect(bundle.tasks.length, 1);
    expect(bundle.tasks.first.title, 'UTS PemrogramanMobile Lanjut');
    expect(bundle.tasks.first.priority, TaskPriority.high);
    expect(bundle.tasks.first.notes, 'Kumpul PDF, maksimal 5MB');
  });
}
