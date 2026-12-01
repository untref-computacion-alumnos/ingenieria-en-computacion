# US-16 — Sign in with Google

- **Epic:** Accounts
- **Size:** M
- **Depends on:** US-08, US-15
- **Status:** In review

## Story

As a **student**, I want **to sign in with my Google account**, so that **I do not need another password**.

## Rules and notes

- Devise + OmniAuth (`omniauth-google-oauth2`), provider named `google`; callback `/users/auth/google/callback`.
- The button appears on the login and sign-up pages only when `GOOGLE_CLIENT_ID` and `GOOGLE_CLIENT_SECRET` are set.
- A new Google account must accept the terms before the user is created (same rule as US-15); it gets the student role.
- An existing password account with the same email is linked to the Google identity and its password is replaced.
- A Google email that is not verified, or already linked to another Google account, is rejected.
- Password reset is available only where mail can be sent (`PASSWORD_RESET_ENABLED`).
- The privacy notice says what is received from Google (email and identifier only).

## Out of scope

- Restricting login to the institutional domain, faculty login, unlinking Google.

## Acceptance criteria

Target file: `features/accounts/google_sign_in.feature`

```gherkin
@accounts @US-16
Feature: Google sign in
  Scenario: A new student creates an account with Google
  Scenario: The terms are required to create an account with Google
  Scenario: A student with a password signs in with Google
  Scenario: An unconfirmed Google email is rejected
  Scenario: A visitor cancels at Google
```

The full scenarios live in the `.feature` file.

## Technical notes

- `User.from_google`, `PendingGoogleSignup` (session), `Users::OmniauthCallbacksController`,
  `Users::GoogleRegistrationsController`; `users.google_uid`.
- Feature flags are plain config: `config.x.google_sign_in`, `config.x.password_reset`.

## Definition of Done

See [definition-of-done.md](../../process/definition-of-done.md).
