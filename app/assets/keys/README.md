Put `pickup_public.pem` here: the PUBLIC half of the key the API signs pickup
codes with. Without it the app refuses every code.

From the repository root, for your local development key:

```bash
dotnet user-secrets list --project api/Kito.Api \
  | sed -n '/PickupCodes:PrivateKeyPem/,/END EC PRIVATE KEY/p' | sed 's/.*= //' \
  | openssl ec -pubout -out app/assets/keys/pickup_public.pem
```

Never put the private key in this folder. Production uses its own key pair.
