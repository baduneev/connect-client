# Client stages

Current status: approved local UI preview and portable engine foundation.
Backend auth APIs exist in the separate server repository; mobile integration
and physical-device acceptance remain pending. Splitting repositories authorizes
no new feature or security stage.

The preview includes welcome/profile setup, sample calls/contacts, search and
filters, favorites, local contact management, iPhone-style tabs/keypad, call-state
scenarios, bundled Inter fonts and settings/help/privacy pages. All data is
in-memory and no real signup, calling, audio or permissions are implemented.

Next client auth integration must use the [pinned API](../../contracts/README.md)
and preserve the server's permanent CIDN, username rules, one active session,
seven-day expiry and code-only recovery semantics. Review secure storage,
HTTPS/development trust, cancellation, revocation and lifecycle behavior before
implementation. Server credentials never belong in the app.

Later stages cover signaling/call state, native audio/Opus, reviewed media packet
and identity protocols, encrypted transport, STUN/TURN, quality/reconnection,
Android incoming-call lifecycle and device/performance hardening. Reviews precede
implementation of each dependent security/media stage. No production deployment
or Play release is authorized by the repository split.

The original server approval/stage history is retained in
[connect-server/docs](https://github.com/bibekjoshi01/connect-server/tree/main/docs).
