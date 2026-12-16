# GTA Pune – FC Road v1.6

A Godot 4.7.2 mobile prototype built around the Fergusson College campus and the surrounding FC Road city blockout.

## v1.6 graphics foundation
- Existing map, roads, building positions, landmarks, player spawn and controls remain unchanged.
- Refined sky and ambient lighting with filmic colour grading for a balanced GTA San Andreas + modern-realism look.
- Added gentle distance fog for depth without hiding nearby streets.
- Tuned directional sunlight and shadow bias for more consistent outdoor shading.
- Reworked tree canopies into lightweight overlapping leaf masses for fuller silhouettes.
- Preserved existing collision bodies and metro stair ramp collision.

## Open and test
1. Download the repository ZIP and extract it.
2. Open the extracted folder's **project.godot** file in Godot 4.7.2.
3. Wait for Godot to import the Tapri GLB, then press Play.
4. Compare the same locations with v1.5, especially trees, building shadows and distant skyline.
5. Check that Android performance remains smooth.

## Controls
- Left virtual joystick: move.
- Drag the right side of the screen: look around.
- MODE button: switch WALK / FLY.
- UP / DOWN: vertical movement in FLY mode.

## Testing status
Source changes have been committed through GitHub. Godot import/runtime and Android device performance have not been tested here. This is the first graphics pass; detailed road/building surface textures and asset upgrades should be added in measured stages after this build is tested.
