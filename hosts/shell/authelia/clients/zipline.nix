{ self, ... }:
let
  settings = self.nixosConfigurations.zipline.config.services.zipline.settings;
in
{
  client_id = settings.OAUTH_OIDC_CLIENT_ID;
  client_name = "Zipline";
  public = false;
  authorization_policy = "one_factor";
  redirect_uris = [ settings.OAUTH_OIDC_REDIRECT_URI ];
  scopes = [
    "openid"
    "email"
    "profile"
    "offline_access"
  ];
  response_types = [ "code" ];
  grant_types = [
    "authorization_code"
    "refresh_token"
  ];
  require_pkce = true;
  pkce_challenge_method = "S256";
  token_endpoint_auth_method = "client_secret_post";
}
