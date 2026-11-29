# Checks on every pull request

GitHub runs two jobs on each pull request (`.github/workflows/ci.yml`):

- **check:** selene, a Rojo build and the strict type check. Always on.
- **tests:** every `*.spec.luau` in `tests/`, run with Jest inside a real Roblox server through Open Cloud. It's skipped until this game's CI place is set up.

## Setting up the tests job (once per game, by a programmer)

The tests run in a CI place, never in the real game, so they can't touch live players or the Team place.

1. **The CI experience.** Use one experience for all FiveBlox games' CI places, named something like "FiveBlox CI". Create it once, private, and never publish it. It must not be one of the real games: places in the same experience share saved data.
2. **This game's CI place.** In Studio, open the CI experience, go to Asset Manager > Places, click Add New Place, and name it after this game. Copy its place ID and the experience's universe ID.
3. **The API key** (once for all games). On the Creator Dashboard, under Open Cloud > API Keys, create a key owned by the CI experience's owner. Add these two permissions, both limited to the CI experience:
   - `universe-places` with write, to save the test build.
   - `universe.place.luau-execution-session` with write, to run the tests.

   Only allow the IP addresses you need, or none, and set an expiry you'll remember to renew.
4. **GitHub.** In the fivebloxstudios organization settings, under Secrets and variables > Actions:
   - Add an organization secret `ROBLOX_API_KEY` holding the key (once for all games).
   - In this repository's Actions variables, add `ROBLOX_CI_UNIVERSE_ID` and `ROBLOX_CI_PLACE_ID`.

The next pull request runs the tests. A first run that fails while setting up Jest, before any spec runs, points at the setup, not your code. Its log says why.

## Running the tests locally

Put the same three values in your `.env`, which is never in git:

```
ROBLOX_API_KEY=...
ROBLOX_CI_UNIVERSE_ID=...
ROBLOX_CI_PLACE_ID=...
```

Then run `mise run test`.

## Writing tests

Specs go in `tests/`, in folders mirroring `src/` (`tests/features/shop/ShopPricing.spec.luau`). They require code from where it ends up in the game (`ReplicatedStorage.shared...`) and Jest from `ReplicatedStorage.DevPackages`. Copy the shape of `tests/platform/`.

Test plain modules: prices, rewards, cooldowns, validators. Scripts don't run in the test server and physics doesn't either, so gameplay that needs players stays a playtest. One run has 5 minutes, and Roblox allows 5 runs a minute across all games, which is plenty for pull requests.
