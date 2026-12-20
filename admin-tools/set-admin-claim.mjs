import { applicationDefault, initializeApp } from 'firebase-admin/app';
import { getAuth } from 'firebase-admin/auth';

const uid = process.argv[2];
if (!uid) {
  console.error('Usage: npm run set-admin -- FIREBASE_AUTH_UID');
  process.exit(1);
}

initializeApp({
  credential: applicationDefault(),
  projectId: 'koulfdar-ac4e5',
});

const auth = getAuth();
const user = await auth.getUser(uid);
await auth.setCustomUserClaims(uid, {
  ...(user.customClaims ?? {}),
  admin: true,
});
console.log(`Administrator access granted to ${user.email ?? user.uid}.`);
console.log('Ask this user to sign out and sign in again to refresh their ID token.');
