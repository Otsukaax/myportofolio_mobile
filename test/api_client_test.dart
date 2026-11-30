import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:myportofolio_mobile/models/education.dart';
import 'package:myportofolio_mobile/services/api_client.dart';

void main() {
  group('ApiClient', () {
    const baseUrl = 'http://localhost:8000';

    test('getEducations mengembalikan List<Education> saat 200', () async {
      final mockClient = MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.toString(), '$baseUrl/api/v1/educations/');
        expect(request.headers['Accept'], 'application/json');

        return http.Response(
          jsonEncode([
            {
              'id': 'edu-1',
              'institution': 'Universitas Indonesia',
              'degree': 'S1 Ilmu Komputer',
              'gpa': '3.85',
              'started_at': '2025-08-01',
              'ended_at': null,
              'is_current': true,
              'star_count': 2,
              'is_starred': false,
              'starred_by_names': 'alice, bob',
            },
          ]),
          200,
        );
      });

      final api = ApiClient(client: mockClient, baseUrl: baseUrl);
      final result = await api.getEducations();

      expect(result.length, 1);
      expect(result.first.id, 'edu-1');
      expect(result.first.institution, 'Universitas Indonesia');
      expect(result.first.degree, 'S1 Ilmu Komputer');
      expect(result.first.gpa, '3.85');
      expect(result.first.startedAt, '2025-08-01');
      expect(result.first.endedAt, isNull);
      expect(result.first.isCurrent, isTrue);
      expect(result.first.starCount, 2);
      expect(result.first.isStarred, isFalse);
      expect(result.first.starredByNames, 'alice, bob');
    });

    test('createEducation mengirim header Token dan mengecualikan field read-only saat 201', () async {
      final mockClient = MockClient((request) async {
        expect(request.method, 'POST');
        expect(request.url.toString(), '$baseUrl/api/v1/educations/');
        expect(request.headers['Authorization'], 'Token secret-token');

        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body['institution'], 'Universitas Indonesia');
        expect(body['degree'], 'S1 Ilmu Komputer');
        expect(body['gpa'], '3.90');
        expect(body['started_at'], '2025-08-01');
        expect(body['ended_at'], isNull);
        // Pastikan field read-only tidak ikut dikirim
        expect(body.containsKey('id'), isFalse);
        expect(body.containsKey('is_current'), isFalse);
        expect(body.containsKey('star_count'), isFalse);
        expect(body.containsKey('is_starred'), isFalse);
        expect(body.containsKey('starred_by_names'), isFalse);

        return http.Response(
          jsonEncode({
            'id': 'edu-2',
            'institution': 'Universitas Indonesia',
            'degree': 'S1 Ilmu Komputer',
            'gpa': '3.90',
            'started_at': '2025-08-01',
            'ended_at': null,
            'is_current': true,
            'star_count': 0,
            'is_starred': false,
            'starred_by_names': '',
          }),
          201,
        );
      });

      final api = ApiClient(client: mockClient, baseUrl: baseUrl);
      const input = Education(
        id: 'ignored-id',
        institution: 'Universitas Indonesia',
        degree: 'S1 Ilmu Komputer',
        gpa: '3.90',
        startedAt: '2025-08-01',
      );
      final created = await api.createEducation(input, token: 'secret-token');

      expect(created.id, 'edu-2');
      expect(created.isCurrent, isTrue);
    });

    test(
      'createEducation melempar ApiException(401) saat token ditolak',
      () async {
        final mockClient = MockClient((request) async {
          return http.Response('{"detail": "Invalid token."}', 401);
        });

        final api = ApiClient(client: mockClient, baseUrl: baseUrl);
        const input = Education(
          institution: 'UI',
          degree: 'CS',
          startedAt: '2025-08-01',
        );

        await expectLater(
          () => api.createEducation(input, token: 'bad-token'),
          throwsA(
            isA<ApiException>().having((e) => e.statusCode, 'statusCode', 401),
          ),
        );
      },
    );

    test(
      'getEducations melempar ApiException saat status non-2xx (500)',
      () async {
        final mockClient = MockClient((request) async {
          return http.Response('Server Error', 500);
        });

        final api = ApiClient(client: mockClient, baseUrl: baseUrl);

        await expectLater(
          api.getEducations,
          throwsA(
            isA<ApiException>().having((e) => e.statusCode, 'statusCode', 500),
          ),
        );
      },
    );

    test(
      'obtainToken dan logout memakai endpoint dan header yang benar',
      () async {
        final mockClient = MockClient((request) async {
          if (request.url.path == '/api/v1/auth/token/') {
            final body = jsonDecode(request.body) as Map<String, dynamic>;
            expect(body['username'], 'azka');
            expect(body['password'], 'pass123');
            return http.Response(jsonEncode({'token': 'tok-123'}), 200);
          }
          if (request.url.path == '/api/v1/auth/logout/') {
            expect(request.headers['Authorization'], 'Token tok-123');
            return http.Response('', 204);
          }
          return http.Response('Not Found', 404);
        });

        final api = ApiClient(client: mockClient, baseUrl: baseUrl);
        final token = await api.obtainToken('azka', 'pass123');
        expect(token, 'tok-123');
        await api.logout(token: token);
      },
    );
  });
}
