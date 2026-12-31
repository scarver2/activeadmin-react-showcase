<!-- gems/lwo_mesh/README.md -->
# LwoMesh

A standalone Ruby 3.2+ path gem. Pass binary bytes to `LwoMesh::Reader.new.read(bytes)`. Rescue `LwoMesh::Invalid` for malformed or unsupported models. No filesystem, network, scene or texture loading.

The supported LWO2 subset has a single unparented layer at the origin, triangles with short indices and one named default material. Unknown top-level chunks are reported and skipped. Limit input to 64 KiB, 32 unique chunks, 1024 points and 1024 faces. This reader deliberately rejects repeated chunks and extended surface data.

The original six-point Beacon in data/lightwave is MIT licensed with this repository. Its unknown DEMO chunk exercises forward compatibility. See the [LightWave format examples](https://documentation.help/LightWave/lwo2ex.html) for the binary layout. No historical implementation or model was imported.

Run the parent project's request specs for the reader, framing failures and projection. Open /admin/lightwave_lab for the Three.js SVG demonstration. Changing display modes resets the camera.

—
Stan Carver II
Made in Texas 🤠
https://stancarver.com
