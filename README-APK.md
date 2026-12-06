# Roblox Studio Mobile — Android APK packaging

**Status: scaffold ready, no APK built yet (2026-12-06).**
The Capacitor wrapper, Android project, and GitHub Actions build are prepared
and verified locally. The first real APK is built in GitHub Actions after the
files are pushed to a repo — see "How the APK is built" below.

> **This is NOT official Roblox Studio and is NOT affiliated with, endorsed
> by, or connected to Roblox Corporation.** It is an unofficial companion
> builder made for Ace. It does not contain Roblox Studio, does not pretend
> to be Roblox, and must never be distributed as if it were.

---

## 1. Why there is no official Roblox Studio APK

Roblox Studio is officially **Windows and macOS only**. Roblox's own setup
page lists it as "a free application available on Windows and Mac":

| | Minimum | Recommended |
|---|---|---|
| OS | Windows 10 or macOS 10.14 | Windows 11 or macOS 14+ |
| Memory | 3 GB RAM | 8 GB RAM |
| Screen | — | 1600 × 900 or higher |

Roblox's education FAQ states plainly: *"Roblox Studio cannot run on
Chromebooks or mobile devices such as smartphones."* There is no Android,
iOS, iPad, Chromebook, or Linux version, and Roblox only distributes Studio
from roblox.com — any "Roblox Studio APK" on a third-party site did not come
from Roblox and should not be downloaded. **We do not download or link any
unofficial Studio APK.**

The only official mobile creation paths (verified Dec 2026):

- **Roblox Build** (announced 16 July 2026) — an AI prompt-to-game tab
  inside the main Roblox app. Public alpha began in New Zealand on
  28 July 2026, expanded to Serbia and Singapore at RDC 2026 (11 Sept 2026),
  and later gained desktop access and an asset library. It is a companion to
  Studio, not a phone version of it, and it is region-limited — it may not
  appear in Ace's Roblox app in the Philippines/Canada yet.
- **Studio Lite** — a community experience inside the Roblox app that offers
  basic building on mobile. Also a companion, not Studio.
- **Creator Hub in a mobile browser** — manage creations, but not a 3D editor.

That gap is exactly what this project fills: a mobile-first builder that
works on Ace's phone, with a real path back into desktop Studio.

## 2. What this APK is

A **Capacitor wrapper** around the Studio Mobile web app (built separately
as a mobile-first web app). Capacitor takes the web app in `www/` and ships
it inside a native Android app, so it installs like a normal app, works
offline, and can use native features (file download/share for exports) later.

- **App ID:** `com.ace.robloxstudiomobile`
- **App name:** Roblox Studio Mobile
- **Target device:** Ace's Infinix HOT 60 Pro+ (Android)
- **Stack:** Capacitor 9.1.0 · compileSdk/targetSdk 37 (Android 16) ·
  minSdk 26 (Android 8.0) · Gradle 9.8.2 · JDK 17
- **Build output:** unsigned **debug APK** (`app-debug.apk`) — for sideload
  testing on Ace's own phone. Not signed for Google Play.

### What the app inside does

- **Build viewport** — a 2D top/side editor view of the place: add, move,
  resize, recolor, and delete Parts (Block, Sphere, Cylinder, Wedge, Spawn,
  etc.), with a part list.
- **Explorer + Properties** — a tree of the place (Workspace, Lighting,
  ServerScriptService, StarterPlayer…) and editable properties per part
  (Name, Size, Position, Color, Material, Anchored, CanCollide, Transparency).
- **Luau script editor** — write/edit scripts attached to parts, with basic
  syntax highlighting and a script list.
- **AI assistants (in-app, keys entered by Ace, stored only on his device):**
  - **Groq** — fast model calls from Ace's own Groq API key, for generating
    Luau code and part layouts from a prompt.
  - **Muse** — Ace's own Muse assistant as a second AI option (manual
    handoff / prompt copy — there is no Muse inference API to call from the
    app; the app never spends Ace's Muse tokens by itself).
- **Export** — downloads the project as a **`.rbxlx`** place file and/or a
  **Rojo project** (`default.project.json` + Luau sources), which open in
  real Roblox Studio on PC.
- **Publish (Open Cloud)** — updates an existing place on Roblox directly
  from the phone (see §4).

## 3. Honest limits — read this before testing

| Claim | Truth |
|---|---|
| "It's Roblox Studio on mobile" | **No.** Official Studio does not exist on Android. This is a companion builder. |
| Real 3D rendering / Play Solo | **Not included.** The phone app has a 2D editor view only. It cannot run the Roblox engine, render 3D, or playtest like desktop Studio. |
| Playtesting | Open the exported `.rbxlx` in real Studio on PC and press Play there, or play the published place in the Roblox app. |
| Physics, unions, meshes, Terrain, plugins | **Not supported** in the mobile builder. Parts and Luau scripts only. |
| Publishing | Updates an **existing** place only (see §4). It cannot create a brand-new experience — create the place once in Studio or on create.roblox.com, then publish updates from the phone. |
| AI | Groq needs Ace's own Groq key; Muse is a manual handoff, not an in-app API call. Neither AI can see the real 3D scene — they work from the project data the app sends them. |
| Offline | Building and editing work offline. AI and Publish need internet. |

## 4. Publishing via Roblox Open Cloud (Assets API)

The app publishes by updating an existing place with the official
**Open Cloud Assets API** (documented in Roblox Creator Docs,
"Usage guide for place publishing"). No Roblox password is ever used —
only an API key Ace creates himself.

- **Endpoint:** `PATCH https://apis.roblox.com/assets/v1/assets/{placeId}`
- **Auth header:** `x-api-key: <API key from Creator Dashboard>`
- **Body (multipart form):**
  - `request` = `{"assetId": "<placeId>", "assetType": "Place", "published": true}`
  - `fileContent` = the `.rbxlx` file (`application/xml`; `.rbxl` binary uses `application/octet-stream`)
- **`published` must be explicitly `true`** — otherwise the upload only
  saves an unpublished version.
- **Async:** the call returns an **Operation ID**, not a version number.
  Poll `GET https://apis.roblox.com/assets/v1/operations/{operationId}`
  until `done`, then read `response.revisionId` (or `error`).
- **Setup Ace needs (one time, in Creator Dashboard):**
  1. Create an API key, add **assets** to Access Permissions, add **Read**
     and **Write** operations for the game.
  2. Get the **Place ID** from the Creator Dashboard URL, e.g.
     `create.roblox.com/dashboard/creations/experiences/0000000/places/111111/configure`
     → Place ID is `111111`.
- **Limitations (from Roblox docs):** the API does **not** update
  `EditableImage`, `EditableMesh`, `PartOperation`, `SurfaceAppearance`,
  or `BaseWrap` instances — if a game contains those, publish from Studio
  after modifying them.

## 5. How the APK is built

**This VM cannot build the APK.** Verified 2026-12-06: Node v24.22.1 and
Python 3.12 are present, but there is **no Java and no Android SDK**, and
Gradle needs both. So the real build runs in **GitHub Actions**
(`.github/workflows/build-apk.yml`):

1. Push this folder to a GitHub repo (see §6).
2. GitHub Actions runs on `ubuntu-latest`: installs Node 24, **JDK 17**
   (Temurin), and the Android SDK.
3. `npm ci` → `npx cap sync android` → `./gradlew assembleDebug`.
4. The APK is uploaded as artifact **`roblox-studio-mobile-debug-apk`**
   (kept 30 days). Download it from the Actions run page.

**Local build (only on a machine with JDK 17 + Android SDK):**

```bash
npm install
npx cap sync android
bash scripts/build-apk.sh            # debug APK
bash scripts/build-apk.sh --release  # release APK (unsigned — sign it yourself)
```

**Before building:** the real Studio Mobile web app export must be copied
into `www/` (replacing the placeholder `www/index.html`), then run
`npx cap sync android`. Until then the APK installs and opens, but only
shows the placeholder page — that is expected, not a bug.

## 6. Repo status and exact next steps

**Checked 2026-12-06 via GitHub (account `unknownperson101607-ship-it`):**
Ace has exactly **2 public repos** — `Dart-Dash` and `Barber-Empire`.
**There is no repo for Roblox Studio Mobile yet, and none was created.**
Nothing was pushed.

**Ace needs to decide (ask him, do not guess):**

1. **Repo choice** — one of:
   - (a) New repo, e.g. `Roblox-Studio-Mobile` (recommended — keeps it
     separate from the Barber Empire script), or
   - (b) A folder inside the existing `Barber-Empire` repo (not recommended
     — that repo is for the Bubble Auto script).
2. **Push these files** to `main` of the chosen repo (from this folder):
   `package.json`, `package-lock.json`, `capacitor.config.ts`,
   `www/index.html`, `android/`, `scripts/build-apk.sh`,
   `.github/workflows/build-apk.yml`, `.gitignore`, `README-APK.md`,
   `TEST-REPORT.md`. (`node_modules/` is git-ignored; Actions runs `npm ci`.)
3. **Run the workflow** — it triggers automatically on push to `main`, or
   manually via Actions → "Build APK (debug)" → Run workflow.
4. **Download the APK** — Actions run → Artifacts →
   `roblox-studio-mobile-debug-apk` → `app-debug.apk`.
5. **Install on the Infinix HOT 60 Pro+** — transfer the APK, allow
   "Install unknown apps" for the browser/files app when asked, tap Install.
6. **Test with `TEST-REPORT.md`** and send back what to fix.

## 7. Security — keys and secrets

- **No secrets are stored anywhere in this scaffold.** No Roblox password,
  no Groq key, no Muse key, no Open Cloud API key in any file.
- API keys (Groq, Open Cloud) are entered **in the app, on Ace's device
  only**, and stored locally on the device. They are never sent to our
  servers or committed to git.
- The `.gitignore` blocks `.env`, keystores, APKs, and build outputs.
- The GitHub Actions workflow builds a **debug** APK only and uploads it
  as a run artifact; it publishes nothing to Roblox and touches no account.

## 8. Project layout

```
roblox-studio-mobile-apk/
├── README-APK.md                  # this file
├── TEST-REPORT.md                 # Ace's test report template
├── package.json                   # Capacitor 9 deps + npm scripts
├── capacitor.config.ts            # appId com.ace.robloxstudiomobile
├── www/index.html                 # PLACEHOLDER — real web app export goes here
├── android/                       # real Capacitor Android project (generated)
│   ├── app/build.gradle           # applicationId com.ace.robloxstudiomobile
│   └── app/src/main/java/com/ace/robloxstudiomobile/MainActivity.java
├── scripts/build-apk.sh           # local Gradle build (needs JDK 17 + SDK)
└── .github/workflows/build-apk.yml # cloud build: JDK 17 + Android SDK → APK artifact
```

## 9. Sources (checked 2026-12-06)

- Roblox Creator Docs — Studio setup / system requirements (Windows 10+ /
  macOS 10.14+, 3 GB min / 8 GB recommended; "free application available on
  Windows and Mac"); education FAQ: Studio "cannot run on Chromebooks or
  mobile devices such as smartphones".
- Roblox — "Build Without Limits on Roblox" (16 July 2026): Build announced;
  public alpha New Zealand 28 July 2026; RDC 2026 (11 Sept 2026) expansion
  to Serbia and Singapore + desktop access.
- Roblox Creator Docs — "Usage guide for place publishing" (Open Cloud
  Assets API): `PATCH apis.roblox.com/assets/v1/assets/{placeId}`,
  `x-api-key`, `fileContent`, `assetType: Place`, `published: true`,
  async Operation ID, and the EditableImage/EditableMesh/PartOperation/
  SurfaceAppearance/BaseWrap limitation.
- Capacitor docs — `npx cap add android` workflow; Capacitor 9 requires
  JDK 17, minSdk 26, targetSdk 37.
