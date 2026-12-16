# GTA Pune – FC Road v1.5

A Godot 4.7.2 mobile prototype built around the Fergusson College campus and the surrounding FC Road city blockout.

## Open and test
1. Download the repository ZIP and extract it.
2. Open the extracted folder's **project.godot** file in Godot 4.7.2.
3. Wait for Godot to import the Tapri GLB, then press Play.
4. Use Fly mode first to inspect the layout, then Walk mode to test collisions and the metro stair ramps.

## Controls
- Left virtual joystick: move.
- Drag the right side of the screen: look around.
- MODE button: switch WALK / FLY.
- UP / DOWN: vertical movement in FLY mode.

## v1.5 FC Road additions
- Three double-storey buildings and three triple-storey buildings, placed on both sides of FC Road.
- Two three-storey commercial buildings.
- Four named shopfronts: stationery, electronics, kirana and general store.
- Stair access at both elevated metro stations.
- Metro stairs use a continuous walkable ramp collider, with visible stair treads and collision-enabled landings.
- Building bodies, metro platforms, steps/landings and existing city structures retain collision.

## Existing v1.3 + v1.4 city blockout
- FC Road, JM Road, SB Road and connecting road corridors.
- Cafe Goodluck, Kalakar Katta, Bal Gandharva Rang Mandir and two metro station blockouts.
- Campus buildings, library, canteen, hostels, parking, ground, garden and Kimaya pavilion.
- Existing player, virtual joystick, camera and Walk/Fly controls.

## Important testing note
This is a low-poly playable blockout, not a surveyed reconstruction. Source files have been updated through GitHub, but Godot import/runtime and Android device testing have **not** been performed here. Please test the ZIP in Godot 4.7.2 before treating this build as verified.
