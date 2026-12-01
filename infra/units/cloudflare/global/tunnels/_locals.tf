# Every hostname the tunnel routes, and whether Access sits in front of it.
#
# Locals rather than variables on purpose: which hostnames are public is a
# property of this cluster, not an input. As variables a stack could override
# them, and "what's exposed" would no longer be answerable by reading this file.
#
# A hostname in neither list gets the catch-all 404 from the tunnel and never
# reaches Traefik. scripts/check-ingress-exposure.py fails CI if an IngressRoute
# declares a hostname that isn't in one of these.
locals {
  # Behind the Cloudflare Access login wall. Adding a hostname here is the
  # whole change — the Access apps and the tunnel ingress both build off it.
  #
  # Append, don't insert. Chunking into Access apps is positional, so inserting
  # in the middle reshuffles every app after it.
  protected_hostnames = [
    "home.fomiller.com",
    "argocd.fomiller.com",
    "grafana.fomiller.com",
    "longhorn.fomiller.com",
    "redpanda.fomiller.com",
    "temporal.fomiller.com",
    "netbox.fomiller.com",
    "romm.fomiller.com",
    "supabase.fomiller.com",
    "wiki.fomiller.com",
    "kargo.fomiller.com",
    "cms.fomiller.com",
    "redpanda-frpg-dev.fomiller.com",
  ]

  # Reachable without an Access session. Both are deliberate and neither can
  # move behind Access:
  #
  # - authentik is the IdP the Access redirect points at, so gating it on
  #   Access is a loop.
  # - attic is a Nix substituter. Nix can't follow an SSO redirect and can't
  #   set the CF-Access-Client-* headers a service token needs. Its own JWT
  #   auth is the control — an unauthenticated request gets a 401 from Attic.
  #
  # Adding to this list puts something on the public internet.
  #
  # - blog is the first entry that is public because being public is the
  #   point, rather than because Access cannot sit in front of it. It serves
  #   published content only, holds no session, and has no admin surface — the
  #   CMS stays at cms.fomiller.com behind Access, and the blog reads it over
  #   the in-cluster Service.
  # - trek is for people outside the household, who have no Access identity to
  #   log in with. Behind Access an invite link would 403 before TREK ever saw
  #   it. Unlike the blog this one holds sessions and has an admin surface, so
  #   the controls are TREK's own: Google OIDC for login, self-registration
  #   off, accounts only via admin-issued invite.
  # - fantasy-rpg is a game server the Godot client connects to over a
  #   WebSocket. The client cannot do an Access login. The server has no
  #   accounts yet, so anyone can join a cave. It holds nothing between runs,
  #   and it only accepts game messages, so the worst case is a stranger
  #   playing. Put it behind real auth once the game has accounts.
  # - knowwhentoholdem is a public poker trainer. It has no admin surface and
  #   does its own Google login, never Authentik.
  public_hostnames = [
    "authentik.fomiller.com",
    "attic.fomiller.com",
    "blog.fomiller.com",
    "fantasy-rpg.fomiller.com",
    "knowwhentoholdem.fomiller.com",
    "trek.fomiller.com",
  ]

  tunnel_hostnames = concat(local.protected_hostnames, local.public_hostnames)
}
