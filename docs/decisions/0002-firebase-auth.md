# 2. Use Firebase Auth for logins

**Decision:** Users log in with Firebase Auth. The API checks the Firebase
token with JWT Bearer (as taught) instead of issuing its own tokens.
**Options weighed:** our own JWT login (class approach) vs Firebase Auth.
**Why:** no password storage or reset emails to build and secure myself;
Firebase is already used for push and App Distribution; free tier.
**Cost:** one package not taught (firebase_auth); API tests need a fake
login handler; the app depends on Firebase being reachable to sign in.