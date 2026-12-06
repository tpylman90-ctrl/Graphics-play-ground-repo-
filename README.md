# Graphics playground

A standalone Godot Mobile/Vulkan benchmark for the Neon Foundry open-world graphics experiments. The first scene drives 270 m through a dusk intersection at 24 m/s. Buildings share a facade shader, and a low sun casts shadows near the camera.

## Directional visibility (default phone test)

Wide and Corridor both look 180 m forward. Wide also allows 180 m laterally. Corridor narrows lateral reach to 42 m with an elliptical cutoff aligned to the camera. Buildings near the edge use footprint overlap. Road markings and pavement stay continuous. Both passes preload the same geometry, update visibility every 2 m, use the same shadow settings and drive the same route. The overlay keeps the latest result for both profiles. Compare after several laps.

## Original streaming comparison (launch with `-- --streaming`)

Open project.godot in Godot 4.7.2, or select the default visibility comparison on Android by installing Intersection-Lab.apk from the Intersection benchmark workflow artifact. The drive runs automatically. Each cycle uses identical buildings, lighting, camera path and target frame rate. Resident builds the entire street before timing. Whole block activates eligible rows of eight building slots together. Sliced activates up to one eligible slot per frame. Buildings stay resident through the end of each pass. This isolates scene creation and activation. It does not simulate disk IO, texture uploads or eviction.

After each pass the overlay shows the previous mode, 99th-percentile and worst frame intervals, and the number over 25 ms. Measurements use elapsed time between process callbacks, including engine waits. They do not measure GPU time or actual display presentation. A 60 Hz frame is 16.67 ms. Keep the same screen refresh and device settings for comparison. Let the benchmark loop and compare at least three warmed cycles. The first lap can include shader and pipeline warmup.

For a functional check, run `godot --headless --fixed-fps 60 -- --smoke`. It exits after both visibility passes. Add `--streaming` after `--smoke` to check the original three streaming passes. Headless timings have no Android rendering workload.

The first visual milestone is one intersection that holds up at road height and from the air. This first scene establishes the ground-level activation baseline. Future comparisons can add textured street assets, aerial LOD, lighting and shadows individually against the same drive.
