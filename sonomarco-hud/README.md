# swnomarco-hud

A comprehensive HUD and manual transmission script for FiveM, featuring a clean UI and realistic vehicle mechanics.

## Features

- **Clean UI**: Custom HTML/CSS HUD replacing the default GTA interface.
- **Manual Transmission**: Complete manual gear system (can be toggled in config).
- **Realistic Mechanics**: 
  - Gear speed limits.
  - Engine stalling when starting in high gears.
  - Low speed stalling logic.
  - Engine damage from over-revving (Money Shift).
- **Customizable**: Extensive configuration options via `config.lua`.

## Installation

1. Download the resource and place it in your `resources` folder.
2. Add the following line to your `server.cfg`:
   ```cfg
   ensure sonomarco-hud
   ```

## Configuration

You can adjust settings in [config.lua](config.lua):

| Setting | Description |
| :--- | :--- |
| `Config.NascondiMinimappa` | Toggle minimap visibility. |
| `Config.NascondiHudGTA` | Toggle default GTA HUD visibility. |
| `Config.UsaMarceManuali` | Enable/Disable manual gear system. |
| `Config.SpegnimentoAutoInPartenza` | Enable engine stalling on launch. |
| `Config.DannoFuorigiriAttivo` | Enable engine damage on over-revving. |

*Check `config.lua` for gear speed limits and advanced tolerance settings.*

## Requirements

- [ESX Framework](https://github.com/esx-framework/esx_core) (`es_extended`)

## Support

Created by **sonomarco.** (Discord).
