---
name: add-auth-provider
description: Add an OAuth/OIDC login provider to the BaaS auth service (e.g. Microsoft, Discord, LinkedIn, a generic OIDC issuer) - configuration fields, PKCE authorize/callback, profile mapping into auth.users and identities, account linking rules, and tests.
---

# Add an auth provider

1. **Config:** client id, secret (encrypted), scopes, the extra settings (tenant for
   Microsoft); a studio form with a test button.
2. **Flow:**
   - `/authorize?provider=x` → build the provider URL with `state`, PKCE `code_challenge`,
     `nonce` (OIDC);
   - `/callback` → verify the `state` → exchange the code → verify the ID token (issuer,
     audience, nonce, signature via JWKS) or fetch the user info.
3. **Mapping:** the provider user id → `auth.identities (provider, provider_id, user_id,
   identity_data)`; the email (only trust **verified** emails for linking); name, avatar into
   `raw_user_meta_data`.
4. **Linking:** an existing user with the same verified email → link (setting: automatic or
   ask); otherwise create.
5. **Tests:** a mocked provider (OIDC test server); an unverified email doesn't link; a
   `state` mismatch rejected; the PKCE verifier required.
