{ baseUrl, ... }:
{
  client_id = "autobrr";
  public = false;
  authorization_policy = "one_factor";
  redirect_uris = [ "${baseUrl}/autobrr/api/auth/oidc/callback" ];
  scopes = [
    "openid"
    "email"
    "profile"
  ];
  pre_configured_consent_duration = "10 years";
}
