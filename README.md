# Aiguo's PetBeacon

A lightweight, movable single-orb indicator for Hunter pet happiness and leveling XP in World of Warcraft Classic.

## Features
- **Traffic-Light Happiness Orb:** Automatically shifts between Green (Happy — 125% damage), Yellow (Content — 100% damage), and a pulsing Red alert (Unhappy — 75% damage).
- **Clockwise Pet XP Ring:** Displays a radial blue progress ring around the beacon while your pet is leveling, hiding automatically at max level.
- **Hover Tooltip:** Shows live happiness status, damage modifier, loyalty trend, exact Pet XP progress, and your pet's accepted food diet.
- **Edit Mode & Quick Menu:** Supports Blizzard Edit Mode or `Ctrl + Shift + Right-Click` on the beacon for instant scale, opacity, and click-through adjustments.
- **Per-Character Persistence:** Saves position, scale, and behavior settings independently per character.

## Slash Commands
- `/apb` or `/petbeacon` — Open the Options menu
- `/apb unlock` / `/apb lock` — Toggle the movable drag overlay
- `/apb scale <0.5–3.0>` — Set the beacon scale
- `/apb reset` — Reset position and settings to defaults