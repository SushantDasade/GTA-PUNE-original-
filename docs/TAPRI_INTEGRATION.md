# FC Road Tapri Integration - Test Build

- Added `Assets/FC_Road/FC_Road_Tapri.glb`.
- Instantiated the GLB from `scripts/main.gd` as part of startup.
- Placed it at approximately (12.0, 0.08, 139.2), on the FC Road south sidewalk area.
- Moved the player spawn to (12.0, 0.0, 145.0) so the tapri is visible immediately.
- The model is a visual test asset; no dedicated collision geometry has been added.
- Static review only: Godot 4.7.2 is not installed in the build environment, so import and Android runtime tests remain pending.
