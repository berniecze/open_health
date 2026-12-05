# Installing OuraApp on your own iPhone with a free Apple ID

No Apple Developer Program, no TestFlight: Xcode signs the app with the free
"Personal Team" every Apple ID has, and installs it over USB. The trade-off is that
**the install expires after 7 days**; re-running it from Xcode renews it and keeps
your data.

This builds the model-free app (`project-ci.yml`): ring pairing and sync, the summary,
the Oura-calibrated Readiness/Activity scores and Apple Health export. It leaves out
the on-device ML models (LibTorch, `.ptl` files), which are not needed for any of that.
`OuraApp/project-personal.yml` is that same spec with your own bundle id
(`cz.michal.ouraapp`) and team.

## On a fresh Mac

Get the code and the build tools (Homebrew from <https://brew.sh> if missing):

```bash
git clone -b phase-1-ios-personal https://github.com/berniecze/open_health.git
cd open_health
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y
source "$HOME/.cargo/env"
brew install xcodegen
```

`open_oura` comes in by itself as a Cargo git dependency. Your personal files are
**not** on GitHub and are not needed to build: the calibration file is copied to the
iPhone separately (see below).

## One-time setup

1. **Xcode** (free): install it from the Mac App Store, open it once, accept the
   licence, and let it install the iOS platform. Then point the command-line tools at
   it (asks for your password):
   ```bash
   sudo xcode-select -s /Applications/Xcode.app
   ```
2. **Your Apple ID in Xcode**: Xcode → Settings → Accounts → **+** → Apple ID. This
   creates your *Personal Team*.
3. **Your Team ID** (optional): it lets regenerating the project keep your signing.
   Skip it and choose the team in Xcode instead (see below). If you want it:
   ```bash
   defaults read com.apple.dt.Xcode IDEProvisioningTeamByIdentifier
   ```
   Use the `teamID` of the entry marked `isFreeProvisioningTeam = 1`. Newer Xcode
   versions may answer "does not exist"; then, after the first build to the phone,
   the `OU=` value of
   `security find-certificate -c "Apple Development" -p | openssl x509 -noout -subject`
   is the same ID.
4. **The iPhone**: connect it by USB and tap *Trust*. Enable
   Settings → Privacy & Security → **Developer Mode** (the switch appears after the
   phone has been connected to Xcode once) and restart when asked.

## Build and install

From the repository root:

```bash
./apps/ios/personal_build.sh                          # or OURA_TEAM_ID=XXXXXXXXXX ./apps/ios/personal_build.sh
```

Without a Team ID, choose it once in Xcode: select the **OuraApp** target →
*Signing & Capabilities* → *Team* → "Your Name (Personal Team)". Re-running the script
resets that choice, so pick it again (or pass `OURA_TEAM_ID`).

It builds the Rust core, generates `OuraApp.xcodeproj` from `project-personal.yml` and
opens it. **Do not** run plain `xcodegen generate` or `OuraApp/build_run.sh`: those are
upstream's local builds (`project.yml`), which bundle a gitignored `oura.db` and the
on-device ML models, and stop with "copy oura.db into the repository" when they are
missing. This build needs neither; the app fills its own database from your ring.

In Xcode pick your iPhone as the run destination and press **Run** (⌘R). On the first
launch iOS blocks the app until you trust it: Settings → General →
**VPN & Device Management** → your Apple ID → *Trust*.

Re-run `personal_build.sh` after pulling changes (it rebuilds the Rust core and
regenerates the project).

## Every 7 days

Connect the phone, open the project, press **Run**. The app's data (the synced
database, the calibration file) survives a reinstall. **Deleting** the app does not:
export the ring key to your password manager first (Phase 2).

## Load your Oura calibration

On the Mac the fit writes `local/export_score_params.json`
(`tools/fit_export_scores.py`). AirDrop it to the iPhone (or save it to Files), then in
the app: profile → **Oura-calibrated scores** → *Import calibration file*. The home
screen then shows the Readiness & activity card once the ring has synced.

## Free-tier limits

- 7-day expiry; at most 3 sideloaded apps per device; a limited number of new bundle
  ids per week, so keep `cz.michal.ouraapp` rather than renaming it often.
- If Xcode refuses to sign because of a capability, it is HealthKit (the only one the
  app requests; Bluetooth background sync is a plain background mode and works). Then
  remove the `com.apple.developer.healthkit` key from `OuraApp.entitlements` for your
  local build; everything except Apple Health export keeps working.
- Switching to the paid program later only changes `OURA_TEAM_ID` (and unlocks
  TestFlight, see `TESTFLIGHT.md`).
