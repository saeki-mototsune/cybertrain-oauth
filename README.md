# cybertrain-oauth

Sign-in with X, Facebook, LINE and other OAuth 2.0 providers for
[CyberTrain](https://github.com/saeki-mototsune/CyberTrain) applications. It is
a spin package: an application that depends on it has `cybertrain generate
oauth`, which writes the sign-in into the application.

```sh
cybertrain spin add cybertrain-authentication --git https://github.com/saeki-mototsune/cybertrain-authentication --ref v0.1.0
cybertrain generate authentication
cybertrain spin add cybertrain-oauth --git https://github.com/saeki-mototsune/cybertrain-oauth --ref v0.1.0
cybertrain generate oauth x facebook line
cybertrain spin lock
cybertrain db migrate
```

The application needs the sign-in with an email address and a password first:
`cybertrain generate authentication`, of the package
[cybertrain-authentication](https://github.com/saeki-mototsune/cybertrain-authentication).
An application that has it already needs only the second package. (CyberTrain
0.6.1 and older hold that generator themselves.) The command is the one `gem
install cybertrain` installs, in a release that runs the generators of an
application's packages (`cybertrain generate --help` then lists `oauth`).

This package holds the generator and its templates, and none of it is compiled
into the application. What is compiled is the flow, in
[spinel-oauth](https://github.com/saeki-mototsune/spinel-oauth), and the
providers the application uses:

| Provider | Package | Email address |
| --- | --- | --- |
| X | [spinel-oauth-x](https://github.com/saeki-mototsune/spinel-oauth-x) | verified, when the account has one |
| Facebook | [spinel-oauth-facebook](https://github.com/saeki-mototsune/spinel-oauth-facebook) | not known to be verified |
| LINE | [spinel-oauth-line](https://github.com/saeki-mototsune/spinel-oauth-line) | not known to be verified |

## Using it

Give each provider its client id and secret, and register the callback
URL in the provider's settings:

| Provider | Variables | Callback URL |
| --- | --- | --- |
| X | `X_CLIENT_ID`, `X_CLIENT_SECRET` | `https://app.example.com/auth/x/callback` |
| Facebook | `FACEBOOK_CLIENT_ID` (the App ID), `FACEBOOK_CLIENT_SECRET` (the App Secret) | `.../auth/facebook/callback` |
| LINE | `LINE_CLIENT_ID` (the Channel ID), `LINE_CLIENT_SECRET` (the Channel secret) | `.../auth/line/callback` |

A provider without both values has no button. Outside development, set the
application's `<APP>_BASE_URL` too: the callback URL starts with it.

What a sign-in does:

| The provider's account | |
| --- | --- |
| is linked to a user | signs that user in |
| is not linked, and a signed-in user started | is linked to that user |
| is not linked, with a verified address | makes a user and signs them in |
| is not linked, with no address or one that is not verified | asks for an address and mails a code to it, then as above |
| is not linked, and a user has the address | links nothing: that user signs in as before and links it on `/connections` |
| is not linked, in an `--invite-only` application | is refused |

An address never links an account by itself. Otherwise whoever registers your
address at a provider would sign in as you.

A user made this way has no password. They set one with the password reset's
mail; until then they cannot unlink an account, change their address or delete
themselves, which all ask for the password.

The generator writes ordinary controllers, views, a model, a migration,
dictionaries (English and Japanese) and tests, and they are the application's
to change. Names, pictures and access tokens are not saved;
`OauthController#callback` is where an application that wants them finds them.
To add a provider later, run the generator again with its name: the files it
wrote before stay as they are.

An application with a Content Security Policy that sets `form-action` has to
list the providers' hosts there: the button is a form whose answer redirects.

## Another provider

A provider is a spin package `spinel-oauth-NAME` that defines
`SpinelOauth::<Name>Provider` ([how to write one](https://github.com/saeki-mototsune/spinel-oauth#writing-a-provider)), whose
`provider_name` is `NAME`:

```sh
cybertrain generate oauth NAME --package https://github.com/me/spinel-oauth-NAME@v1.0.0
```

## Development

```sh
spin test                                    # what the generator writes
script/application-test sign-up --compiled   # a new application with the sign-in, and its tests
```

Both use a checkout of CyberTrain in `../CyberTrain`, or in `CYBERTRAIN_ROOT`,
and one of cybertrain-authentication in `../cybertrain-authentication`, or in
`CYBERTRAIN_AUTHENTICATION_ROOT`.
`spin test` runs `script/generator-test`, which needs only Ruby: the generator
is not compiled.
`script/application-test` also takes `confirmable` and `invite-only`, and uses
the checkouts of spinel-oauth and the providers beside this one
(`OAUTH_RELEASED=1`: the releases instead).

## License

MIT, see [LICENSE](LICENSE).
