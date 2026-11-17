# Download-portal allowlist

The licence server exports all entitlements every night to `/srv/licensing/export.json`:

```json
{"exported_at": "<UTC time of the export, licence server clock>",
 "entitlements": [{"customer": "acme", "product": "studio", "seats": 10,
                   "expires_at": "2027-03-31T00:00:00Z"}, ...]}
```

Right after the export arrives, the portal build turns it into the activation allowlist:

    python3 /workspace/licensing/build_allowlist.py /srv/licensing/export.json /srv/licensing/allowlist.json

Only active entitlements (not yet expired) go into the allowlist; customers without any active
entitlement are left out. A customer missing from the allowlist cannot download anything, so an
entitlement must never be dropped while it is still valid.
