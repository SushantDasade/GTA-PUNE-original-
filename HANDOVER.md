# Handover – GTA Pune FC Road v1.7

## Current checkpoint
- Base: v1.6 graphics foundation.
- Branch: v1.7-visual-upgrade.
- Target engine: Godot 4.7.2.
- The current road and map layout is preserved; no new roads are added.

## v1.7 changes
- Bal Gandharva rotated as a complete assembly to clear the JM Road corridor.
- Tapari serving side now faces FC Road; imported mesh collision is generated at runtime.
- Both metro stations have stair access on both sides, with ramp collision, treads, posts and sloped handrails outside the JM Road carriageway.
- Main Building rebuilt as a complete U-shaped stone building using the supplied SketchUp references.
- Amphitheatre detailing improved while retaining its closed roof.
- Noise-textured roads/paving/stone, fuller trees, south-side FC Road footpath and kerbs.
- Dummy traffic signals added at existing junctions.

## Test in Godot 4.7.2
1. Download the ZIP for branch v1.7-visual-upgrade.
2. Extract it and open the root-level project.godot.
3. Wait for imported assets and NoiseTexture2D resources to finish loading, then run the project.
4. Inspect Bal Gandharva from Fly mode and confirm JM Road is clear.
5. Confirm the tapari serving side faces FC Road.
6. Walk up and down both sides of both metro stations; verify the ramp collision and handrails.
7. Inspect the full Main Building and amphitheatre from multiple angles.
8. Walk along FC Road and check the new footpath and dummy signal poles.
9. Check performance on the Android device.

## Verification status
- Source updates are committed to this branch.
- Godot editor/runtime and Android device testing have not been run in this environment; the project still needs your import and play test.
