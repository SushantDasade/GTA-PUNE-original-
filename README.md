# Fergusson College 3D Prototype v1.3 + v1.4

A lightweight, procedural Godot 4.7.x mobile prototype of the Fergusson College campus. This checkpoint expands the campus while preserving the existing explorer, virtual joystick, camera and Walk/Fly modes.

## Import and test
1. Extract the ZIP into a new folder.
2. Open `Fergusson_College_3D_v1/project.godot` in Godot 4.7.2.
3. Wait for import, then press Play.
4. Test the campus on foot and in Fly mode. Walk around each building and check road/path connections.

## Controls
- Left virtual joystick: move.
- Drag the right side of the screen: look around.
- MODE button: switch WALK / FLY.
- UP / DOWN: vertical movement in FLY mode.

## v1.3 + v1.4 campus additions
- Two departmental buildings behind the Main Building.
- Formal garden in front of the Main Building, with central flowerbed and benches.
- N. M. Wadia Amphitheatre with a closed dome roof.
- Jai Jerabai Wadia Library repositioned below the garden.
- College canteen between the library and the College Ground.
- Girls' Hostel and Boys' Hostel.
- Parking area between the two hostels.
- College Ground with simple field markings.
- Kimaya student hangout pavilion with four triangular canopy facets.
- More trees, benches, paths and connected internal campus roads.

## Performance approach
Buildings and landscaping use simple procedural meshes, shared-style materials, and primitive collision. No external high-resolution textures or heavy imported models are required. This is an initial low-poly blockout, not a surveyed architectural reconstruction.

## Road orientation
FC Road remains along the SOUTH/bottom edge of the top-down development layout. The external road blockout and the corrected Main Building orientation are preserved.

## Testing status
Source changes have been written and statically reviewed (L1-L2). Godot import, runtime, Android export and on-device performance have not been tested for v1.3 + v1.4. The previous v1.1.1 archive is preserved separately.


## City expansion v1.3 + v1.4
This combined development build expands the terrain and adds an approximate city road grid, JM Road, SB Road, Ghole Road connector, Agarkar connector, Deccan connector and a route toward Pune peth areas. It adds lightweight blockout landmarks for Cafe Goodluck, Kalakar Katta, Bal Gandharva Rang Mandir, Deccan Gymkhana Metro and Chhatrapati Sambhaji Udyan Metro, plus FC Road/JM Road shopfronts. Road and landmark placement is an approximate playable blockout, not a surveyed reconstruction.


## FC Road Tapri test integration
This build includes the Claude-created `Assets/FC_Road/FC_Road_Tapri.glb` and spawns the explorer beside it for immediate visual inspection. See `docs/TAPRI_INTEGRATION.md`. Godot runtime testing is still pending.
