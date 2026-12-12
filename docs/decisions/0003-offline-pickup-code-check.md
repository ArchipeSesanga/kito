# 3. How the phone checks a pickup code with no signal

**Decision:** The server signs each pickup code with a private key.
The QR code holds: code id, child id, centre id, collector name,
valid from, valid until, and the signature. The practitioner's app has
the matching public key built in, so it can check the signature with
no network. A fake or edited QR fails the check.

The phone also checks, offline:
- the code is for today and not expired
- the code is for this centre
- the code id is not already in this phone's "used codes" table
- the phone synced within the last 2 hours (see decision 4)

**Options weighed:**
- Signed QR (chosen): works for codes made after the last sync.
- Download today's valid codes every morning: simpler, but a code
  made after the morning sync would not be recognised.

**Cost:** if the private key leaks, anyone can make valid codes. The key
lives only in the server's settings, never in the repo. The public key
in the app is safe to share.
