{ domain, ... }:
{
  client_id = "homeassistant";
  public = false;
  authorization_policy = "one_factor";
  pre_configured_consent_duration = "10 years";
  require_pkce = true;
  pkce_challenge_method = "S256";
  redirect_uris = [ "https://home.${domain}/auth/oidc/callback" ];
  token_endpoint_auth_method = "client_secret_post";
}
