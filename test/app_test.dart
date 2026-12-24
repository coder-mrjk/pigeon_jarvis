import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:pigeon/ai/ai_client.dart';
import 'package:pigeon/core/router.dart';
import 'package:pigeon/core/theme.dart';
import 'package:pigeon/data/auth_repo.dart';
import 'package:pigeon/data/kx_auth.dart';
import 'package:pigeon/data/models.dart';
import 'package:pigeon/data/post_repo.dart';
import 'package:pigeon/data/providers.dart';
import 'package:pigeon/features/chat/message_bubble.dart';
import 'package:pigeon/features/chat/poll_sheet.dart';
import 'package:pigeon/features/home/compose.dart';

double _contrast(Color a, Color b) {
  final high = max(a.computeLuminance(), b.computeLuminance());
  final low = min(a.computeLuminance(), b.computeLuminance());
  return (high + 0.05) / (low + 0.05);
}

void main() {
  group('colours keep 4.5:1 contrast', () {
    for (final (name, t) in [('dark', Tokens.dark), ('light', Tokens.light)]) {
      test('$name theme text', () {
        final text = {
          'text': t.text,
          'textSoft': t.textSoft,
          'textFaint': t.textFaint,
          'blue': t.blue,
          'pink': t.pink,
          'ai': t.ai,
          'aiViolet': t.aiViolet,
          'success': t.success,
          'danger': t.danger,
        };
        for (final bg in [t.background, t.surface, t.surfaceHigh]) {
          for (final e in text.entries) {
            expect(
              _contrast(e.value, bg),
              greaterThanOrEqualTo(4.5),
              reason: '${e.key} on $bg',
            );
          }
        }
      });
    }

    test('white on gradients and badges', () {
      final fills = [
        ...Tokens.brandGradient.colors,
        for (final g in storyGradients) ...g,
        Tokens.badge,
      ];
      for (final fill in fills) {
        expect(
          _contrast(Colors.white, fill),
          greaterThanOrEqualTo(4.5),
          reason: '$fill',
        );
      }
    });
  });

  test('each session state has one place to be', () {
    expect(redirectFor(SessionStatus.signedOut, '/home'), '/sign-in');
    expect(redirectFor(SessionStatus.signedOut, '/sign-in'), isNull);
    expect(redirectFor(SessionStatus.signedOut, '/legal/privacy'), isNull);
    expect(redirectFor(SessionStatus.needsProfile, '/home'), '/setup');
    expect(redirectFor(SessionStatus.needsUnlock, '/chat/x'), '/unlock');
    expect(redirectFor(SessionStatus.ready, '/sign-in'), '/home');
    expect(redirectFor(SessionStatus.ready, '/chat/x'), isNull);
  });

  test('the email form accepts mailboxes, not KX IDs', () {
    expect(AuthRepo.isEmail(' Jai@example.com '), isTrue);
    expect(AuthRepo.isEmail('jai'), isFalse);
    expect(AuthRepo.isEmail('jai@kxlabs.id'), isFalse);
  });

  test('the KX helper reply is read safely', () {
    expect(KxAuth.readHelperReply(http.Response('{"token":"t"}', 200)), {
      'token': 't',
    });
    expect(
      () => KxAuth.readHelperReply(http.Response('{"error":"No."}', 409)),
      throwsA(isA<KxException>().having((e) => e.message, 'message', 'No.')),
    );
    expect(
      () => KxAuth.readHelperReply(http.Response('<html>', 502)),
      throwsA(isA<KxException>()),
    );
    expect(KxAuth.isKxUser('kx_abc'), isTrue);
    expect(KxAuth.isKxUser('abc'), isFalse);
  });

  test('feed authors are queried in groups the rules can check', () {
    final groups = PostRepo.chunk(List.generate(20, (i) => '$i'));
    expect(groups.map((g) => g.length), [8, 8, 4]);
  });

  group('AI client', () {
    test('merges consecutive turns and starts with the user', () {
      final turns = AiClient.normalize(const [
        AiTurn(false, 'welcome'),
        AiTurn(true, 'one'),
        AiTurn(true, 'two'),
        AiTurn(false, 'ok'),
      ]);
      expect(turns.map((t) => t.text), ['one\n\ntwo', 'ok']);
    });

    for (final (provider, body) in [
      (
        AiProvider.gemini,
        'data: {"candidates":[{"content":{"parts":[{"text":"Hel"}]}}]}\n\n'
            'data: {"candidates":[{"content":{"parts":[{"text":"lo"}]}}]}\n\n',
      ),
      (
        AiProvider.openai,
        'data: {"choices":[{"delta":{"content":"Hel"}}]}\n\n'
            'data: {"choices":[{"delta":{"content":"lo"}}]}\n\ndata: [DONE]\n\n',
      ),
    ]) {
      test(
        'streams ${provider.name} and keeps the key out of the URL',
        () async {
          late http.BaseRequest seen;
          final client = AiClient(
            provider: provider,
            apiKey: 'secret-key',
            model: 'm',
            clientFactory: () => MockClient.streaming((request, _) async {
              seen = request;
              return http.StreamedResponse(Stream.value(body.codeUnits), 200);
            }),
          );
          final parts = await client
              .stream(system: 's', turns: const [AiTurn(true, 'hi')])
              .toList();
          expect(parts, ['Hel', 'lo']);
          expect(seen.url.toString(), isNot(contains('secret-key')));
          expect(seen.headers.values.join(), contains('secret-key'));
        },
      );
    }

    test('explains a rejected key instead of inventing an answer', () async {
      final client = AiClient(
        provider: AiProvider.openai,
        apiKey: 'bad',
        model: 'm',
        clientFactory: () => MockClient(
          (_) async => http.Response('{"error":{"message":"no"}}', 401),
        ),
      );
      await expectLater(
        client.complete(system: 's', prompt: 'p'),
        throwsA(
          isA<AiException>().having(
            (e) => e.message,
            'message',
            contains('rejected'),
          ),
        ),
      );
    });
  });

  for (final brightness in Brightness.values) {
    testWidgets('message bubbles fit a 320px screen (${brightness.name})', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      var voted = -1;

      Widget bubble(Message m, {bool mine = false}) => MessageBubble(
        message: m,
        mine: mine,
        myId: 'me',
        memberCount: 2,
        onLongPress: () {},
        onReply: () {},
        onVote: (i) => voted = i,
        onReact: (_) {},
      );
      final at = DateTime(2026, 1, 1, 9);
      await tester.pumpWidget(
        MaterialApp(
          theme: buildTheme(brightness, useWebFonts: false),
          home: Scaffold(
            body: SingleChildScrollView(
              child: Column(
                children: [
                  bubble(
                    Message(
                      id: '1',
                      senderId: 'me',
                      createdAt: at,
                      kind: MessageKind.text,
                      body: MessageBody(
                        text: 'A very long message ' * 12,
                        replyPreview: 'earlier',
                        replySender: 'Sam',
                      ),
                      reactions: const {'x': '❤️'},
                    ),
                    mine: true,
                  ),
                  bubble(
                    Message(
                      id: '2',
                      senderId: 'sam',
                      createdAt: at,
                      kind: MessageKind.poll,
                      body: const MessageBody(
                        text: 'Lunch?',
                        pollOptions: ['Dosa', 'Pizza'],
                      ),
                    ),
                  ),
                  bubble(
                    Message(
                      id: '3',
                      senderId: 'sam',
                      createdAt: at,
                      kind: MessageKind.text,
                      deleted: true,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('Message deleted'), findsOneWidget);
      await tester.ensureVisible(find.text('Pizza'));
      await tester.tap(find.text('Pizza'));
      expect(voted, 1);
    });
  }

  test('a poll needs a question and two different options', () {
    expect(pollFrom('', ['a', 'b']), isNull);
    expect(pollFrom('Dinner?', ['Dosa', ' ']), isNull);
    expect(pollFrom('Dinner?', ['Dosa', 'dosa ']), isNull);
    final poll = pollFrom(' Dinner? ', ['Dosa', '', ' Pizza ', 'Dosa'])!;
    expect(poll.question, 'Dinner?');
    expect(poll.options, ['Dosa', 'Pizza']);
  });

  testWidgets('the poll form sends only when it is complete', (tester) async {
    PollDraft? sent;
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(Brightness.dark, useWebFonts: false),
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async => sent = await showPollSheet(context),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Send poll'));
    await tester.pumpAndSettle();
    expect(sent, isNull);
    await tester.enterText(find.byType(TextField).at(0), 'Dinner?');
    await tester.enterText(find.byType(TextField).at(1), 'Dosa');
    await tester.enterText(find.byType(TextField).at(2), 'Pizza');
    await tester.pump();
    await tester.tap(find.text('Send poll'));
    await tester.pumpAndSettle();
    expect(sent?.options, ['Dosa', 'Pizza']);
  });
}
