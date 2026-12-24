// Security rules tests. Run with: npm test   (from test_rules/)
import { readFileSync } from 'node:fs';
import { after, before, beforeEach, test } from 'node:test';
import {
  initializeTestEnvironment, assertFails, assertSucceeds,
} from '@firebase/rules-unit-testing';
import {
  doc, getDoc, setDoc, updateDoc, deleteDoc, collection, query, where, orderBy,
  limit, getDocs, writeBatch, serverTimestamp, Timestamp, Bytes,
} from 'firebase/firestore';

let env;
const db = (uid) => env.authenticatedContext(uid).firestore();
const anon = () => env.unauthenticatedContext().firestore();

before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'demo-pigeon',
    firestore: { rules: readFileSync('../firestore.rules', 'utf8') },
  });
});
after(() => env.cleanup());

beforeEach(async () => {
  await env.clearFirestore();
  await env.withSecurityRulesDisabled(async (ctx) => {
    const a = ctx.firestore();
    for (const [id, isPrivate] of [['alice', false], ['bob', false], ['carol', true], ['eve', false]]) {
      await setDoc(doc(a, 'usernames', id), { uid: id });
      await setDoc(doc(a, 'users', id), {
        displayName: id, username: id, bio: '', isPrivate, publicKey: 'k',
      });
    }
  });
});

const seed = (fn) => env.withSecurityRulesDisabled((ctx) => fn(ctx.firestore()));

const chatDoc = (extra = {}) => ({
  type: 'direct', members: ['alice', 'bob'], admins: [], ownerId: 'alice',
  epoch: 1, keys: { 1: {} }, lastAt: Timestamp.now(), ...extra,
});
const message = (senderId) => ({
  senderId, createdAt: serverTimestamp(), epoch: 1, nonce: 'n', cipher: 'c', kind: 'text',
});

test('signed-out users can read nothing', async () => {
  await assertFails(getDoc(doc(anon(), 'users', 'alice')));
});

test('unknown collections are denied', async () => {
  await assertFails(setDoc(doc(db('alice'), 'anything', 'x'), { a: 1 }));
});

test('a stranger cannot read or post in someone else\'s chat', async () => {
  await seed((a) => setDoc(doc(a, 'chats', 'alice_bob'), chatDoc()));
  await seed((a) => setDoc(doc(a, 'chats/alice_bob/messages/m1'), { senderId: 'alice', cipher: 'c' }));
  await assertFails(getDoc(doc(db('eve'), 'chats', 'alice_bob')));
  await assertFails(getDoc(doc(db('eve'), 'chats/alice_bob/messages/m1')));
  await assertFails(setDoc(doc(db('eve'), 'chats/alice_bob/messages/m2'), message('eve')));
  await assertFails(updateDoc(doc(db('eve'), 'chats', 'alice_bob'), { members: ['alice', 'bob', 'eve'] }));
  await assertSucceeds(getDoc(doc(db('bob'), 'chats/alice_bob/messages/m1')));
});

test('members can start a direct chat and send as themselves only', async () => {
  await assertSucceeds(getDoc(doc(db('alice'), 'chats', 'alice_bob')));
  await assertSucceeds(setDoc(doc(db('alice'), 'chats', 'alice_bob'), chatDoc()));
  await assertSucceeds(setDoc(doc(db('alice'), 'chats/alice_bob/messages/m1'), message('alice')));
  await assertFails(setDoc(doc(db('alice'), 'chats/alice_bob/messages/m2'), message('bob')));
});

test('chat list query returns only your chats', async () => {
  await seed((a) => setDoc(doc(a, 'chats', 'alice_bob'), chatDoc()));
  await assertSucceeds(getDocs(query(collection(db('alice'), 'chats'),
    where('members', 'array-contains', 'alice'), orderBy('lastAt', 'desc'))));
  await assertFails(getDocs(collection(db('eve'), 'chats')));
});

test('others may react but not rewrite a message', async () => {
  await seed((a) => setDoc(doc(a, 'chats', 'alice_bob'), chatDoc()));
  await seed((a) => setDoc(doc(a, 'chats/alice_bob/messages/m1'),
    { senderId: 'alice', cipher: 'c', reactions: {}, votes: {} }));
  const m = doc(db('bob'), 'chats/alice_bob/messages/m1');
  await assertSucceeds(updateDoc(m, { 'reactions.bob': '❤️' }));
  await assertFails(updateDoc(m, { 'reactions.alice': '❤️' }));
  await assertFails(updateDoc(m, { cipher: 'forged' }));
});

test('a blocked person cannot message you', async () => {
  await seed((a) => setDoc(doc(a, 'chats', 'alice_bob'), chatDoc()));
  await seed((a) => setDoc(doc(a, 'blocks', 'bob_alice'), { blocker: 'bob', blocked: 'alice' }));
  await assertFails(setDoc(doc(db('alice'), 'chats/alice_bob/messages/m1'), message('alice')));
});

test('keys rotate forward only and old epochs are immutable', async () => {
  await seed((a) => setDoc(doc(a, 'chats', 'alice_bob'), chatDoc()));
  const c = doc(db('bob'), 'chats', 'alice_bob');
  await assertFails(updateDoc(c, { 'keys.1': { eve: 'x' } }));
  await assertSucceeds(updateDoc(c, { 'keys.2': { bob: 'x' }, epoch: 2 }));
});

test('nobody can give themselves a verified badge', async () => {
  await assertFails(updateDoc(doc(db('alice'), 'users', 'alice'), { verified: true }));
  await assertSucceeds(updateDoc(doc(db('alice'), 'users', 'alice'), { bio: 'hi' }));
});

test('you cannot take another username or edit another profile', async () => {
  await assertFails(updateDoc(doc(db('eve'), 'users', 'eve'), { username: 'alice' }));
  await assertFails(updateDoc(doc(db('eve'), 'users', 'alice'), { bio: 'pwned' }));
  await assertFails(setDoc(doc(db('eve'), 'usernames', 'alice'), { uid: 'eve' }));
});

test('private data, AI chats and key backups are owner-only', async () => {
  await assertSucceeds(setDoc(doc(db('alice'), 'users/alice/private/keybackup'), { cipher: 'x' }));
  await assertFails(getDoc(doc(db('eve'), 'users/alice/private/keybackup')));
  await assertFails(getDoc(doc(db('eve'), 'users/alice/aiThreads/t1')));
  await assertFails(getDoc(doc(db('eve'), 'users/alice/sessions/s1')));
});

test('followers-only posts need an approved follow', async () => {
  await seed((a) => setDoc(doc(a, 'posts', 'p1'),
    { authorId: 'carol', text: 'secret', visibility: 'followers', likeCount: 0 }));
  await assertFails(getDoc(doc(db('eve'), 'posts', 'p1')));

  const follow = { follower: 'eve', target: 'carol', createdAt: serverTimestamp() };
  await assertFails(setDoc(doc(db('eve'), 'follows', 'eve_carol'), { ...follow, status: 'accepted' }));
  await assertSucceeds(setDoc(doc(db('eve'), 'follows', 'eve_carol'), { ...follow, status: 'pending' }));
  await assertFails(updateDoc(doc(db('eve'), 'follows', 'eve_carol'), { status: 'accepted' }));
  await assertFails(getDoc(doc(db('eve'), 'posts', 'p1')));

  await assertSucceeds(updateDoc(doc(db('carol'), 'follows', 'eve_carol'), { status: 'accepted' }));
  await assertSucceeds(getDoc(doc(db('eve'), 'posts', 'p1')));
});

test('feed and explore queries are allowed, but not reading everything', async () => {
  await seed(async (a) => {
    await setDoc(doc(a, 'posts', 'p1'), { authorId: 'bob', visibility: 'public', createdAt: Timestamp.now() });
    await setDoc(doc(a, 'follows', 'alice_carol'), { follower: 'alice', target: 'carol', status: 'accepted' });
    await setDoc(doc(a, 'posts', 'p2'), { authorId: 'carol', visibility: 'followers', createdAt: Timestamp.now() });
  });
  const posts = collection(db('alice'), 'posts');
  await assertSucceeds(getDocs(query(posts, where('visibility', '==', 'public'),
    orderBy('createdAt', 'desc'), limit(20))));
  await assertSucceeds(getDocs(query(posts, where('authorId', '==', 'carol'),
    where('visibility', 'in', ['public', 'followers']), orderBy('createdAt', 'desc'), limit(20))));
  await assertFails(getDocs(collection(db('eve'), 'posts')));
});

test('a private account cannot publish public posts by mistake', async () => {
  const post = { authorId: 'carol', text: 'x', likeCount: 0, createdAt: serverTimestamp() };
  await assertFails(setDoc(doc(db('carol'), 'posts', 'p1'), { ...post, visibility: 'public' }));
  await assertSucceeds(setDoc(doc(db('carol'), 'posts', 'p2'), { ...post, visibility: 'followers' }));
});

test('like counter moves only with your own like', async () => {
  await seed((a) => setDoc(doc(a, 'posts', 'p1'),
    { authorId: 'bob', text: 't', visibility: 'public', likeCount: 0 }));
  const d = db('alice');
  await assertFails(updateDoc(doc(d, 'posts', 'p1'), { likeCount: 100 }));
  await assertFails(updateDoc(doc(d, 'posts', 'p1'), { likeCount: 1 }));
  await assertFails(setDoc(doc(d, 'posts/p1/likes/alice'), { createdAt: serverTimestamp() }));

  const like = writeBatch(d);
  like.set(doc(d, 'posts/p1/likes/alice'), { createdAt: serverTimestamp() });
  like.update(doc(d, 'posts', 'p1'), { likeCount: 1 });
  await assertSucceeds(like.commit());

  const unlike = writeBatch(d);
  unlike.delete(doc(d, 'posts/p1/likes/alice'));
  unlike.update(doc(d, 'posts', 'p1'), { likeCount: 0 });
  await assertSucceeds(unlike.commit());
});

test('notifications cannot be forged or read by others', async () => {
  const n = { type: 'follow', fromId: 'eve', createdAt: serverTimestamp(), read: false };
  await assertSucceeds(setDoc(doc(db('eve'), 'users/alice/notifications/n1'), n));
  await assertFails(setDoc(doc(db('eve'), 'users/alice/notifications/n2'), { ...n, fromId: 'bob' }));
  await assertFails(setDoc(doc(db('eve'), 'users/alice/notifications/n3'), { ...n, text: 'spam' }));
  await assertFails(getDoc(doc(db('eve'), 'users/alice/notifications/n1')));
});

test('group admin and leave rules', async () => {
  await assertSucceeds(setDoc(doc(db('alice'), 'chats', 'g1'), chatDoc({
    type: 'group', name: 'G', members: ['alice', 'bob', 'eve'], admins: ['alice'],
  })));
  await assertFails(updateDoc(doc(db('bob'), 'chats', 'g1'), { name: 'mine now' }));
  await assertFails(updateDoc(doc(db('bob'), 'chats', 'g1'), { admins: ['alice', 'bob'] }));
  await assertSucceeds(updateDoc(doc(db('bob'), 'chats', 'g1'), { members: ['alice', 'eve'] }));
  await assertFails(getDoc(doc(db('bob'), 'chats', 'g1')));
});

test('only admins change the group photo, and removed people lose access', async () => {
  await seed((a) => setDoc(doc(a, 'chats', 'g1'), chatDoc({
    type: 'group', name: 'G', members: ['alice', 'bob', 'eve'], admins: ['alice'],
  })));
  await seed((a) => setDoc(doc(a, 'chats/g1/messages/m1'), { senderId: 'alice', cipher: 'c' }));
  await assertSucceeds(updateDoc(doc(db('alice'), 'chats', 'g1'), { avatarId: 'photo1' }));
  await assertFails(updateDoc(doc(db('bob'), 'chats', 'g1'), { avatarId: 'photo2' }));

  await assertSucceeds(updateDoc(doc(db('alice'), 'chats', 'g1'),
    { members: ['alice', 'bob'], 'keys.2': { alice: 'x', bob: 'x' }, epoch: 2 }));
  await assertFails(getDoc(doc(db('eve'), 'chats/g1/messages/m1')));
  await assertFails(setDoc(doc(db('eve'), 'chats/g1/messages/m2'), message('eve')));
});

test('spaces: create with first channel, join, announcements', async () => {
  const d = db('alice');
  const b = writeBatch(d);
  b.set(doc(d, 'spaces', 's1'), {
    name: 'S', description: '', ownerId: 'alice', admins: ['alice'], members: ['alice'], isPublic: true,
  });
  b.set(doc(d, 'spaces/s1/channels/news'), { name: 'news', announcement: true });
  await assertSucceeds(b.commit());

  const e = db('bob');
  await assertSucceeds(updateDoc(doc(e, 'spaces', 's1'), { members: ['alice', 'bob'] }));
  await assertFails(setDoc(doc(e, 'spaces/s1/channels/news/messages/m1'),
    { senderId: 'bob', text: 'hi', createdAt: serverTimestamp() }));
  await assertFails(updateDoc(doc(e, 'spaces', 's1'), { name: 'taken' }));
});

test('media: size capped, cannot be listed', async () => {
  const blob = (n) => ({ ownerId: 'alice', data: Bytes.fromUint8Array(new Uint8Array(n)), contentType: 'image/jpeg' });
  await assertSucceeds(setDoc(doc(db('alice'), 'media', 'm1'), blob(1000)));
  await assertFails(setDoc(doc(db('alice'), 'media', 'm2'), blob(950000)));
  await assertFails(getDocs(collection(db('eve'), 'media')));
  await assertFails(deleteDoc(doc(db('eve'), 'media', 'm1')));
});

test('KX users, whose ids contain _, can follow, block and chat', async () => {
  const kx = 'kx_ngf9L0uroS8I4Gu';
  await seed((a) => setDoc(doc(a, 'users', kx), {
    displayName: 'Meena', username: 'meena', bio: '', isPrivate: false, publicKey: 'k',
  }));
  const chatId = `bob_${kx}`;
  for (const id of [kx, 'bob']) {
    await assertSucceeds(getDoc(doc(db(id), 'chats', chatId)));
    await assertSucceeds(getDoc(doc(db(id), 'follows', `${kx}_bob`)));
  }
  await assertFails(getDoc(doc(db('eve'), 'chats', chatId)));
  await assertFails(getDoc(doc(db('eve'), 'follows', `${kx}_bob`)));

  await assertSucceeds(setDoc(doc(db(kx), 'chats', chatId),
    chatDoc({ members: ['bob', kx], ownerId: kx, lastAt: serverTimestamp() })));
  await assertSucceeds(setDoc(doc(db(kx), 'chats', chatId, 'messages', 'm1'), message(kx)));
  await assertSucceeds(setDoc(doc(db(kx), 'follows', `${kx}_bob`),
    { follower: kx, target: 'bob', status: 'accepted', createdAt: serverTimestamp() }));

  await assertSucceeds(getDoc(doc(db(kx), 'blocks', `${kx}_bob`)));
  await assertSucceeds(setDoc(doc(db(kx), 'blocks', `${kx}_bob`),
    { blocker: kx, blocked: 'bob', createdAt: serverTimestamp() }));
  await assertFails(getDoc(doc(db('bob'), 'blocks', `${kx}_bob`)));
});

test('the app cannot read or change which KX ID belongs to whom', async () => {
  await seed((a) => setDoc(doc(a, 'kxLinks', 'sub1'), { uid: 'alice' }));
  await assertFails(getDoc(doc(db('alice'), 'kxLinks', 'sub1')));
  await assertFails(setDoc(doc(db('eve'), 'kxLinks', 'sub1'), { uid: 'eve' }));
});
