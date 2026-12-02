# Server-owned API contract

The canonical schemas live in [connect-server/contracts](https://github.com/bibekjoshi01/connect-server/tree/main/contracts).
This repository references them rather than maintaining another authoritative copy.

Current API: **v2**, OpenAPI document version **2.0.0**.
Pinned server revision: `25bb8d059ac2393f2b9af9d301c4cc5493f3ea1f`.

- [Accounts API at the pinned revision](https://github.com/bibekjoshi01/connect-server/blob/25bb8d059ac2393f2b9af9d301c4cc5493f3ea1f/contracts/rest/accounts-v2.openapi.yaml)
- [Operational API at the pinned revision](https://github.com/bibekjoshi01/connect-server/blob/25bb8d059ac2393f2b9af9d301c4cc5493f3ea1f/contracts/rest/health-v1.openapi.yaml)
- [Server authentication design](https://github.com/bibekjoshi01/connect-server/blob/25bb8d059ac2393f2b9af9d301c4cc5493f3ea1f/docs/development/password-auth.md)

Backend changes must be reviewed with the client team. Update this pin deliberately
when adopting a compatible contract, and version breaking interfaces explicitly.
No generated API client or backend integration is implemented in the UI preview.
