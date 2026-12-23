import 'dart:convert';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pigeon/data/chat_repo.dart';
import 'package:pigeon/data/crypto.dart';
import 'package:pigeon/data/models.dart';

void main() {
  final message = utf8.encode('hello pigeon');

  test('a sealed message opens only with the same key and context', () async {
    final key = PigeonCrypto.randomBytes(32);
    final sealed = await PigeonCrypto.seal(
      message,
      key,
      context: 'chat|alice|1',
    );
    expect(
      utf8.decode(
        await PigeonCrypto.open(sealed, key, context: 'chat|alice|1'),
      ),
      'hello pigeon',
    );

    for (final attempt in [
      () => PigeonCrypto.open(
        sealed,
        PigeonCrypto.randomBytes(32),
        context: 'chat|alice|1',
      ),
      () => PigeonCrypto.open(sealed, key, context: 'chat|mallory|1'),
      () => PigeonCrypto.open(sealed, key, context: 'other|alice|1'),
    ]) {
      await expectLater(
        attempt(),
        throwsA(isA<SecretBoxAuthenticationError>()),
      );
    }
  });

  test('a wrapped chat key opens for the recipient and nobody else', () async {
    final alice = await PigeonCrypto.generateIdentity();
    final bob = await PigeonCrypto.generateIdentity();
    final eve = await PigeonCrypto.generateIdentity();
    final chatKey = PigeonCrypto.randomBytes(32);

    final wrapped = await PigeonCrypto.wrapKey(
      chatKey: chatKey,
      mine: alice,
      recipientPublicKey: bob.publicKey,
      context: 'c|1',
    );
    final opened = await PigeonCrypto.unwrapKey(
      wrapped: WrappedKey.fromMap(wrapped.toMap()),
      mine: bob,
      context: 'c|1',
    );
    expect(opened, chatKey);
    await expectLater(
      PigeonCrypto.unwrapKey(wrapped: wrapped, mine: eve, context: 'c|1'),
      throwsA(isA<SecretBoxAuthenticationError>()),
    );
  });

  test('the key backup needs the passphrase', () async {
    final keys = await PigeonCrypto.generateIdentity();
    // Fewer iterations than production, to keep the test quick.
    final backup = await PigeonCrypto.backupIdentity(
      keys,
      'correct horse battery',
      iterations: 1000,
    );
    expect(jsonEncode(backup), isNot(contains(base64Encode(keys.privateKey))));
    expect(
      await PigeonCrypto.restoreIdentity(backup, 'wrong passphrase'),
      isNull,
    );
    final restored = await PigeonCrypto.restoreIdentity(
      backup,
      'correct horse battery',
    );
    expect(restored!.publicKey, keys.publicKey);
  });

  test('both people see the same safety number', () async {
    expect(
      await PigeonCrypto.safetyNumber('a', 'b'),
      await PigeonCrypto.safetyNumber('b', 'a'),
    );
    expect(
      await PigeonCrypto.safetyNumber('a', 'b'),
      isNot(await PigeonCrypto.safetyNumber('a', 'c')),
    );
  });

  test('a chat needs a new key when members or their keys change', () {
    Profile person(String id, String key) =>
        Profile(id: id, displayName: id, username: id, publicKey: key);
    Chat chat(List<String> members) => Chat(
      id: 'c',
      isGroup: true,
      members: members,
      admins: const [],
      ownerId: 'a',
      epoch: 1,
      keys: const {
        '1': {
          'a': {'to': 'ka'},
          'b': {'to': 'kb'},
        },
      },
      lastAt: DateTime(2026),
    );
    final a = person('a', 'ka');
    final b = person('b', 'kb');
    expect(ChatRepo.needsNewKey(chat(['a', 'b']), [a, b]), isFalse);
    expect(
      ChatRepo.needsNewKey(chat(['a']), [a]),
      isTrue,
      reason: 'someone left',
    );
    expect(
      ChatRepo.needsNewKey(chat(['a', 'b', 'c']), [a, b, person('c', 'kc')]),
      isTrue,
      reason: 'someone joined',
    );
    expect(
      ChatRepo.needsNewKey(chat(['a', 'b']), [a, person('b', 'new')]),
      isTrue,
      reason: 'b has a new device key',
    );
  });
}
