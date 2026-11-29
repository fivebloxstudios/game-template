# FiveBlox game template

## First time on a PC

Paste this into PowerShell, then follow the questions:

```powershell
powershell -ExecutionPolicy Bypass -c "irm https://raw.githubusercontent.com/fivebloxstudios/game-template/main/setup.ps1 | iex"
```

Use the arrow keys to join a game, create a new one, or move a game you already have onto this workflow. Log in with your own GitHub account when the browser opens. Run it again whenever you join another game.

A new game can work two ways, chosen during setup:

- **A test place per person:** for several coders. Everyone tests code in their own place, and `/fiveblox:release` puts it into the Team place.
- **One place for everyone:** for one coder with builders. The coder's Rojo syncs straight into the Team place, so there are no test places and no release step.

Moving an existing game is done once, by one person, and uses a test place per person. Add a sub place for each teammate in the game's Asset Manager, choose **Move a game**, then type `/fiveblox:migrate` in Claude Code and follow along.

## Every day

Open the game's folder in Claude Code.

| Say | What happens |
|---|---|
| `/fiveblox:start` | Gets the latest code, starts a task, opens your test place. |
| `/fiveblox:feature` | Sets up a new feature: its folder, tests and notes. |
| Anything, in plain words | Claude does the work and tests it in your Studio. |
| `/fiveblox:ship` | Checks the work, waits for the tests, and merges it for everyone. |
| `/fiveblox:release` | One person puts the latest code into the Team place. |

## The one rule

**Build the map, and any UI made by hand, in the Team place. Test code in your own test place.** Anything you build in your test place gets thrown away.

Never click Connect in Rojo while the Team place is open, except during `/fiveblox:release`. Rojo would replace the code folders for everyone.
