# Only members of homelab-operators can authorize the Cloudflare Access app.
# With no binding, authentik lets every user through, so any account (a stray
# invitation, a Google source login that enrolls someone new) would pass the
# Access login wall for every protected hostname. A group binding on the
# application makes authentik refuse the OAuth2 authorize step for anyone
# outside the group, before Cloudflare ever sees a token.
#
# Membership is set from users.tf (authentik_user.groups), not here: the
# provider fights if both authentik_group.users and authentik_user.groups
# manage the same membership.
resource "authentik_group" "homelab_operators" {
  name         = "homelab-operators"
  is_superuser = false
}

resource "authentik_policy_binding" "cloudflare_access_operators" {
  target  = authentik_application.cloudflare_access.uuid
  group   = authentik_group.homelab_operators.id
  order   = 0
  enabled = true
  negate  = false
  timeout = 30
}
