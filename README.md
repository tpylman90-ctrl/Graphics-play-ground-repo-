# Foundry graphics playground

The Android build opens behind the wheel of the Codex Helix on Foundry boulevard. Drive forward to cross the junction at z=348. Use the game's throttle, brake/reverse, steering, lift controls and camera switch. Tap Restart drive for the same start and heading. The view button toggles Corridor and Wide and shows how many resident visual groups that filter hides.

Both modes allow 180 m ahead. Corridor limits side and rear reach to 42 m. The filter uses the active camera and bounds of authored urban venue meshes, sidewalk batches, facade details and signs. Terrain, the craft, collision, base city structures and distant skyline use the game's own settings. Drive the same line a few times in each mode and compare the in-game frame diagnostics.

The Android workflow checks out NeonFoundry-Racing at b39093731f7c8a8f1dc473b07be613765f92f8ec, verifies and restores its asset archive, and applies the drive overlay. It retains that game's Compatibility renderer, vehicle physics, streamed city, and credits. To run locally, restore the pinned checkout with open-world/restore_assets.py, run python3 drive/prepare.py against its open-world directory, then import and run that directory in Godot 4.7.2. The root Godot project still runs the original synthetic benchmark.
