# game-template

A FiveBlox Studios Roblox game. Several people work on it at once, each on their own PC with their own Studio and Claude Code. Some of them are not programmers, so explain things in plain language, run the git commands yourself, and never ask them to resolve a merge conflict. When you need their answers, ask with the `AskUserQuestion` tool, your recommended answer first, never as a list of questions in your message.

## Project memory

Each session starts with no memory of earlier ones. What a later session needs to know goes in these files, not in chat:

- @docs/GAME.md: what the game is.
- `docs/STYLE.md`: how it looks, sounds and feels. Read it before any UI, sound or effects work. A rule in `.claude/rules/` reminds you when you open client code.
- `docs/features/<name>.md`: how one feature works, why, and what's left. Read the notes for every feature a task touches before changing it.

`/fiveblox:ship` keeps them current. Keep them short and true: fix a wrong line, don't add a contradicting one.

## Using Claude well

Usage is limited and shared by the team, so spend it on the work, not on finding things:

- Start from the feature notes, not the code. Open only the files the task needs, read the part you need, and don't re-read what's already in this conversation.
- Hand broad searches to a subagent with `model: "haiku"`, and reviews to one with `model: "sonnet"`, so only the answer comes back. Keep your own model for design and tricky code.
- Query Studio by narrow path, never the whole tree. Take screenshots only to check something visual, not to find out what's there.
- Test rules and maths with a spec in `tests/` instead of repeated playtests. Playtest once, for feel, at the end.
- Make independent calls together in one step.
- When a task moves to a new phase (planning to building, building to checking), run `/compact` with a focus, such as `/compact keep the shop spec and open bugs`. When the person moves to an unrelated task, suggest a new session, since what's done is in the notes.

## Code, builds and sessions

Every task is code, a build, or both. Say which before starting, because they're done differently:

- **Code** is anything in `src/`: systems, rules, UI made in code. It runs on a task branch and is tried in the test place with Rojo.
- **A build** is the map, models, terrain, lighting, hand-made UI and assets. It lives in the Team place and is made in Studio, by the person or by you through Studio MCP. It needs no branch and no Rojo.
- **Both:** agree on the names and tags the code will look for first. Then do the code half on a branch and the build half in the Team place.

One task per session. When a request holds pieces that could each stand alone, suggest a session for each, say which piece goes where, and carry on here if they'd rather.

Pieces that touch different files can run at the same time in parallel sessions, and that is the fastest way to build. A build in the Team place can run alongside a code task, and two code tasks on different features can be written at once. Offer to start them, since in the Claude desktop app you can start sessions yourself. Only one session can sync with Rojo at a time (one port, one test place), so parallel code tasks take turns playtesting. Two sessions never edit the same files.

## Quality bar

FiveBlox is small, and its games compete with the best on Roblox. Working isn't finished. Think like a game designer, a UI and UX designer, a sound designer, a VFX artist, an animator and a builder at once:

- Every player action gets feedback: a sound, a visual response and a clear change of state. A silent click or an instant snap is a bug.
- UI follows `docs/STYLE.md` and reads well on phone, PC and console. It has thumb-sized targets, animates in and out, and has every state designed: empty, loading, locked, can't afford, success and error.
- Feel matters: animation, camera, screen shake, particles, rarity colours and number pop-ups where they earn their place. Tune the numbers so the first minute feels great.
- Builds match the game's art style. They are lit on purpose, readable at a glance, and light on parts and draw calls.
- Design for a new player who reads nothing: they should understand what to do, why they want to, and what they got.
- Spot what the person didn't ask for but players will notice, and offer it as a recommendation. Never grow scope silently.
- Before calling something done, playtest it, look at screenshots, and check it against `docs/STYLE.md` and the feature's spec.

## Two places, two jobs

| | Team place (`TEAM_PLACE_ID`) | Test place (`MY_PLACE_ID`, one per person) |
|---|---|---|
| Used for | Map, models, assets, and any UI built by hand. Everyone at once through Team Create. | Trying code from this person's branch. |
| Rojo | Never connected, except during `/fiveblox:release`. | Connected while working. |
| Saved how | Team Create and Roblox version history. | Disposable. Anything built here is lost at the next copy. |

Code lives in git, under `src/`, including UI built in code. Everything else lives in the Team place.

Rojo must never stay connected to the Team place. It overwrites the shared session and deletes whatever it owns that the local checkout doesn't have, for everyone in the session. Only the release server is locked to the Team place, so before telling someone to click Connect, check with `list_roblox_studios` that their test place is the one open.

## Studio MCP rules

- Each PC talks to its own Studio. Before any tool that changes something, call `list_roblox_studios` and pass the `studio_id` whose place ID matches the place you mean. `.env` holds `MY_PLACE_ID`, `mise.toml` holds `TEAM_PLACE_ID`.
- Never edit scripts through Studio. Change the files in `src/` and let Rojo sync them. `multi_edit` is denied for this reason.
- In the Team place, other people are editing live. Only touch what the task needs, check nobody else is working on that object, and never delete or restructure a shared folder without asking.
- Never click or trigger Publish to Roblox.

## Getting new world work into a test place

The test place does not update by itself. When code needs newer map or UI, ask the person to: open the Team place, File > Save to File As, open that file, File > Publish to Roblox As, and pick their own test place. Then run `/fiveblox:start` again.

## Git

- The shared `fiveblox` plugin holds the workflow: `/fiveblox:start` begins a task, `/fiveblox:feature` sets up a new feature, `/fiveblox:ship` merges it, `/fiveblox:release` puts `main` into the Team place. If those commands are missing, the plugin isn't installed on this PC: run `claude plugin install fiveblox@fiveblox --scope local`, then ask the person to start a new session.
- One short-lived branch per task, `<github-login>/<task>`. Merge the same day when possible, since long branches are what cause conflicts.
- Commits are made as the person at this PC. Never change `user.name` or `user.email`.
- Before changing `.rogen.json` or moving top-level `src` folders, check what the generated `default.project.json` will stop mounting.

## Layout (rogen)

`src/` is routed by filename: `X.server.luau` goes to `ServerScriptService.server/...`, `X.client.luau` to `StarterPlayerScripts.client/...`, everything else to `ReplicatedStorage.shared/...`. Wally mounts `ReplicatedStorage.packages` and `ServerScriptService.packages`.

- `src/platform/`: generic utilities (Observers, RemoteWrapper, util).
- `src/core/`: game-wide code (Remotes, player data).
- `src/features/<name>/`: one folder per feature. Keeping work in separate feature folders is what lets people work at the same time.
- `tests/`: Jest specs, run in a real Roblox server on every pull request (`docs/CI.md`). Only the test build mounts them, at `ServerScriptService.tests`, with Jest at `ReplicatedStorage.DevPackages`.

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
- State lives in Charm atoms, one module per data group split into `actions` (immutable, `table.clone` down the path) and `selectors`. charm-sync replicates it, sending each player only their own data.
- Declare every remote in `core/Remotes.luau` through RemoteWrapper with a GreenTea schema. Server handlers still validate by hand: types, NaN and inf, the player's `Loaded` attribute.
- Timers and round phases use `workspace:GetServerTimeNow()`: store when they start and end, and let clients count down themselves.
- CollectionService tags for entities. Attributes for data, read and written through one small module per entity so attribute names are typed once.
- Settings modules stay minimal: only the few values worth tuning. Check Studio setup and config at load with `assert` and a message that says exactly what to fix.
- Avoid clutter such as per-folder `init.meta.json` files.

Meet the spec with as little maintenance burden as possible. Reuse and simplify, and raise it with a programmer on the team before adding anything that needs a lot of bespoke code.
