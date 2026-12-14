# Build and open Supreme Battlegrounds

## Fastest path: download the ready-made Studio place

The GitHub Actions workflow builds `SupremeBattlegrounds.rbxl` with the pinned Rojo version and uploads it as an artifact.

1. Open the repository's [Actions page](https://github.com/FyLEXe123/chaos-battlegorunds/actions).
2. Open the latest successful **Luau syntax checks** run.
3. In the Artifacts section, download **SupremeBattlegrounds-Roblox-Place**.
4. Extract the downloaded ZIP.
5. Open `SupremeBattlegrounds.rbxl` in Roblox Studio using File → Open.

The workflow artifact is retained for 30 days. If it has expired, open the Actions workflow, choose **Run workflow**, and start a fresh build from the `main` branch.

## Build locally on Windows

Requirements:
- Roblox Studio.
- Git, to download the project.
- Rokit, to install the pinned project toolchain.

From the repository folder, install the pinned Rojo version and build:

```powershell
rokit install
New-Item -ItemType Directory -Force build | Out-Null
rojo build default.project.json -o build/SupremeBattlegrounds.rbxl
```

The project pins Rojo 7.7.1 in `rokit.toml`. Keep the CLI version consistent with the project.

## Optional: live sync with Studio

For live file-to-Studio syncing, install the matching Rojo 7 Studio plugin, then run:

```powershell
rojo serve
```

Open the place in Studio and connect using the Rojo plugin. Live sync is optional; it is not required just to open the built `.rbxl` file.

## Important testing note

A successful Rojo build confirms that the project tree can be assembled into a place file. It does not confirm that Roblox Studio can open it without runtime errors, that combat behaves correctly, or that mobile controls fit every device. Those checks remain on the Studio test checklist.
