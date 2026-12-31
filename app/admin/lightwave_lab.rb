# app/admin/lightwave_lab.rb
# frozen_string_literal: true

ActiveAdmin.register_page "Lightwave Lab" do
  menu parent: "Developer Tools", label: "LightWave Lab"
  content title: "LightWave Lab" do
    bytes = File.binread(Rails.root.join("data/lightwave/beacon.lwo"), 65_537)
    model = LwoMesh::Reader.new.read(bytes)
    layers = model.layers.map(&:to_h)
    panel "Beacon · LWO2" do
      para "Drag to orbit, right-drag to pan and scroll to zoom. Choose a layer to isolate its geometry."
      react_component "LightwaveViewer", props: { layers: layers, surfaces: model.surfaces.map(&:to_h) },
                      fallback: -> { tag.p("See the numerical mesh below. Enable JavaScript to rotate it.") }
    end
    panel "From bytes to mesh" do
      para "#{bytes.bytesize} bytes → FORM LWO2 → LwoMesh::Model → indexed BufferGeometry → Three.js mesh"
      para "PNTS positions use metres with Y up. Reflect Z and reverse FACE winding for right-handed coordinates. PTAG maps each triangle to a named SURF with a static RGB color."
      model.layers.each do |layer|
        para "#{layer.name} · #{layer.points.size} points · #{layer.faces.size} triangles · #{layer.surface_ids.uniq.map { |id| model.surfaces[id].name }.join(', ')}"
      end
      para model.chunks.map { |id, size| "#{id} (#{size} B)" }.join(" · ")
      para "Unknown chunks skipped · #{model.unknown.join(', ')}"
      details do
        summary "Numerical mesh and materials"
        pre JSON.pretty_generate(layers: layers, surfaces: model.surfaces.map(&:to_h)), style: "overflow: auto"
      end
    end
  end
end
