# Foundry graphics playground

The Android app opens on foot at the shared intersection of a two-by-two city square. Walk with the left thumb and drag the right half to look. Low View brings the camera down to inspect surfaces and planting. The square contains Dispatch Yard, Garden Arcade, Canal Market and Skyline Court, with four original game venue placements per block, stepped upper floors and 80 surrounding skyline buildings.

Ground surfaces use world-scale texture tiling. Asphalt and broom-finished concrete carry normal maps. Storefronts use their imported materials, scanned service props and signs. Each block has bark- and leaf-textured trees with planted understory, daylight panorama lighting and a directional sun with 42 m shadow reach.

The workflow restores the pinned Neon Foundry open-world assets, applies courtyard/prepare.py to that checkout and exports the existing Android package. Its artifact includes the APK, street and overhead PNGs and a pedestrian smoke-test log. For local inspection, run the courtyard preparation script on a freshly restored open-world checkout, import that directory in Godot 4.7.2 and launch its main scene.
