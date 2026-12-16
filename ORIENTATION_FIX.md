# v1.1.1 Main Building orientation fix

FC Road remains at the bottom (south) of the top-down layout. The Main Building is rotated 180 degrees around its own centre so its principal entrance faces inward toward the campus. Only nodes created by `_build_main_building()` are grouped under an orientation pivot; roads, other campus structures, player controls, and the rest of the environment are not rotated.

Please test the entrance direction in the running scene. If the reference map indicates a different front-facing direction, adjust the pivot rotation rather than rotating the whole campus.
