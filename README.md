<div align="center">

# 🎭 NoCastAm

### Ask the question. Program the escape.

A comedy web app where the rejection button dodges, runs, and talks back, exactly how you scripted it.

[![Live Demo](https://img.shields.io/badge/Live%20Demo-no--cast--am.pages.dev-7C3AED?style=for-the-badge)](https://no-cast-am.pages.dev)
[![Flutter Web](https://img.shields.io/badge/Flutter-Web-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
[![Cloudflare Pages](https://img.shields.io/badge/Cloudflare-Pages-F38020?style=for-the-badge&logo=cloudflare&logoColor=white)](https://pages.cloudflare.com)

**No account. No sign up. One link, straight into the trap.**

</div>

---

## 🎯 How it works

1. **Write the ask** - Type your request, add a small supporting line, and set the two button labels.
2. **Program the dodge** - Choose how many times the rejection button escapes (1 to 8) and write the exact text it shows after every failed tap. It follows a pre-planned route, never lands close to its last position, and moves farther as the tries increase.
3. **Style the look** - Pick colors for both buttons and the text, with a solid or gradient background. The live phone preview shows exactly what they will see.
4. **Cast am** - Publish and get a short link like `no-cast-am.pages.dev/r/x7k9p2`. Send it on WhatsApp or anywhere else.
5. **Watch them chase it** - Every tap makes the button jump away with your next programmed line. The final tap shows your rejection screen. The other button shows your acceptance screen.

## ✨ Features

- 🎭 **Two-button trap** - One honest button, one programmed escape artist
- 🏃 **Scripted dodges** - You control the dodge count and the text for every step
- 🗂️ **20 ready-made templates** - Asking a girl out, impossible requests, parents, elder siblings, family, campus life, and friends
- 🎲 **Random template button** - No idea? Let the app pick a trap for you
- 📱 **Live preview** - The studio preview is the real player, so what you see is what they get
- 🔗 **Short publish links** - Clean links for sharing, with automatic long-link fallback so publishing never fails
- 🚫 **No accounts** - Creators publish instantly, recipients just open the link
- 📲 **Phone-first** - Built for the way links actually get shared

## 🛠️ Tech stack

| Layer | Choice |
| --- | --- |
| App | Flutter Web (Dart) |
| Hosting | Cloudflare Pages |
| Short links | Cloudflare Pages Functions + Workers KV |
| Deployment | GitHub Actions on every push to `main` |
| Auth / database | None, by design |

## 🔗 How publishing works

The whole request (words, colors, dodge script) is encoded into the link itself, so there is no user database to protect or leak.

Publish sends the encoded request to `POST /api/create`, which stores it in KV under a 6-character code and returns a short link. Opening `/r/x7k9p2` redirects to the encoded request. If the short-link service is ever unreachable, the app automatically falls back to the full encoded link, which works with no server at all.

## 💻 Run it locally

```bash
git clone https://github.com/BrightFK/no-cast-am.git
cd no-cast-am
flutter pub get
flutter run -d chrome
```

> Short links need the Cloudflare Functions in `functions/`, so they only work on the deployed site. Locally, publishing uses the long-link fallback.

## 🚀 Deploy your own

1. Fork this repo.
2. Create a Cloudflare KV namespace and bind it to your Pages project as `LINKS`.
3. Add two GitHub Actions secrets: `CLOUDFLARE_API_TOKEN` and `CLOUDFLARE_ACCOUNT_ID`.
4. Push to `main`. The workflow in `.【entity-github¦canonical_name=GitHub】/workflows/deploy.yml` builds the app, creates the Pages project if needed, and deploys it.

## 📁 Project structure

- `lib/app/` - App shell, routing, theme
- `lib/core/` - Shared constants
- `lib/features/home/` - Landing page and templates
- `lib/features/studio/` - Ask builder: models, studio screen, live player
- `lib/features/publish/` - Link encoding, recipient page
- `lib/services/` - Shared services
- `functions/api/create.js` - Creates a short link in KV
- `functions/r/[code].js` - Resolves a short link to the request

## 🗺️ Roadmap

- [ ] Yes-screen screenshot sent back to the author, with a fair notice on the ask screen
- [ ] Private results page per link: accepted or rejected, time, dodge count
- [ ] More template packs
- [ ] Share card image for WhatsApp previews

---

<div align="center">

Built by [BrightFK](https://github.com/BrightFK)

**Cast am. No cast am. Either way, somebody is laughing.** 😂

</div>
