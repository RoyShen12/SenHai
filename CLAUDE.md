# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

SenHai (森海/猪猪杖) is a **Don't Starve Together** mod that adds a customizable weapon with RPG-like leveling mechanics. The mod is written in Lua and follows DST's modding API conventions.

- **Steam Workshop**: https://steamcommunity.com/sharedfiles/filedetails/?id=2663594675
- **DST API Version**: 10
- **Compatibility**: DST multiplayer only (requires all clients to have the mod)

## Architecture

### Entry Points
- `modinfo.lua` - Mod metadata, version, and configuration options (difficulty modes, feature toggles)
- `modmain.lua` - Main initialization: registers prefabs, modifies global TUNING values, sets up RPC handlers for client-server communication

### Core Scripts (`scripts/`)
- `prefabs/senhai.lua` - Main weapon prefab with all combat abilities, leveling system, auto-pickup, and periodic healing
- `numerical.lua` - Level-based stat calculations with difficulty modifiers. `GetPropertyWithLevel(level, modifier)` returns all weapon properties scaled by level
- `senhai-constants.lua` - Static data tables:
  - `WeaponExpTable` - Experience values for each item prefab (used when feeding items to weapon)
  - `PickUpForbidPrefabs/PickUpForbidPattern` - Auto-pickup blacklists
  - `PickPrefabs` - Auto-harvest whitelist (level 20+)
- `common-helper.lua` - Shared utility functions for combat effects (spike attacks, healing, slowing)

### Supporting Prefabs
- `prefabs/moonspider_spike_senhai.lua` - Ground spike projectile for AoE attack
- `prefabs/senhai_projectile.lua` - Ranged attack projectile

### Type Definitions
- `typedef.d.lua` - Lua type annotations for IDE support (EmmyLua format)

## Key Mechanics

### Weapon Leveling
Items can be right-clicked on the weapon to feed it experience. Experience values are defined in `senhai-constants.lua:WeaponExpTable`. The weapon's stats scale with level via `numerical.lua`.

### Combat Effects (in `prefabs/senhai.lua:onattack`)
1. Life steal based on damage dealt
2. Team healing ("Vampire's Embrace") - chance-based HoT to nearby allies
3. Target slowing
4. AoE "Storm" damage
5. Ground spike attack

### Client-Server Communication
RPC handlers in `modmain.lua`:
- `SwitchSummon` - Toggle summon feature (currently disabled in code)
- `SwitchHammerAndShovel` - Toggle tool actions (O key)
- `TpToFriend` - Teleport to another player holding the weapon (End key)

## Configuration Options

Defined in `modinfo.lua`:
- `enableKrampusSack` - Expand Krampus sack inventory
- `enablePick` - Enable auto-pickup/harvest features
- `mode` - Difficulty modifier (-0.4 to +0.99)

## Development Notes

- DST mods use Klei's Lua API. Global game objects include `TheWorld`, `TheNet`, `TheSim`, `ThePlayer`, `AllPlayers`
- Server-side logic checks `TheWorld.ismastersim` before executing
- Network variables use `net_*` types (e.g., `net_ushortint` for level synchronization)
- Assets are in `anim/` (animations) and `images/` (inventory icons)
