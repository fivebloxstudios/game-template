# Feature notes

One file per feature, named after its folder in `src/features/` (`shop.md` for `src/features/shop/`). Separate files mean people working on different features never conflict over them. `/fiveblox:feature` writes the spec. Keep the other sections short. In this shape:

```markdown
# Shop

What it does for the player, in one or two sentences.

## Spec
What was agreed before building, one short list per area that applies: player experience, rules and numbers,
UI (screens and states), sound, effects, animation, builds (with the names and tags code uses), multiplayer,
money and saved data, edge cases.

## How it works
The modules, remotes, tags and attributes involved, and which other features it talks to.

## Decisions
- What was chosen and why, so nobody undoes it by accident.

## Open
- Known bugs and unfinished parts.
```
