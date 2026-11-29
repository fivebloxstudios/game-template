# game-template

A FiveBlox Studios Roblox game. Several people work on it at once, each on their own PC with their own Studio and Claude Code. Some of them are not programmers, so explain things in plain language, run the git commands yourself, and never ask them to resolve a merge conflict.

## Project memory

Each session starts with no memory of earlier ones. What a later session needs to know goes in these files, not in chat:

- @docs/GAME.md: what the game is.
- @docs/STYLE.md: how it looks and feels. New UI follows it.
- `docs/features/<name>.md`: how one feature works, why, and what's left. Read the notes for every feature a task touches before changing it.

`/ship` keeps them current. Keep them short and true: fix a wrong line, don't add a contradicting one.

Keep the conversation small: one task per session. Hand broad searches and reviews to a subagent so only its answer comes back, and search the Studio tree by narrow path instead of dumping it.

## Two places, two jobs

| | Team place (`TEAM_PLACE_ID`) | Test place (`MY_PLACE_ID`, one per person) |
|---|---|---|
| Used for | Map, models, assets, and any UI built by hand. Everyone at once through Team Create. | Trying code from this person's branch. |
| Rojo | Blocked, except during `/release`. | Connected while working. |
| Saved how | Team Create and Roblox version history. | Disposable. Anything built here is lost at the next copy. |

Code lives in git, under `src/`, including UI built in code. Everything else lives in the Team place.

Rojo must never stay connected to the Team place. It overwrites the shared session and deletes whatever it owns that the local checkout doesn't have, for everyone in the session. `servePlaceIds` in `.rogen.json` enforces this.

## Studio MCP rules

- Each PC talks to its own Studio. Before any tool that changes something, call `list_roblox_studios` and pass the `studio_id` whose place ID matches the place you mean. `.env` holds `MY_PLACE_ID`, `mise.toml` holds `TEAM_PLACE_ID`.
- Never edit scripts through Studio. Change the files in `src/` and let Rojo sync them. `multi_edit` is denied for this reason.
- In the Team place, other people are editing live. Only touch what the task needs, check nobody else is working on that object, and never delete or restructure a shared folder without asking.
- Never click or trigger Publish to Roblox.

## Getting new world work into a test place

The test place does not update by itself. When code needs newer map or UI, ask the person to: open the Team place, File > Save to File As, open that file, File > Publish to Roblox As, and pick their own test place. Then run `/start` again.

## Git

- `/start` begins a task, `/ship` merges it, `/release` puts `main` into the Team place.
- One short-lived branch per task, `<github-login>/<task>`. Merge the same day when possible, since long branches are what cause conflicts.
- Commits are made as the person at this PC. Never change `user.name` or `user.email`.
- Before changing `.rogen.json` or moving top-level `src` folders, check what the generated `default.project.json` will stop mounting.

## Layout (rogen)

`src/` is routed by filename: `X.server.luau` goes to `ServerScriptService.server/...`, `X.client.luau` to `StarterPlayerScripts.client/...`, everything else to `ReplicatedStorage.shared/...`. Wally mounts `ReplicatedStorage.packages` and `ServerScriptService.packages`.

- `src/platform/`: generic utilities (Observers, RemoteWrapper, util).
- `src/core/`: game-wide code (Remotes, player data).
- `src/features/<name>/`: one folder per feature. Keeping work in separate feature folders is what lets people work at the same time.

Scripts and shared modules land in different services, so `.server` and `.client` files require shared modules with `@game/ReplicatedStorage/shared/...`. `./` only works between files that end up in the same place.

Studio-only content lives in `ReplicatedStorage.assets` (lowercase) and is referenced directly from code. Never round-trip assets through `.rbxm`, because InstanceHandle attributes are dropped silently.

## Code conventions

These come from how Sarim writes code in our games. Follow them in every file.

**Declarations and file shape**
- `const` for every binding that is never reassigned, including `const function`. `local` only when mutated. Tabs. Strict mode comes from `.luaurc`, so no `--!strict` headers.
- Modern Luau: `for _, item in list do` (never `pairs`/`ipairs`), `if a then b else c` expressions, backtick strings, `continue`, `+=`.
- File order: a short header comment if the file's job isn't obvious from its name, then services one per line sorted longest name first, blank line, requires (packages, platform utils, core, feature modules, relative last), blank line, constants, then state tables, helpers, and wiring last.
- `SCREAMING_CASE` for tunables, each with a short comment on what the number controls. PascalCase for instance refs. Name each instance path once (`const Menu = HUD.Index`) and go from there.

**Naming**
- Full names: `wanderer`, `deltaTime`, `offsetX`, never `w`, `dt`, `dx`, `idx`, `hrp`. Abbreviate only names that would be 20+ characters.
- PascalCase for scripts and table modules, camelCase for single-function modules named after what they do (`emitParticleAt`), verbs for action modules (`AwardCoins`), lowercase folders.
- Maps are named for their key (`LeaderstatsByPlayer`, `PlayersByStage`). The player's own data starts with `my` (`myStats`). Atoms end in `Atom`, Janitors in `Maid`, config entries read from data in `Def`. Paired names stay symmetric (`driver`/`steerer`).

**Flow, comments and types**
- Guard clauses and early returns, one condition per `if ... then return end`. A blank line between steps of different kinds.
- Few comments, only for why, in short lowercase plain words. Credit borrowed code in its header. No commented-out code and no debug `print`s left behind.
- Annotate every function's parameters and return. Export types other files use, with `read` fields on config. Type state tables where they're declared.
- `WaitForChild(name, timeout)` followed by an `IsA` check, or `FindFirstChild` with a guard.

**Game patterns**
- Lifecycles use the Observers utilities. Callbacks return a cleanup function or `nil`, and every connection made inside one goes into its cleanup or its `Maid`. Listener and register functions return a function that undoes them.
- State lives in Charm atoms, one module per data group split into `actions` (immutable, `table.clone` down the path) and `selectors`. charm-sync replicates it, sending each player only their own data. Saved data comes from ProfileStore and is keyed by `UserId`, never by name.
- Declare every remote in `core/Remotes.luau` through RemoteWrapper with a GreenTea schema. Server handlers still check by hand: types, NaN and inf, sensible ranges, that the player owns what they're using (the tool, gun or pet), distance from their character, a rate limit, and the player's `Loaded` attribute.
- Purchases go through one receipt router in `core/` that each feature registers its products with. Grant only inside `ProcessReceipt`, never from `PromptProductPurchaseFinished`. Record each `PurchaseId` so a retried receipt can't grant twice, and don't rely on anything the player set before buying.
- Timers and round phases use `workspace:GetServerTimeNow()`: store when they start and end, and let clients count down themselves.
- CollectionService tags for entities. Attributes for data, read and written through one small module per entity so attribute names are typed once.
- Settings modules stay minimal: only the few values worth tuning. Check Studio setup and config at load with `assert` and a message that says exactly what to fix.
- Nothing dev-only ships: no hard-coded dev UserIds that grant items, no API keys or secrets in code, no backup folders in the Team place.
- Avoid clutter such as per-folder `init.meta.json` files. Put shared helpers in `src/platform/` instead of copying them between features.

Meet the spec with as little maintenance burden as possible. Reuse and simplify, and raise it with a programmer on the team before adding anything that needs a lot of bespoke code.
