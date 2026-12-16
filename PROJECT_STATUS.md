# Project status

- Project: GTA Pune – FC Road v1.8 realistic campus pass.
- Engine target: Godot 4.7.2; mobile renderer.
- Visual direction: hybrid realism, balanced for Android performance.
- Map: frozen. No roads, landmarks, shop locations, player spawn or control layout intentionally changed.
- Main Building: ornate front facade moved to the south/courtyard-facing side (+Z), based on the user's Fergusson College photograph; U-shaped footprint and primary collision volumes retained.
- Main Building uses a tileable weathered grey-brown stone masonry SVG texture, with procedural roughness and normal detail.
- Architecture details: segmented Gothic arches, three central entry bays, upper arched windows, circular stone windows, balcony rails, belt courses, stone materials and tiled roof planes.
- FC Road streetscape: fascia/name boards, awnings, sale placards, stock crates, dustbins and simple streetlights added along existing shop frontage/sidewalk.
- Surface detail: generated seamless noise albedo/roughness and subtle normal maps for stone, asphalt and paving; FC Road footpath has visible slab joints.
- Collision: primary building bodies and street props use static collision helpers; facade ornamentation remains visual detail.
- Pending: confirm exact second-gate position before placing the requested wada-pav cart; no second gate is currently defined in the source layout.
- Verification: source committed to this branch. Godot parse/import, runtime, collision and Android FPS tests are still pending.
