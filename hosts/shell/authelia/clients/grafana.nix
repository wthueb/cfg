{ self, ... }:
let
  rootUrl = self.nixosConfigurations.ida.config.services.grafana.settings.server.root_url;
in
{
  client_id = "grafana";
  public = false;
  authorization_policy = "one_factor";
  redirect_uris = [ "${rootUrl}/login/generic_oauth" ];
  scopes = [
    "openid"
    "email"
    "profile"
    "groups"
  ];
  pre_configured_consent_duration = "10 years";
  response_types = [ "code" ];
  grant_types = [ "authorization_code" ];
  require_pkce = true;
  pkce_challenge_method = "S256";
  access_token_signed_response_alg = "RS256";
  userinfo_signed_response_alg = "none";
  token_endpoint_auth_method = "client_secret_basic";
  claims_policy = "grafana";
}
