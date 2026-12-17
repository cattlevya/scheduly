import 'package:flutter_test/flutter_test.dart';
import 'package:scheduly/app/models/campus_sync_models.dart';
import 'package:scheduly/app/services/campus_web_extractors.dart';

void main() {
  test('parses Teraversa payload including profile, courses, and day normalization', () {
    const raw = '''
    {
      "sessionExpired": false,
      "profile": {
        "name": "ALI MUHAMMAD FIRDAUS",
        "nim": "h1d024102",
        "major": "S1 Informatika",
        "semester": "5"
      },
      "courses": [
        {
          "name": "Pemrograman Mobile",
          "code": "IF2301",
          "dayName": "Selasa",
          "startTime": "8.00",
          "endTime": "09.40",
          "room": "Lab L.3",
          "sks": 3
        }
      ],
      "tasks": []
    }
    ''';

    final bundle = CampusWebExtractors.parseWebExtractionJson(
      CampusPortal.teraversa,
      raw,
    );
    expect(bundle.sessionExpired, isFalse);
    expect(bundle.profile?.name, 'Ali Muhammad Firdaus');
    expect(bundle.profile?.nim, 'H1D024102');
    expect(bundle.courses.length, 1);
    expect(bundle.courses.first.dayOfWeek, 2);
    expect(bundle.courses.first.startTime, '08:00');
  });

  test('recognizes KORI CAS login redirect and Teraversa home URLs', () {
    expect(
      CampusWebExtractors.isEldiruLoginRedirectUrl('https://kori.unsoed.ac.id/login'),
      isTrue,
    );
    expect(
      CampusWebExtractors.isEldiruAuthenticatedUrl('https://eldiru.unsoed.ac.id/my/'),
      isTrue,
    );
    expect(
      CampusWebExtractors.isTeraversaHomeUrl('https://teraversa.unsoed.ac.id/mobile/homemhs'),
      isTrue,
    );
    expect(
      CampusWebExtractors.isTeraversaHomeUrl('https://teraversa.unsoed.ac.id/auth/unsoed/redirect'),
      isFalse,
    );
  });
}
