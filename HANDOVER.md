# Handover – GTA Pune FC Road v1.5

## Current checkpoint
- Base: v1.3 + v1.4 city expansion.
- New work: FC Road buildings, named shops and metro access stairs.
- Branch: main.
- Status: source committed; awaiting Godot 4.7.2 import and device test.

## Added in v1.5
- 3 double-storey buildings and 3 triple-storey buildings, distributed on both sides of FC Road.
- 2 commercial buildings.
- 4 FC Road shops: stationery, electronics, kirana and general store.
- Access staircases for Deccan Gymkhana and Chhatrapati Sambhaji Udyan metro stations.
- Continuous ramp collision under each staircase so the player can walk up; visible treads and collision-enabled landings.
- Building collision volumes. Metro stair geometry is kept east of the JM Road carriageway.

## Preserved
- Existing campus, FC Road/Tapri asset, city road blockout and landmarks.
- Player, camera, virtual joystick, Walk/Fly controls and mobile renderer.

## Download and test
1. Download the repository ZIP from GitHub.
2. Extract it and open the root-level project.godot in Godot 4.7.2.
3. Wait for the GLB import to finish, then run the project.
4. Check the buildings from Fly mode.
5. In Walk mode, test collisions around the buildings and walk up/down both metro stair ramps.
6. Confirm no stair geometry blocks the JM Road carriageway.

## Limitations
- Geometry and placement remain approximate low-poly blockouts.
- Godot runtime, Android export, on-device movement and FPS have not yet been verified.
