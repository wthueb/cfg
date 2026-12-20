{ domain, ... }:
{
  client_id = "synology-dsm";
  public = false;
  authorization_policy = "one_factor";
  redirect_uris = [ "https://jdr.${domain}" ];
  scopes = [
    "openid"
    "profile"
    "groups"
    "email"
  ];
  pre_configured_consent_duration = "10 years";
  response_types = [ "code" ];
  grant_types = [ "authorization_code" ];
  access_token_signed_response_alg = "none";
  userinfo_signed_response_alg = "none";
  token_endpoint_auth_method = "client_secret_post";
}
