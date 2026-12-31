<!-- gems/lwo_mesh/README.md -->
# LwoMesh

A standalone Ruby 3.2+ path gem. Pass binary bytes to `LwoMesh::Reader.new.read(bytes)`. Rescue `LwoMesh::Invalid` for malformed or unsupported models. No filesystem, network, scene or texture loading.

## Supported subset

The reader accepts unparented layers with zero pivots, triangular FACE polygons with short indices, and named default or static RGB materials. Each layer carries its own points, faces and surface_ids. Each surface ID indexes the model's surfaces in TAGS order. Top-level unknown chunks are reported and skipped. The reader rejects unsupported surface properties, envelopes, invalid indices, malformed lengths and non-finite coordinates.

Limits are 64 KiB, 32 chunks, 16 named surfaces, 1,024 points and 1,024 faces across all layers. The Showcase only reads the committed fixture.

## Example

```ruby
model = LwoMesh::Reader.new.read(File.binread("data/lightwave/beacon.lwo", 65_537))
model.layers.each do |layer|
  names = layer.surface_ids.uniq.map { |index| model.surfaces.fetch(index).name }
  puts [layer.name, layer.faces.size, names.join(", ")].join(" · ")
end
```

Rebuild the original MIT-licensed fixture from the repository root with `mise exec -- ruby data/lightwave/build_beacon.rb`. Beacon has eight triangles in Copper and Gold. Halo adds 32 triangles in Enamel. Its unknown DEMO chunk exercises forward compatibility. See the [LightWave format examples](https://documentation.help/LightWave/lwo2ex.html) for the binary layout. No historical implementation or model was imported.

Run the parent project's full suite with `mise exec -- bundle exec rspec`. The reader specs live in spec/lib/lwo_mesh_spec.rb and projection coverage in spec/requests/lightwave_lab_spec.rb. Open /admin/lightwave_lab for the Three.js SVG demonstration. Changing display modes resets the camera.

—
Stan Carver II
Made in Texas 🤠
https://stancarver.com
