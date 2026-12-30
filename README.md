# Alex printer build tracker site using cf tunnels

Link: [Cloudflare Tunnels Example](https://tech.aufomm.com/how-to-use-cloudflare-tunnel-to-expose-multiple-local-services/)

## How a change reaches the site

1. A pull request runs the `Checks` workflow: it builds the image, starts it and opens the site in a browser.
2. A merge to `main` publishes `bmo75/alex-printer-build-counter:latest`.
3. Renovate opens a pull request in [bmorri13/homelab](https://github.com/bmorri13/homelab) with the new digest. Merging that one deploys it.

Dependency updates follow the rules in [.factory/risk.md](.factory/risk.md).
