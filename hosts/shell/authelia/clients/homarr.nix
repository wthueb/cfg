{ baseUrl, ... }:
{
  client_id = "homarr";
  public = false;
  authorization_policy = "one_factor";
  redirect_uris = [ "${baseUrl}/api/auth/callback/oidc" ];
  scopes = [
    "openid"
    "email"
    "profile"
    "groups"
  ];
  pre_configured_consent_duration = "1 month";
  userinfo_signed_response_alg = "none";
  consent_mode = "implicit";
}
