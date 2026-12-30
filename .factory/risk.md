# Change risk

How risky a change to `bmorri13/alex_printer_build_counter` is, and so how much of a person's attention it gets. Written for dependency updates first. A triage agent reads this file; the owner owns it.

One page that counts the days, with no data and no login. A merge to `main` builds and publishes the image `bmo75/alex-printer-build-counter:latest`, and deploys nothing by itself: the chart in bmorri13/homelab (`infrastructure_tooling/alexprinter`) pins the image by digest. Renovate opens a pull request there for each new image, and homelab's own rules let the agent merge it, check that the site answers, and go back if it does not. So what is merged here reaches the site without another review. The agent merges what a low rule marks `merge`, once every check in its own code passes. A person merges everything else.

## Tiers

| Risk | What it looks like here | Agent does | Person does |
|---|---|---|---|
| Low | Patches and minors of npm packages, most of them build tools that never reach the visitor, and Node.js updates within its major version. The `Checks` workflow builds the image on the pull request, starts it and opens the site in a browser. | Checks the change against the release notes and this file, merges it, checks that the image was published, and opens a revert if that failed | Nothing, unless the agent finds a reason to ask. Merges the revert if there is one |
| Medium | Minors of what draws the page (Next.js, React, Tailwind), and a refresh of the whole lock file. The checks can pass and the page still look different. | Reads the release notes, checks this repository's settings against the new version, and comments what to watch | Reviews, merges, then looks at the site |
| High | Any major, and anything that changes a workflow: the publishing workflow holds the Docker Hub token. | Writes up what breaks and the steps to roll it out by hand. Never recommends merging unread | Reviews, merges and does the rollout |

## Rules

A change gets the highest tier of every rule that matches it. A change no rule matches is **medium**. The agent may raise a tier when it finds a reason to, never lower one. `Path` is a glob over the files the change touches, `Package` a glob over the package name, `Update` is `*` or a list of `digest`, `patch`, `minor`, `major`, `lock`. `Agent` is `comment`, `merge` or `rollback`: `merge` lets the agent merge what a low rule matches, `rollback` lets it merge the revert as well when the update then fails its checks.

| Tier | Path | Package | Update | Why | Agent | Only while | After merge |
|---|---|---|---|---|---|---|---|
| high | `.github/workflows/**` | `*` | * | The publishing workflow holds the Docker Hub token, and nothing runs a changed one before the merge. | comment | | |
| high | `package.json, package-lock.json, Dockerfile` | `*` | major | A major can need changes to the code or the configuration. | comment | | |
| medium | `package.json, package-lock.json` | `next, react, react-dom, tailwindcss` | minor | These draw the page. The checks show that it opens, counts and loads its pictures, not that it looks the same. | comment | | |
| medium | `package-lock.json` | `*` | lock | A refresh moves many packages without naming them. | comment | | |
| low | `package.json, package-lock.json` | `*` | patch, minor | The `Checks` workflow lints, builds the image, starts it as locked down as the cluster does, and opens the site in a browser: the counter runs, and every script, photo and animation frame loads. The rollout has its own check and rollback in homelab. | merge | | `Build and Push Docker Image` / `build` |
| low | `Dockerfile` | `*` | digest, patch, minor | The same Node.js major: a long-term support line, which takes no breaking changes. The `Checks` workflow builds the image and opens the site from it. The rollout has its own check and rollback in homelab. | merge | | `Build and Push Docker Image` / `build` |

## Checks

What can show that an update to each component is safe: what runs before the merge, what to look at after it to say the component came back, and how to back out. A gap is the reason a component cannot yet earn a lower tier.

| Component | Before merge | After merge | Back out | Gaps |
|---|---|---|---|---|
| `.` | Workflow: Checks | The `Build and Push Docker Image` workflow passes on the merge commit<br>Renovate then proposes the new digest in the homelab chart `infrastructure_tooling/alexprinter`, where the rollout is checked<br>Answers: `alexprinter.bmosan.com` | Revert the merge: the workflow publishes an image with the previous versions | nothing compares how the page looks |
| `.github/workflows` | None | The `Build and Push Docker Image` workflow passes on the merge commit | Revert the merge | the push to Docker Hub does not run on a pull request |
