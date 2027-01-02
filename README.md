<div align="center">

# NoCastAm

### Ask the question. Program the escape.

NoCastAm is a comedy web application for asking people for things they would normally refuse. The creator writes the request, designs the screen, and scripts exactly how the rejection button dodges, escapes, and talks back. Publishing produces a single shareable link. The recipient opens it and goes straight into the trap.

[![Live Demo](https://img.shields.io/badge/Live%20Demo-no--cast--am.pages.dev-7C3AED?style=for-the-badge)](https://no-cast-am.pages.dev)
[![Flutter Web](https://img.shields.io/badge/Flutter-Web-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
[![Cloudflare Pages](https://img.shields.io/badge/Cloudflare-Pages-F38020?style=for-the-badge&logo=cloudflare&logoColor=white)](https://pages.cloudflare.com)
[![【entity-GitHub¦canonical_name=GitHub】 Actions](https://img.shields.io/badge/CI%2FCD-GitHub%20Actions-2088FF?style=for-the-badge&logo=githubactions&logoColor=white)](https://github.com/BrightFK/no-cast-am/actions)

**No account. No sign up. One link, straight into the trap.**

</div>

---

## Screenshots

![NoCastAm landing page](docs/screenshots/landing.png)

| Studio | The trap |
| :---: | :---: |
| ![NoCastAm studio with live preview](docs/screenshots/studio.png) | ![Recipient ask screen with dodging button](docs/screenshots/player.png) |

| Yes ending | No ending |
| :---: | :---: |
| ![Yes locked in finishing screen](docs/screenshots/player_yes.png) | ![No finally caught finishing screen](docs/screenshots/player_no.png) |

## Overview

Most "will you..." link generators give the recipient two buttons and make one of them run away. NoCastAm goes further: the escape is **programmed by the creator**. You decide how many times the rejection button dodges, where it runs, and the exact line it shows after every failed tap. The result feels personal, because every word of the chase was written for one specific person.

## How it works

1. **Write the ask.** Type the request, add a supporting line, and set both button labels.
2. **Program the dodge.** Choose 1 to 8 escapes and script the text for every step. The button follows a pre-planned route, never lands close to its previous position, and moves farther as attempts increase.
3. **Style the look.** Set colors for both buttons and the text, choose a solid or gradient background, and watch the live phone preview update in real time.
4. **Publish.** One tap produces a short link such as `no-cast-am.pages.dev/r/x7k9p2`, ready for WhatsApp or anywhere else.
5. **Watch them chase it.** Each tap on the rejection button triggers the next scripted dodge. The final tap reveals the rejection ending. The other button reveals the acceptance ending, complete with a count of how many times the button dodged.

## Features

- **Scripted dodge engine** with pre-planned routes, minimum-distance rules, and escalating escape distance
- **Per-step dialogue** so the button argues back in the creator's own words
- **20 ready-made templates** covering asking someone out, impossible requests, parents, elder siblings, family, campus life, and friends
- **Random template picker** for creators who need inspiration
- **Live preview** powered by the real recipient player, so what you design is exactly what they experience
- **Designed finishing screens** for both endings, with automatic text contrast for every color theme
- **Short publish links** backed by Cloudflare KV, with an automatic encoded-link fallback so publishing never fails
- **Zero accounts** for creators and recipients alike
- **Phone-first responsive layout** built for how links are actually shared

## Architecture

The entire request (copy, colors, dodge script, endings) is encoded into the link itself. There is no user database, no session, and nothing personal to leak.

```text
Publish   POST /api/create     Stores the encoded request in Workers KV
                               under a 6-character code
Share     /r/x7k9p2            Short link sent to the recipient
Open      GET /r/x7k9p2        Redirects to the encoded request,
                               rendered by the Flutter web player
Fallback  /#/r?d=<encoded>     Full encoded link, works with no server
```

If the short-link service is unreachable, the client silently falls back to the full encoded link. Publishing therefore has no single point of failure.

## Tech stack

| Layer | Technology |
| --- | --- |
| Client | Flutter Web (Dart) |
| Hosting | Cloudflare Pages |
| Edge functions | Cloudflare Pages Functions |
| Short-link storage | Cloudflare Workers KV |
| CI/CD | GitHub Actions, deploy on push to `main` |
| Authentication | None, by design |
| Database | None, by design |

## Getting started

```bash
git clone https://github.com/BrightFK/no-cast-am.git
cd no-cast-am
flutter pub get
flutter run -d chrome
```

> Short links depend on the Cloudflare Functions in `functions/`, so they are available on the deployed site. Locally, publishing uses the encoded-link fallback.

## Deployment

The repository deploys itself. Every push to `main` triggers `.github/workflows/deploy.yml`, which builds the Flutter web app, creates the Cloudflare Pages project if it does not exist, and deploys it.

To deploy your own instance:

1. Fork this repository.
2. Create a Cloudflare KV namespace and bind it to your Pages project as `LINKS`.
3. Add `CLOUDFLARE_API_TOKEN` and `CLOUDFLARE_ACCOUNT_ID` as GitHub Actions secrets.
4. Push to `main`.

## Project structure

```text
lib/
  app/            Application shell, routing, theme
  core/           Shared constants
  features/
    home/         Landing page and template gallery
    studio/       Ask builder, models, live recipient player
    publish/      Link encoding and recipient page
  services/       Shared services
functions/
  api/create.js   Creates a short link in KV
  r/[code].js     Resolves a short link to its request
docs/
  screenshots/    README screenshots
```

## Roadmap

- [ ] Private results page per link: outcome, time, and dodge count
- [ ] Additional template packs
- [ ] Social share card for link previews
- [ ] Sound effects for dodges and endings

## Author

Built by [BrightFK](https://github.com/BrightFK).

<div align="center">

**Cast am. No cast am. Either way, somebody is laughing.**

</div>
