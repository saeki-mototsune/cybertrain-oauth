# Changelog

## 0.1.1

- The redirect to the provider's page has `allow_other_host: true`. Without it
  every sign-in raises in CyberTrain 0.7.0 (main from ae229ae), whose
  `redirect_to` refuses another host, as Rails' does; before that commit
  `redirect_to` does not take the option. In an application generated before,
  add it by hand to the `redirect_to client.authorize_url_for(...)` of
  `app/controllers/oauth_controller.rb`.
- The README installs cybertrain-authentication v0.1.2: CyberTrain's `gen`
  refuses what v0.1.0 generates.

## 0.1.0

- `cybertrain generate oauth x facebook line`, for applications with
  `cybertrain generate authentication`, of the package
  cybertrain-authentication.
