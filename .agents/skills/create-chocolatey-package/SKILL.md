---
name: create-chocolatey-package
description: >-
  Create and test new Chocolatey automatic (AU) packages in this repository
  (Smart123s/chocolatey-packages). Use when the user asks to create, scaffold,
  add, or package a new Windows application for Chocolatey, including
  self-contained packages, remote-download installers/portables, metapackages,
  icons, shortcuts, shim ignores, and AU update scripts.
---

# Create a Chocolatey Package

Follow this runbook when adding a new Chocolatey package to this repository (`Smart123s/chocolatey-packages`).

## 1. Choose the Package Type

Decide which layout matches the upstream software:

| Type | When to Use | Package Files |
| :--- | :--- | :--- |
| **Self-contained (bundled)** | Portable/standalone software where redistribution is allowed by license. Prefer for single-file `.exe` tools or multi-file `.zip` archives. | `<pkg>.nuspec`, `update.ps1`, `tools/VERIFICATION.txt`, `tools/LICENSE.txt`, `tools/chocolateyinstall.ps1` (optional for single CLI `.exe`), `tools/chocolateyuninstall.ps1` (when cleanup beyond `tools/` is needed, e.g., shortcuts, registry/startup entries, services, or external files) |
| **Remote download** | Software distributed as a setup installer (`.exe`/`.msi`) or portable archive downloaded at install time from upstream. | `<pkg>.nuspec`, `update.ps1`, `tools/chocolateyinstall.ps1`, `tools/chocolateyuninstall.ps1` |
| **Metapackage set** | Both an installer **and** a portable build exist upstream. Create three packages: `<pkg>` (metapackage), `<pkg>.install`, and `<pkg>.portable`. | All three folders; `<pkg>` pins `<dependency id="<pkg>.install" version="[<ver>]" />` |

> **Self-contained rule:** If the software is a single `.exe`, embed `<name>.exe` in `tools/`. If it is a multi-file `.zip`, **do not unzip it into the `.nupkg`** — bundle the `.zip` itself in `tools/<name>.zip` and extract it during `chocolateyinstall.ps1` with `Get-ChocolateyUnzip` (removing the `.zip` afterward). `.gitignore` already excludes `*.nupkg`, `*.exe`, `*.zip`, `*.msi`, `*.dll`, and `*.7z`.

## 2. Prepare and Commit the Icon First

Chocolatey icons must use an immutable **jsDelivr commit permalink** (never a branch name like `main` or `master`):

1. **Upstream GitHub icon available?** If the upstream repo already has a clean `.png` or `.svg` icon, get its commit SHA and use:
   `https://cdn.jsdelivr.net/gh/<owner>/<repo>@<full-commit-sha>/<path/to/icon.png>`
2. **Otherwise, host it in this repo:**
   - Save the icon to `icons/<package-id>.png` (or `.svg`).
   - Commit the icon **first** before writing the `.nuspec`:
     ```powershell
     git add icons/<package-id>.png
     git commit -m "[<package-id>] Upload icon"
     git rev-parse HEAD
     ```
   - Use that exact commit SHA in `<iconUrl>`:
     `https://cdn.jsdelivr.net/gh/Smart123s/chocolatey-packages@<full-commit-sha>/icons/<package-id>.png`

## 3. Author the `.nuspec`

Create `<pkg>/<pkg>.nuspec` following the repository schema and metadata conventions. See [references/nuspec-and-scripts.md](./references/nuspec-and-scripts.md) for the complete template and field rules.

Key rules:
- `<owners>` is always `Smart123s`.
- `<packageSourceUrl>` is `https://github.com/Smart123s/chocolatey-packages/tree/master/<pkg>`.
- `<version>` must be valid NuGet/Chocolatey format with **no leading zeros** in numeric segments (e.g., `2024.6.15.1`, not `2024.06.15`).
- For `.install` / `.portable` variants, use titles `<Title> (Install)` and `<Title> (Portable)` and add the `portable` tag on portable packages.
- End `<description>` with the repository's standard `Package updates` note mentioning `update.ps1`.
- Document any supported package parameters (`/NoDesktopShortcut`, `/NoStartMenuShortcut`) in `<description>`.
- Include `<files><file src="tools/**" target="tools" /></files>`.

## 4. Write Install, Uninstall, Shortcuts, and Shims

See [references/nuspec-and-scripts.md](./references/nuspec-and-scripts.md) for copy-ready patterns.

- **Self-contained `.zip`:** Extract `tools/<pkg>.zip` with `Get-ChocolateyUnzip`, then delete the `.zip`. Include `tools/VERIFICATION.txt` (with Download URL and SHA256) and `tools/LICENSE.txt`.
- **Self-contained single `.exe`:** Chocolatey automatically shims `.exe` files in `tools/`. Only add `tools/chocolateyinstall.ps1` if you need an architecture guard (e.g., 64-bit check) or shortcuts.
- **Remote installer:** Use `Install-ChocolateyPackage` with `url`/`url64bit`, `checksum`/`checksum64`, `checksumType`/`checksumType64 = 'sha256'`, `softwareName`, `silentArgs`, and `validExitCodes`.
- **Shim ignore & GUI shims:** When an extracted archive contains helper/driver/secondary `.exe` files, create `<file>.ignore` for every `.exe` other than the main executable so `PATH` is not polluted. For GUI apps, also create `<targetExe>.gui` so no console window flashes.
- **Shortcuts (Start Menu & Desktop):** Read `$packageParameters = Get-PackageParameters`, resolve folders via `[Environment]::GetFolderPath('CommonPrograms')` and `[Environment]::GetFolderPath('DesktopDirectory')` (handles redirected folders cleanly), respect `/NoStartMenuShortcut` and `/NoDesktopShortcut`, and call `Install-ChocolateyShortcut`.
- **Uninstall (`tools/chocolateyuninstall.ps1`):**
  - For installers (`EXE`/`MSI`): use the official Chocolatey uninstall template (`Get-UninstallRegistryKey` + `Uninstall-ChocolateyPackage`), parsing quoted `UninstallString` paths safely (and appending ` _?=$installDir` for NSIS installers when needed).
  - For portable/self-contained packages: include `chocolateyuninstall.ps1` whenever uninstall needs cleanup beyond what Chocolatey removes automatically from `tools/` — for example, removing Start Menu/Desktop `.lnk` shortcuts, registry or auto-start entries (e.g., `HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run` as in `turnoffxboxcontroller`), files extracted outside `tools/` (`Uninstall-ChocolateyZipPackage`), scheduled tasks, services, or stopping background processes.
  - Only omit `chocolateyuninstall.ps1` when the package leaves nothing outside `tools/` (e.g., a standalone CLI `.exe` with no shortcuts or system modifications).

## 5. Metapackage Setup (When Both Install & Portable Exist)

When creating `<pkg>`, `<pkg>.install`, and `<pkg>.portable`:
- `<pkg>/<pkg>.nuspec` has its own `<version>` matching `<pkg>.install` and pins the dependency with exact brackets:
  `<dependency id="<pkg>.install" version="[<version>]" />`
- `<pkg>/tools/chocolateyinstall.ps1` is a one-line comment: `# Metapackage for <pkg>.install`.
- `<pkg>.install/update.ps1` must guard its `Update-Package` call with `if ($MyInvocation.InvocationName -ne '.') { ... }` so the metapackage can dot-source it.
- `<pkg>/update.ps1` dot-sources `. $PSScriptRoot\..\<pkg>.install\update.ps1`, overrides `au_SearchReplace` to update the bracket-pinned dependency version `"[$($Latest.Version)]"` (and `<releaseNotes>` if versioned), defines an empty `function global:au_BeforeUpdate { }`, and calls `Update-Package -ChecksumFor none`.

## 6. Write the AU `update.ps1` Script

- Import `chocolatey-au` (and `wormies-au-helpers` if needed — both are available in AppVeyor CI).
- For GitHub releases, dot-source `..\_scripts\Get-GitHubLatestReleaseLinks.ps1` and call `Get-GitHubLatestReleaseLinks -User '<owner>' -Repository '<repo>'` (add `-absolutelatestrelease` if the repo does not mark a "Latest" release).
- In `au_BeforeUpdate`:
  - Self-contained: set `$Latest.FileType` and call `Get-RemoteFiles -Purge -NoSuffix -FileNameBase '<pkg>'` (which populates `$Latest.Checksum64`). Validate archive contents if appropriate.
  - Remote download: compute `$Latest.Checksum64 = Get-RemoteChecksum $Latest.URL64`.
- Run `update -ChecksumFor none` (since checksums are already computed in `au_BeforeUpdate`) inside `Push-Location $PSScriptRoot` / `Pop-Location`, catching `'Unable to connect to the remote server'` as `'ignore'`.

## 7. Test and Verify

1. **Test AU update end-to-end:** Temporarily set `<version>` in `<pkg>.nuspec` to an older version (e.g., `0.0.1`) and run `.\update.ps1` from inside `<pkg>/`.
   - Confirm AU detects the latest version, updates `<version>` in `.nuspec`, updates URLs/checksums in `chocolateyinstall.ps1` or `VERIFICATION.txt`, downloads any embedded file, and packs `<pkg>.<version>.nupkg`.
   - For metapackages, test `<pkg>.install`, `<pkg>.portable`, and `<pkg>` (confirming the pinned `[<version>]` dependency updates).
2. **Test install/uninstall locally (when safe/applicable):**
   ```powershell
   choco install <pkg> -dv -y -s .
   choco uninstall <pkg> -dv -y
   ```
   Or run `Test-Package` from inside `<pkg>/`.
3. **Check `git status`:** Ensure no `.nupkg`, `.zip`, `.exe`, or scratch files are staged, and verify `<iconUrl>` loads over HTTPS.
4. **Commit & push:** Use commit messages like `[<pkg>] Initial commit`. To trigger AppVeyor to push a new package immediately, include `[AU <pkg>]` (for AU packages) or `[PUSH <pkg>]` (for manual packages) on the first line of the commit message.

## Reference Examples in This Repository

Inspect these live packages in the repository root directly when scaffolding a new package:

- **Self-contained bundled `.zip` + shims + shortcuts + uninstall:** `appsandbox/` (`appsandbox.nuspec`, `update.ps1`, `tools/chocolateyinstall.ps1`, `tools/chocolateyuninstall.ps1`, `tools/VERIFICATION.txt`)
- **Self-contained single-file `.exe` (no install script needed):** `signalbackup-tools/`
- **Self-contained single-file `.exe` extracted from `.tar.gz` during update:** `ipatool/`
- **Metapackage + remote installer + remote portable set:**
  - Metapackage (version-pinned `[<version>]` dependency): `ytm-rs/`
  - Remote EXE installer + official-template uninstall: `ytm-rs.install/`
  - Remote ZIP portable + Start Menu shortcut: `ytm-rs.portable/`
- **Remote NSIS installer + `_?=$installDir` uninstall:** `pear-desktop/`
- **Extra uninstall cleanup (registry auto-start entry):** `turnoffxboxcontroller/`
- **Nuspec, install/uninstall, shortcut, shim, and verification templates:** [references/nuspec-and-scripts.md](./references/nuspec-and-scripts.md)
