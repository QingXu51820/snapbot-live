# Snapbot Live

Windows control panel and BepInEx bridge for running the open-source
[`snapbot-research`](https://github.com/QingXu51820/snapbot-research) stack
against a locally installed Marvel Snap client.

The two repositories are intentionally separate:

- `snapbot-research` contains the Python simulator, rules, training, models,
  and live decision loop.
- `snapbot-live` contains the Windows launcher and the in-process bridge that
  supplies state and UI actions.

Original source in this repository is Apache-2.0 licensed. Game and
third-party assemblies are not included.

> Automating live matches may violate Marvel Snap's Terms of Service and can
> result in warnings, suspensions, or permanent account termination. Use the
> passive and assisted modes before considering unattended play.

## Requirements

- Windows 10 or 11, x64.
- Marvel Snap installed through Steam.
- [.NET 8 SDK](https://dotnet.microsoft.com/download/dotnet/8.0).
- A Marvel Snap installation already prepared with BepInEx 6 for IL2CPP and
  its generated interop assemblies.
- Python 3.11-3.13 for the companion research package.

The repository does not distribute BepInEx, Unity DLLs, Il2CppInterop DLLs, or
any Marvel Snap files.

## Directory layout

Clone both repositories beside each other:

```text
workspace/
  snapbot-research/
  snapbot-live/
```

Prepare the Python side:

```powershell
cd workspace\snapbot-research
python -m venv .venv
.\.venv\Scripts\python.exe -m pip install --upgrade pip
.\.venv\Scripts\python.exe -m pip install -e ".[ml,live]"
```

## Build

Point the build at the game directory that contains `SNAP.exe`, `BepInEx`,
`GameAssembly.dll`, and the generated interop DLLs:

```powershell
cd workspace\snapbot-live
$env:MARVEL_SNAP_DIR = "C:\SteamLibrary\steamapps\common\MARVEL SNAP"
.\build.ps1
```

The script:

1. builds `SnapDirectBridge.dll` against the local BepInEx/interop assemblies;
2. publishes the self-contained Windows launcher to
   `dist\SNAP自动对战`;
3. copies the bridge DLL into `dist\SNAP自动对战\bridge`.

The launcher automatically searches for `.venv\Scripts\python.exe` and the
`snapbot` package in its own directory, parent directories, and a sibling
`snapbot-research` directory.

You can override discovery explicitly:

```powershell
$env:SNAPBOT_RESEARCH_ROOT = "D:\workspace\snapbot-research"
$env:SNAPBOT_PYTHON = "D:\workspace\snapbot-research\.venv\Scripts\python.exe"
$env:SNAPBOT_BRIDGE_DLL = "D:\workspace\snapbot-live\src\SnapDirectBridge\bin\Release\net6.0\SnapDirectBridge.dll"
```

## Run

```powershell
.\dist\SNAP自动对战\SNAP自动对战.exe
```

Start with a small match limit and the safest available mode. The Python live
loop expects the selected deck to contain 12 executable card IDs. See the
research repository for deck examples and model/training commands.

Before enabling unattended play, verify:

- the bridge answers on `127.0.0.1:51888`;
- the launcher reports the correct research directory and Python executable;
- `runs\STOP` and the UI stop control terminate the loop;
- a normal turn can play a card, a playable turn does not automatically end,
  and a completed match can advance back to matchmaking.

## Configuration and privacy

Runtime files are written under `snapbot-research\runs`. Those files can
contain player-specific state and are excluded from source control. Never
publish `runs/`, `GameState.json`, `AccountState.json`, bridge diagnostics, or
account screenshots.

See [SECURITY.md](SECURITY.md) before exposing any service or publishing logs.

## License

Original launcher and bridge source is licensed under
[Apache-2.0](LICENSE). See [NOTICE](NOTICE).
