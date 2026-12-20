{ tailnet, ... }:
{
  client_id = "pbs";
  public = false;
  authorization_policy = "one_factor";
  redirect_uris = [
    "https://pbs.${tailnet}:8007"
    "https://pbs:8007"
  ];
  scopes = [
    "openid"
    "profile"
    "email"
    "groups"
  ];
  pre_configured_consent_duration = "10 years";
  response_types = [ "code" ];
  grant_types = [ "authorization_code" ];
  require_pkce = true;
  pkce_challenge_method = "S256";
  access_token_signed_response_alg = "none";
  userinfo_signed_response_alg = "none";
  token_endpoint_auth_method = "client_secret_basic";
}
