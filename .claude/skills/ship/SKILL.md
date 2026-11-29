---
name: ship
description: Save finished work to GitHub and merge it for the team. Use when someone says ship, save it, send it, or that a task is done.
---

1. Update the project memory for what this task changed: `docs/features/<name>.md` for each feature it touched (create one for a new feature, following `docs/features/README.md`), `docs/STYLE.md` if the look or feel changed, `docs/GAME.md` if the design did. Write down what a later session couldn't work out from the code: why it was done this way, what's still open. Skip what the code already says.
2. Run `mise run format`. Stage only the files that belong to this task, docs included, then commit with a short lowercase message and no prefix ("shop menu", "fix egg hatch").
3. Run `git fetch origin` then `git rebase origin/main`. Resolve conflicts yourself only when both sides' intent is clear. Otherwise run `git rebase --abort` and explain in plain language who changed what.
4. Run `mise run check`. Fix any error and repeat.
5. If their test place is connected, playtest with `start_stop_play` and read `get_console_output`. Fix errors from this task.
6. Run `git push -u origin HEAD` then `gh pr create --fill`.
7. If the change touches saved player data (`src/core/playerData`), Robux purchases (`ProcessReceipt`, `ProductId`), or project setup (`.rogen.json`, `mise.toml`, `wally.toml`), stop here. Give them the pull request link to send to a programmer on the team.
8. Otherwise run `gh pr merge --squash --delete-branch`, then `git switch main` and `git pull --ff-only`.
9. Tell them in one or two plain sentences what is now in the game code. Merging does not put it in the Team place. That happens at `/release`.
