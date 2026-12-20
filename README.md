# Safe Cheat Panel

A UI-based cheat panel accessible from the left sidebar in the map menu. Provides tools to edit player stats, inventory, research, blueprints, encyclopedia entries, faction relations and galaxy exploration state, to spawn and edit ships and stations, and to spawn or destroy objects - all through a clean, tab-based interface.

**Warning**: Spawning unusual objects (such as multiple Player HQs) can corrupt saves. Use responsibly.

## Important Notice

*Idea Author* made decision to leave the community and removed the original Cheat UI mod. Taking in account his decision to remove all his stuff from the Nexus Mods, I decided to do all my best to replace his part in the latest version of Cheat UI maintained by me and create a new mod called Safe Cheat Panel.

The new mod currently not contains the "development mode" features as I focused on the "safe" features first, but I plan to add them in the future.

Take in account: id of the mod and folder is changed to `safe_cheat_panel`.

## Features

- **Player Tab**: Set player money and add spacesuit upgrades and ammo.
- **Inventory Tab**: Edit player inventory wares across multiple categories, one by one or a whole category at once.
- **Research Tab**: Unlock or lock research individually, with full dependency handling.
- **Blueprints Tab**: Unlock blueprints individually, by subcategory, or all at once.
- **Encyclopedia Tab**: Reveal encyclopedia entries for races, factions and their licences, ships, station modules, weapons, equipment and wares - individually, by subcategory, or all at once.
- **Factions Tab**: Edit faction relations with the player and between non-player factions.
- **Galaxy/Sectors Tab**: Reveal sectors on the map at three levels of detail, or reveal all at once. Reveal every station, or clear the fog of war, in all known sectors.
- **Spawner Tab**: Spawn stations - from a construction plan, armed at a loadout preset, or as a pre-built installation - plus ships (loadout, crew skills, job assignment, cargo) and deployable objects. Player stations can be given a manager, a ship trader and a starting workforce - none of which the game assigns itself.
- **Editor**: The same tab edits existing objects. Right-click a player-owned ship or station to load it in, then set crew skills, re-equip it, change its cargo, fill empty control posts or set its workforce. In extended mode any ship's or station's cargo can be changed, and a ship's game job too.
- **Destroy Object Tab**: Destroy any destructible map object, selected via the right-click context menu, with a confirmation checkbox before the button arms.
- **Invincibility Tab**: Make ships and stations invincible via the right-click context menu, see and release them in one list, and a switch that keeps invincible whichever ship the player is piloting at the moment, and the spacesuit.
- **Right-click context menu**: Spawn station, fix station, spawn ships, spawn objects, edit ship, edit station, force station build completion (current and all faction stations), restock station and station build storage (current and all faction stations), fill station storage (current and all faction stations), teleport the piloted ship or the station the player stands on, teleport player, reveal all stations in sector, clear the fog of war in sector, destroy object, make invincible.
- **Two modes**: **Normal** (player-owned spawns only) and **Extended** (NPC-faction-owned spawns, additional faction options) - switchable via Extension Options.
- **Compatible with X4 8.00 and 9.00**.
- **Can work with SWI** - please use with the [kuertee UI Extensions and HUD for SW Interworlds adoption mod](https://www.nexusmods.com/x4foundations/mods/2134).

## Requirements

- **X4: Foundations**: Version **8.00HF3** or higher and **UI Extensions and HUD**: Version **v8.0.4.0** or higher by [kuertee](https://next.nexusmods.com/profile/kuertee?gameId=2659):
  - Available on Nexus Mods: [UI Extensions and HUD](https://www.nexusmods.com/x4foundations/mods/552)
- **X4: Foundations**: Version **9.00 beta 3** or higher and **UI Extensions and HUD**: Version **v9.0.0.0.3** or higher by [kuertee](https://next.nexusmods.com/profile/kuertee?gameId=2659).
- **Mod Support APIs**: Version 1.95 or higher by [SirNukes](https://next.nexusmods.com/profile/sirnukes?gameId=2659):
  - Available on Nexus Mods: [Mod Support APIs](https://www.nexusmods.com/x4foundations/mods/503)
- **Options Helper**: Version 1.00 or higher by [Chem O`Dun](https://next.nexusmods.com/profile/ChemODun/mods?gameId=2659):
  - Available on Nexus Mods: [Options Helper](https://www.nexusmods.com/x4foundations/mods/2089)
- **Print Extension List** by [Chem O`Dun](https://next.nexusmods.com/profile/ChemODun/mods?gameId=2659), version **1.01** or higher. Writes the game version and enabled extensions to the debug log at startup, so any log sent with a bug report identifies the setup:
  - Available on Nexus Mods: [Print Extension List](https://www.nexusmods.com/x4foundations/mods/2191)
- **Lua Log API** by [Chem O`Dun](https://next.nexusmods.com/profile/ChemODun/mods?gameId=2659), version **1.01** or higher. Writes the panel's log messages:
  - Available on Nexus Mods: [Lua Log API](https://www.nexusmods.com/x4foundations/mods/2473)
- **Extra UI API** (optional) by [Chem O`Dun](https://next.nexusmods.com/profile/ChemODun/mods?gameId=2659), version **1.06** or higher, for the right-click **Teleport to Pilot Seat** and the game's own jobs in the **Ship Spawner** and in edit mode. An older version installed keeps the whole panel from loading:
  - Available on Nexus Mods: [Extra UI API](https://www.nexusmods.com/x4foundations/mods/2602)

## Installation

- **Nexus Mods**: [Safe Cheat Panel](https://www.nexusmods.com/x4foundations/mods/1971)

## Save state

**No** (removing the extension does not break saves).

## Usage

Open the map and click the **Safe Cheat Panel** icon in the left sidebar to open the panel.

### Player Tab

- Set player money (0 - 1 quadrillion).
- Add spacesuit upgrades.
- Add spacesuit ammo (0 - 10,000).

![Player Money and Spacesuit Upgrades](docs/images/player_money_and_spacesuit_upgrades.png)

### Inventory Tab

Edit player inventory wares. Items are grouped by category - select a category from the dropdown to view and edit amounts (0 - 10,000).

The **All items in this category** row on top raises every item in the category to a chosen amount at once - for example, every paint modification to 1. Items you already hold more of are left as they are. Its button shows the lowest amount in the category.

Categories: Inventory, Modification Parts, Seminars, Curiosities, Luxury Items, and Mission-Only Items.

![Inventory](docs/images/inventory.png)
![Modification Parts](docs/images/modification_parts.png)
![Seminars](docs/images/seminars.png)

### Research Tab

Shows all available research, more or less hierarchically. Research can be unlocked or locked individually with full dependency handling:

- Unlocking a research item unlocks all of its prerequisites automatically.
- Locking a research item locks all research that depends on it.
- An **Unlock All** button is available at the top of the tab.

![Research Tab](docs/images/research_tab.png)

### Blueprints Tab

Browse and unlock blueprints by category and subcategory, or unlock all at once. Individual items can be unlocked within any subcategory. There is no option to lock back blueprints once unlocked.

![Blueprints](docs/images/blueprints_start.png)
![Blueprints - All Partly Expanded](docs/images/blueprints_all_partly_expanded.png)
![Blueprints - Modules](docs/images/blueprints_modules_all.png)

### Encyclopedia Tab

Reveal encyclopedia entries the same way the Blueprints tab unlocks blueprints: pick a category and a subcategory, then reveal all of the current scope or any single entry. An entry that is already known shows as "Revealed" instead of a button. There is no option to hide an entry again once revealed.

![Encyclopedia Tab](docs/images/encyclopedia.png)

The categories, and their order, follow the in-game encyclopedia itself:

- **Races** - every playable and non-playable race.
- **Factions** - every faction, plus the licences each one issues.
- **Ships** - by size class, drones included.
- **Station Modules** - production, build, storage, habitation, welfare, defence, dock, processing, venture and other modules.
- **Military** - weapons, missile launchers, turrets, missile turrets, missiles, mines and bombs.
- **Equipment** - engines, thrusters, shield generators, satellites, navigation beacons, resource probes, laser towers, software and paint modifications.
- **Wares** - trade wares and inventory items.

Revealing a faction adds its encyclopedia article only. It does not count as having met that faction, so it does not make the faction appear in the Factions tab, which still waits until you discover it in-game.

Unlike the game's own "Reveal encyclopedia" developer cheat, this reveals nothing but encyclopedia entries: the map and the research tree are left alone.

### Factions Tab

- Edit faction relations with the player (-30 to +30, mapped to actual internal values).
- Edit relations between non-player factions (available in extended mode).
- Factions become available as they are discovered in-game.
- Locked relations are shown as read-only.

![Factions and Relations](docs/images/factions_and_relations.png)
![Non-Player Factions](docs/images/factions_and_relations_non_player.png)

### Galaxy/Sectors Tab

Reveal sectors on the map at three levels of detail:

- **Level 1**: Reveal sector position only.
- **Level 2**: Reveal the path to the sector from the player (or from the nearest known sector if the target is not directly reachable).
- **Level 3**: Reveal all gates and super highways within the sector.

A **Reveal All** button reveals every sector at all levels at once.

Two more buttons work on every known sector - reveal the sectors first to include the others:

- **Stations - Reveal All**: reveals all stations, with their names and positions.
- **Fog of War - Clear All**: clears the map's fog of war. Reveals the space only, not the objects in it.

The right-click menu on the map does the same for a single sector (**Reveal Stations in Sector**, **Clear Fog of War in Sector**).

![Sectors](docs/images/sectors.png)

### Spawner Tab

#### Ship Spawner

- Select a ship to spawn. In extended mode each ship shows the factions that build it.
- Select a loadout (game defaults: Low/Medium/High, or player-defined loadouts). Ships that come with their own fixed loadout - the ones whose equipment is never sold - offer that **Default** instead of the three presets, exactly as the game's own ship configuration screen does. If such a loadout leaves slots free, a second entry, **Default (Max)**, is offered alongside it: the same equipment, taken out to every slot the hull has. Nothing the ship was not meant to carry is ever fitted.
  - ![Loadout Selection](docs/images/loadout_selection.png)
  - ![Loadout Result](docs/images/loadout_result.png)
  - ![Loadout Result. Part 2](docs/images/loadout_result_part_2.png)

- Select the owning faction (player only in normal mode; any faction in extended mode).
- Select the crew race (all races available; Kha'ak, Xenon and Drones are not recommended).
  - ![Crew Race Selection](docs/images/crew_race_selection.png)
  - ![Crew Result](docs/images/crew_result.png)

- For non-player-owned ships, optionally assign a job:
  - With **Extra UI API** installed (optional), the list starts with the game's own jobs the ship fits for the chosen faction; jobs the game is not running at the moment are left out. A spawned ship becomes a ship of the picked job: the game counts it among the job's ships and gives it the job's orders, and it keeps the loadout, crew and cargo chosen here. A job's mouseover shows how many ships it has, its quota and maximum, and its wing.
  - **Only jobs below their quota** lists only the jobs with fewer ships than the game keeps of them.
  - A commander job can spawn its whole wing with each ship; a job with several basket wares can be limited to one ware; a station trader or miner works for a station of its owner picked below; a static defence ship is spawned in a sector of its owner picked below (at the spot you click when you click inside that sector). Both lists hold only the stations and sectors you know.
  - Below the line follow the basic jobs (Trade, Mine, Salvage, Build, or Fight), which only give the ship a default order; only those that fit the selected ship are offered, with the best match pre-selected. Without **Extra UI API** the list holds only these, and the quota switch is not shown.
  - ![Job Selection](docs/images/job_selection.png)
  - ![Job With Its Wing](docs/images/job_wing.png)
  - ![Station Trader Job](docs/images/job_station_trader.png)
  - ![Static Defence Job](docs/images/job_sector.png)
  - ![Job Selection Without Extra UI API](docs/images/job_selection_no_eua.png)
- Set how big the crew is and how it is made up, with two sliders: the crew as a percentage of the ship's crew capacity (the pilot is not counted), and how much of that crew are marines rather than service crew. Both start at a full crew split down the middle, and they override whatever the loadout would have crewed.
  - ![Crew Size and Composition](docs/images/crew_size_and_composition.png)
- Optionally set Pilot/Captain, Marines and Service Crew skill levels via 1-5 star sliders. Left off, the crew keeps the loadout preset's randomised range.
  - ![Pilot and Crew Skills](docs/images/crew_skills.png)
- Optionally load cargo: pick wares from **Add new ware** - only those the ship's hold can carry - and set each amount with its slider. A new ware starts with all the space still free; the free space of the hold is shown below the list. Every spawned ship gets the same cargo.
  - ![Ship Cargo](docs/images/ship_cargo.png)

- Set the number of ships per row (up to 10) and the number of rows (up to 10).

Ships spawned for any faction other than the player carry the game's own loot for their faction, size and role, so destroying them drops wares, mod parts and ammo as the game's own ships do.

#### Station Spawner

- Select a construction plan - your own, or one of the game's pre-defined plans. In extended mode, pre-defined plans and installations are also listed with their id, so entries sharing a name stay apart.
- For a pre-defined plan, choose its loadout: **Empty**, **Low**, **Medium** or **High Preset**, as in the station editor. A station of yours is armed with the equipment of the plan's faction, an Argon shipyard with Argon turrets and shields. Your own plans keep the loadout saved with them.
- A pre-defined plan spawns as the station type the game gives it: a Xenon defence plan becomes a Xenon Defence Platform, a Xenon shipyard or wharf plan a Xenon shipyard, a trade station plan its race's trading station.
- Or pick **Pre-built Installations** instead of a plan (available in extended mode) - Kha'ak installations, the fixed Xenon and pirate stations and the like, listed from the game itself.
- An installation is real and armed, but does not join its owner's defence logic, so it will not breed fleets.
- Select the owning faction (player only in normal mode; any faction in extended mode).
- For a player-owned station, optionally assign a manager and a ship trader - the game gives neither on its own. The trader option appears only when the plan includes a build module; an installation is offered neither.
- Optionally set crew skill levels via 1-5 star sliders. Defence Officer and Engineer are always listed; Manager and Ship Trader only if you asked for them.
- Optionally set the workforce, as a percentage of habitation capacity - a player station otherwise starts with none. Needs a plan with habitation modules; every race fills proportionally.

![Station Spawner](docs/images/station_spawner.png)

#### Object Spawner

- Select a deployable object to spawn.
- Set the number per row (up to 10), number of rows (up to 10), and spacing between objects (up to 100 km).
- Set the number of layers (up to 10), stacked vertically with the same spacing and centred on the clicked plane, and a height offset (up to 50 km above or below it) for the whole block, for example a 3D minefield.

![Object Spawner](docs/images/object_spawner.png)

#### Editing an Existing Ship or Station

Right-click a player-owned ship or station while the Spawner tab is open and choose **Edit Ship** or **Edit Station**. The tab switches to edit mode and loads its current configuration. Spawning is unavailable until it is released; right-clicking another object switches to it. In extended mode **Edit Ship** also takes another faction's ship, for its cargo and its game job, and **Edit Station** another faction's station, for its cargo.

For a ship:

![Editing a Ship Menu Command](docs/images/editing_a_ship_menu_command.png)
![Editing a Ship](docs/images/editing_a_ship.png)

- The ship itself is shown but cannot be changed.
- The loadout dropdown shows what the ship matches: a named loadout exactly, a fully-filled ship as **High**, anything else as **Custom**. Low and Medium are never claimed - the game varies them too much to tell apart. A ship with its own fixed loadout is matched against that **Default**, or against **Default (Max)** when every slot is filled with the default's own equipment, and is **Custom** otherwise.
- Picking a different loadout re-equips the ship on apply. Leaving it alone never touches its equipment.
- The crew race is shown for information only, or **Mixed** when they differ.
- The same two crew sliders as on a spawn, but starting on what the ship actually has, so an untouched slider changes nothing. Raising the crew hires; lowering it dismisses the weakest first. Moving the marine share re-assigns crew already on board before anybody is dismissed.
- Set Pilot/Captain, Marines and Service Crew skill levels via 1-5 star sliders; each label shows the current average.
- The cargo: a slider for each ware on board, and **Add new ware** for more. On apply every ware is set to exactly its amount; 0 removes it.

For another faction's ship (extended mode):

- The cargo, as for a player-owned ship.
- With **Extra UI API** installed (optional): **Current job** names the game job the ship works for, or **None**.
- **Assign Job** moves the ship to another game job of its owner, picked as on a spawn: the quota switch, the wing, the ware and the station. On apply the game counts it among that job's ships and gives it the job's orders; the ship keeps its loadout, crew and cargo, and stays where it is. Its current job is not offered, and static defence jobs only while the ship is in a sector of its owner.

![Current Job of a Ship](docs/images/editing_a_ship_current_job.png)
![Editing a Ship's Job](docs/images/editing_a_ship_job.png)

For a station:

![Editing a Station Menu Command](docs/images/editing_a_station_menu_command.png)
![Editing a Station](docs/images/editing_a_station.png)

- The construction plan is identified against your saved and in-game plans, or shown as **Unknown**; a pre-built installation is named as one. It cannot be changed.
- A missing manager or ship trader can be added; the trader needs a station with a dock that can equip ships.
- Set Manager, Ship Trader, Defence Officer and Engineer skill levels via 1-5 star sliders. A post that is neither filled nor being added gets no slider.
- The Ship Trader has no skill relevance of its own, so its rating is the plain average of its five skills, and setting it writes all five.
- The workforce can be set as on a spawn. The slider starts on the station's current fill, so an untouched slider changes nothing; a lower value sends workers away.
- The cargo: a slider for each ware in storage, and **Add new ware** for the station's own resources, products and trade wares its storage can hold. On apply every ware is set to exactly its amount; 0 removes it.

For another faction's station (extended mode):

- The cargo, as for a player-owned station.

![Editing Another Faction's Station](docs/images/editing_a_foreign_station.png)

In both cases:

- By default only the skills relevant to the role or post are set exactly; the rest are scaled proportionally to their current values.
- An optional checkbox sets **every** skill to the chosen level instead.
- **Cancel** releases the object and drops pending changes, with return to the usual Spawner tab; **Reset** reverts them but keeps it loaded; **Apply** commits.

### Destroy Object Tab

- The target object can only be set via the **Destroy Object** right-click context menu action, which is only offered while this tab is open.
- Shows the selected object's name, ID code, and sector.
- A confirmation checkbox must be ticked before the **Destroy** button becomes active.
- The player's own currently-piloted ship, gates, highway entry/exit gates, and super highways cannot be targeted.
- The object is removed instantly, without an explosion.

![Destroy Object](docs/images/object_destroy.png)

### Invincibility Tab

- **Invincible Ship**: a switch that follows the player, not a chosen ship. While it is on, whichever ship the player is piloting (seated at its helm) and the player's spacesuit take no hull damage.
  - Switched on, it protects the ship whose pilot seat the player sits in at that moment. Switched on anywhere else (walking a station or a ship's bridge), it protects nothing until the player takes a pilot seat or flies out in the spacesuit.
  - A ship loses the protection as soon as the player leaves its pilot seat, even to walk its own bridge, and gets it back when the player sits down again. The next ship the player pilots is protected instead.
  - To keep a ship protected while an NPC pilot flies it, or nobody does, use the right-click **Make Invincible** instead.
  - Right-click **Remove Invincibility** on the protected ship turns the switch off.
- **Invincible Objects**: every ship and station made invincible via the right-click **Make Invincible** action, which is only offered while this tab is open. Shows the name, ID code and sector of each. **Remove** releases the object; a list of more than 180 objects shows no **Remove** buttons. Right-clicking a row opens the object's context menu, as in the map's object list, with **Remove Invincibility** among its actions. The ship protected only by **Invincible Ship** is not listed.

![Invincibility](docs/images/invincibility.png)
![Invincibility Context Menu](docs/images/invincibility_context_menu.png)

### Right-click Context Menu on Map

Right-clicking on the map gives access to the following actions, depending on the current panel mode and active tab:

- **Spawn Station**: Spawns a station at the clicked position using the current Spawner tab settings.
- **Fix Station**: Appears only on stations that are missing control entities (defence officer or engineer). Initialises the station correctly.
- **Reveal Stations in Sector**: Reveals all stations in the sector of the clicked position on the map, including their names and positions.
- **Clear Fog of War in Sector**: Clears the map's fog of war over the whole sector of the clicked position. Reveals the space only, not the objects in it - combine it with **Reveal Stations in Sector** for those.
- **Spawn Ships**: Spawns ships at the clicked position using the current Spawner tab settings.
- **Spawn Objects**: Spawns deployable objects at the clicked position using the current Spawner tab settings.
- **Force Build Completion: Current Station**: Instantly completes the construction of a station that is currently building, by finishing all build tasks and spawning all missing modules and sub-entities. Appears only on stations that are currently under construction. *In* **extended** *mode available for non-player faction stations*.
- **Force Build Completion: All Faction Stations**: Instantly completes the construction of all stations belonging to the same faction, by finishing all build tasks and spawning all missing modules and sub-entities. Appears only on stations that are currently under construction. *Only available in* **extended** *mode, as for player as for non-player faction stations*.
- **Restock: Current Station**: Instantly restocks the current station's resources and buyable trade wares up to their buy limits, the amount the station would buy itself, plus the wares it still needs to build its drones and at least what queued ship builds at a wharf or shipyard still miss. Works from the station's own storage numbers, so it also works when the station posts no buy offers. Takes into account incoming ware reservations and the free storage space, universal storage modules (added by some mods) included. *In* **extended** *mode available for non-player faction stations*.
- **Restock: All Faction Stations**: The same restock for all stations belonging to the same faction. *Only available in* **extended** *mode, as for player as for non-player faction stations*.
- **Fill Storage: Current Station**: Instantly fills the current station's resources, intermediate wares and buyable trade wares up to their storage targets (the full bars in the Logical Station Overview), ignoring buy limits, plus the same drone and ship-build wares as **Restock**. Takes into account incoming ware reservations and the free storage space, universal storage modules (added by some mods) included. *In* **extended** *mode available for non-player faction stations*.
- **Fill Storage: All Faction Stations**: The same fill for all stations belonging to the same faction. *Only available in* **extended** *mode, as for player as for non-player faction stations*.
- **Restock: Current Build Storage**: Instantly restocks the current station's build storage with all required resources. Appears only on stations that are currently under construction. Takes into account the trade offers and ware reservation. *In* **extended** *mode available for non-player faction stations*.
- **Restock: All Faction Build Storages**: Instantly restocks all stations belonging to the same faction with all required resources in their build storages. Appears only on stations that are currently under construction. Takes into account the trade offers and ware reservation. *Only available in* **extended** *mode, as for player as for non-player faction stations*.
- **Teleport Here**: Teleports the player's currently piloted ship to the clicked position. When the player is not piloting but standing on a station, teleports that station with the player aboard: a player-owned station in normal mode, any station in extended mode.
- **Teleport To**: Teleports the player character to the clicked object or position.
- **Teleport to Pilot Seat**: Puts the player at the helm of the clicked player-owned ship, from anywhere; a pilot on the post leaves it and returns once the player gets up. Only with **Extra UI API** installed.
- **Destroy Object**: Sets the clicked object as the target on the Destroy Object tab. Only offered while that tab is open. The player's own currently-piloted ship, gates, highway entry/exit gates, and super highways cannot be targeted.
- **Edit Ship**: Loads the clicked ship into the Spawner tab for editing. Only offered while that tab is open, and only for player-owned ships; *in* **extended** *mode any ship, for its cargo and game job*. Stays available while another object is loaded, so you can switch targets directly.
- **Edit Station**: Loads the clicked station into the Spawner tab for editing. Only offered while that tab is open, and only for player-owned stations; *in* **extended** *mode any station, for its cargo*. Stays available while another object is loaded.
- **Make Invincible** / **Remove Invincibility**: Switches full invincibility on or off for the clicked ship or station: no hull damage to the object, a ship's engines, shields and turrets, or a station's modules, turrets and shields; shield strength still drops and recharges. Modules and equipment added later are covered too. Only offered while the Invincibility tab is open. Player-owned ships and stations; *in* **extended** *mode any ship or station*.

### Extension Options

An options menu is available via **Options Menu > Extension options > Safe Cheat Panel**.

![Extension Options](docs/images/extension_options.png)

There you can switch between **Normal** and **Extended** modes, which determines the availability of certain features as described in the features section. You can also enable or disable debug logging.

Debug logging can be enabled to write detailed information about the mod's operations to the X4 log file, which is useful for troubleshooting.

## Videos

- [Galaxy/Sectors Tab Demo](https://www.youtube.com/watch?v=VUtxeSGaLhc)
- [Teleport to Pilot Seat Demo, with the Extra UI API](https://www.youtube.com/watch?v=2qakblzPhv4)

## Credits

- **Author**: Chem O`Dun, on [Nexus Mods](https://next.nexusmods.com/profile/ChemODun/mods?gameId=2659) and [Steam Workshop](https://steamcommunity.com/id/chemodun/myworkshopfiles/?appid=392160)
- *"X4: Foundations"* is a trademark of [Egosoft](https://www.egosoft.com).

## Acknowledgements

- [EGOSOFT](https://www.egosoft.com) - for the X series.
- [kuertee](https://next.nexusmods.com/profile/kuertee?gameId=2659) - for the `UI Extensions and HUD` that makes this extension possible.
- [SirNukes](https://next.nexusmods.com/profile/sirnukes?gameId=2659) - for the `Mod Support APIs` that power the UI hooks and options menu.

## Changelog

### [8.00.50] - 2026-12-20

- **Added**
  - Station editing: **Cargo**, set ware by ware for the station's own wares; in extended mode for any faction's station.
- **Fixed**
  - Station Spawner: a station of yours from a pre-defined plan gets the plan faction's turrets and shields, not a random mix of every race's.

### [8.00.49] - 2026-12-16

- **Fixed**
  - **Research** tab: a research no longer looks like it depends on an unrelated one listed above it.
  - Objects Spawner: a spawned **Laser Tower** has its pilot and its order again, so it fires at enemies.
  - Spawner: the faction and crew race lists follow a renamed player faction, a changed logo and newly known races at once.
  - Station Spawner: a player plan saved, changed or deleted during the session shows at once.
  - Ship Spawner: the station and sector picks of a job follow newly discovered ones at once.

### [8.00.48] - 2026-12-14

- **Added**
  - Ship Spawner: the game's own **jobs** for ships of other factions, with wing, ware, station and sector picks (needs the optional Extra UI API).
  - Ship Spawner: **Only jobs below their quota** switch.
  - Edit mode, extended: another faction's ship shows its current game job and can be moved to another one (needs the optional Extra UI API).
  - Ship Spawner, extended mode: the factions that build each ship.
  - Spawner tab: the title shows **(Extended)** while extended mode is in effect.
- **Changed**
  - Pre-built installations are collected about five times faster.
  - **Invincible Ship**: the tooltip explains that the protection follows the pilot seat.
  - **Extra UI API** (optional) is required at version 1.06 or higher.
  - Job station and sector picks list only the stations and sectors you know.
  - **Disable**, **Destroy** and **Lock** button texts are light red, readable on a highlighted button.
- **Fixed**
  - After a load the game could run at a fraction of its frame rate until it was restarted: the pre-built installations were collected too early in the load.
  - A failed **Teleport to Pilot Seat** raised a script error.

### [8.00.47] - 2026-11-25

- **Added**
  - Galaxy/Sectors tab: **Stations - Reveal All** and **Fog of War - Clear All**, for every known sector.
- **Changed**
  - Log messages go through the **Lua Log API**, now a required mod.
- **Fixed**
  - Right-click **Restock** and **Fill Storage** ignored universal storage modules (added by some mods).
  - Ships spawned for other factions dropped no loot when destroyed.

### [8.00.46] - 2026-11-15

- **Added**
  - Right-click **Teleport to Pilot Seat** for player-owned ships, with the optional **Extra UI API**.
  - Objects Spawner: **Number of layers** and **Height offset**, for blocks of objects in 3D.

### [8.00.45] - 2026-11-13

- **Added**
  - **Invincibility** tab: right-click **Make Invincible** for ships and stations, the list of invincible objects, and **Invincible Ship** for the piloted ship and the spacesuit.
  - Station Spawner: **Select Loadout** for pre-defined plans, from Empty to High Preset.
  - Ship Spawner and ship editing: **Cargo**, set ware by ware; in extended mode for any faction's ship.
- **Fixed**
  - Removing a research or revealing a sector while the map was closed left the map's info panel unable to refresh.
  - Right-click actions for **All Faction Stations** did nothing.
  - Right-click **Restock: All Faction Build Storages** and **Force Build Completion: All Faction Stations** skipped new construction sites.
  - Spawned laser towers waited for a captain and never fired.
  - Right-click **Restock** and **Fill Storage** left out the wares for station drones and for queued ship builds.
  - Stations from pre-defined plans spawned unarmed and as factories, even Xenon defence platforms and shipyards.
  - Two spawns or edits within half a second could give crew skills or workforce to the wrong object.
  - Editing a ship always showed its crew race as Unknown.

### [8.00.44] - 2026-10-04

- **Added**
  - Right-click **Fill Storage** for the current station and all faction stations.
  - Right-click **Teleport Here** also moves the station the player stands on.
  - Right-click **Clear Fog of War in Sector**.
  - Inventory tab: raise a whole category to one amount at once.
- **Fixed**
  - Sector Reveal tab: the sector list could stay empty.
  - **Restock** did nothing when the station had no buy offers (some ship-building mods, universal mode).

### [8.00.43] - 2026-09-14

- **Added**
  - New **Encyclopedia** tab: reveal encyclopedia entries for races, factions and their licences, ships, station modules, weapons, equipment and wares - one entry at a time, a whole subcategory, or everything at once. The map and the research tree are left alone.
  - Spawner tab: **Pre-built Installations** as a third station type, in extended mode - Kha'ak installations, the fixed Xenon and pirate stations and the like, listed from the game itself.

### [8.00.42] - 2026-08-27

- **Fixed**
  - For specific ships with default loadouts, the loadout dropdown now correctly shows **Default** and, where it applies, **Default (Max)**, instead of Low/Medium/High. Should resolve the issue with some VRO ships. Already spawned ships can be edited to fix their loadout.

### [8.00.41] - 2026-08-26

- **Added**
  - Spawner tab **Edit Mode**: right-click a player-owned ship or station to load it in, then set crew skills, re-equip a ship, fill a station's empty control posts or change its workforce.
  - Edit mode identifies the loadout or construction plan an object was built from.
  - Crew size and composition sliders for ships, on a spawn and in edit mode: how full the crew is, and how much of it are marines rather than service crew.
  - Crew skill levels can be set exactly on a spawn, not just left to the loadout preset.
  - Player stations can be spawned with a manager, and wharfs, shipyards and equipment docks with a ship trader.
  - Station workforce can be set as a percentage of habitation capacity, on a spawn and in edit mode.
  - Multiple translations added.
- **Changed**
  - The Promote Crew tab is gone - its functions moved to the Spawner tab's edit mode.
  - The Spawner tab has its own icon.
- **Fixed**
  - "Set all skills to the selected level" counts as a change on its own now, so Reset and Apply react to it.

### [8.00.38] - 2026-08-04

- **Fixed**
  - Ships spawned with a Low/Medium/High loadout were missing equipment they should have had: empty gun slots or engine, most shield slots on large ships. I.e. Sapporo spawn is fixed now!
- **Added**
  - Station Spawner: player-developed construction plans can now be spawned for any faction, not just for the player.
  - Ship Spawner: optional job assignment (Trade, Mine, Salvage, Build, Fight) for non-player-owned spawns, limited to jobs that fit the selected ship and pre-selected to the best match.
- **Changed**
  - Now requires the `Print Extension List` mod for debugging purposes.

### [8.00.37] - 2026-07-18

- **Added**
  - Destroy Object tab: destroy any destructible map object.
  - Promote Crew tab: set a player ship's Pilot/Captain, Marines, and Service Crew skill levels via 1-5 star sliders.

### [8.00.36] - 2026-07-09

- **Fixed**
  - `insertLuaAction` crashing (and breaking the whole map interact menu) when another mod registered its own custom Lua action via kuertee's shared callback, since SCP dereferenced its action data without checking it belonged to SCP.
  - `rowgroup:addRow() Disconnected row group detected` errors on the Player tab (spacesuit upgrades list) caused by mixing grouped and ungrouped rows in the same list.

### [8.00.35] - 2026-06-09

- **Added**
  - Context Menu Option to force build completion of all faction stations.
  - Context Menu Option to restock station and station build storage (current and all faction stations).

### [8.00.34] - 2026-06-04

- **Fixed**
  - Context menu disappearing in some cases (legacy issue).

### [8.00.33] - 2026-06-03

- **Added**
  - Context Menu Option to force build completion of Stations.

### [8.00.32] - 2026-06-02

- **Added**
  - Context Menu Option to reveal all Stations in a Sector

### [8.00.31] - 2026-06-01

- **Added**
  - Initial public version.
