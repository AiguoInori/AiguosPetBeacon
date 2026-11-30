# Aiguo's PetBeacon

A lightweight, movable single-orb indicator for Hunter pet happiness and leveling XP in World of Warcraft Classic.

## Features
- **Traffic-Light Happiness Orb:** Automatically shifts between Green (Happy -- 125% damage), Yellow (Content -- 100% damage), and a pulsing Red alert (Unhappy -- 75% damage).
- **Custom Pet XP Ring:** Displays a color- and opacity-adjustable progress ring while your pet is leveling, hiding automatically at max level.
- **Preview & Unhappy Alert:** Preview the beacon without an active pet, or optionally play a selectable standard WoW warning sound when happiness drops to unhappy.
- **Hover Tooltip:** Shows live happiness status, damage modifier, loyalty trend, exact Pet XP progress, and your pet's accepted food diet.
- **Edit Mode & Quick Menu:** Supports Blizzard Edit Mode or `Ctrl + Shift + Right-Click` on the beacon for instant scale, opacity, and click-through adjustments.
- **Custom Movable Options Window:** Open with `/apb` or the button in the AddOns settings category, then drag the title bar to move it.
- **Per-Character Persistence:** Saves position, scale, and behavior settings independently per character.

## Slash Commands
- `/apb` or `/petbeacon`  Open the Options menu
- `/apb unlock` / `/apb lock`  Toggle the movable drag overlay
- `/apb scale <0.5–3.0>` Set the beacon scale
- `/apb xp` Toggle the XP ring
- `/apb tooltip` Toggle the hover tooltip
- `/apb alert` Toggle the unhappy-pet sound alert
- `/apb opacity green <5–100>` / `/apb opacity yellow <10–100>` Set happiness opacity
- `/apb resetpos` Reset only the beacon position
- `/apb reset` Reset position and settings to defaults

Use the options panel to preview the beacon and customize the XP ring color and opacity.