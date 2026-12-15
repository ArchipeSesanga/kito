// A real pickup code for tests, and the public key that checks it.

// Made by the API's own PickupCodeSigner, with a key that was thrown away.
// Valid on 14 Dec 2026 from 13:00 to 16:00 UTC.
const testToken =
    'eyJhbGciOiJFUzI1NiIsInR5cCI6IkpXVCJ9.'
    'eyJpc3MiOiJraXRvIiwiZXhwIjoxNzk3MjY0MDAwLCJpYXQiOjE3OTcyMjgwMDAsIm5iZiI6MTc5NzI1MzIwMCwianRpIjoiMTExMTExMTEtMTExMS00MTExLTgxMTEtMTExMTExMTExMTExIiwiY2hpbGQiOiIyMjIyMjIyMi0yMjIyLTQyMjItODIyMi0yMjIyMjIyMjIyMjIiLCJjZW50cmUiOiIzMzMzMzMzMy0zMzMzLTQzMzMtODMzMy0zMzMzMzMzMzMzMzMiLCJjb2xsZWN0b3IiOiJUZXN0IENvbGxlY3RvciJ9.'
    'Y3vhQAY4q-yIZnhjtjeuXzoY34nVky4IveisMBLJKVGiZ35v6SVpdht1c05VcyqedkMgwC29u5dVe9dXIhmmYA';
const testPublicKey = '''
-----BEGIN PUBLIC KEY-----
MFkwEwYHKoZIzj0CAQYIKoZIzj0DAQcDQgAEipNt3dTIWwSc5LnnsRwFpNjf2Z8f
LL7AY77E0cWj4W/3kWXL9UIDMezyXRcJF04Dnf96aJzWvyMUOI0UJacA6Q==
-----END PUBLIC KEY-----
''';

const testCodeId = '11111111-1111-4111-8111-111111111111';
const testChildId = '22222222-2222-4222-8222-222222222222';
const testCentreId = '33333333-3333-4333-8333-333333333333';
