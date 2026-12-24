import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:orbitsproject/config.dart';
import 'package:orbitsproject/pages/devicedetailpage.dart';

/// Acts like the server: `/change` stores the opposite of the status it is sent.
Future<void> pressChangeStatus(
  WidgetTester tester, {
  required int statusBefore,
  required int statusAfter,
}) async {
  var status = statusBefore;
  final sent = <String, dynamic>{};

  final client = MockClient((request) async {
    final body = jsonDecode(request.body) as Map<String, dynamic>;
    expect(request.url.toString(), startsWith('$apiBaseUrl/'));
    switch (request.url.path) {
      case '/find':
        return http.Response(jsonEncode([{'Status': status}]), 200);
      case '/change':
        sent['/change'] = body['st'];
        status = body['st'] == 1 ? 0 : 1;
        return http.Response('Done', 200);
      default:
        sent[request.url.path] = body['st'];
        return http.Response('Relay status sent successfully', 200);
    }
  });

  await http.runWithClient(() async {
    await tester.pumpWidget(
      const MaterialApp(home: DeviceDetailPage(deviceId: 'D1')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Change Status'));
    await tester.pumpAndSettle();
  }, () => client);

  expect(status, statusAfter);
  expect(sent, {'/change': statusBefore, '/relayChange': statusBefore});

  // Removes the page, which stops its refresh timer
  await tester.pumpWidget(const SizedBox());
}

void main() {
  testWidgets('Change Status turns a stopped device on', (tester) async {
    await pressChangeStatus(tester, statusBefore: 0, statusAfter: 1);
  });

  testWidgets('Change Status turns a running device off', (tester) async {
    await pressChangeStatus(tester, statusBefore: 1, statusAfter: 0);
  });
}
