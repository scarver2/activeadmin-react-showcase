# app/admin/lightwave_lab.rb
# frozen_string_literal: true

ActiveAdmin.register_page "Lightwave Lab" do
  menu parent: "Developer Tools", label: "LightWave Lab"
  content title: "LightWave Lab" do
    bytes = File.binread(Rails.root.join("data/lightwave/beacon.lwo"), 65_537)
    model = LwoMesh::Reader.new.read(bytes)
    panel "#{model.layer} · #{model.surface}" do
      para "Original beacon · #{model.points.size} points · #{model.faces.size} triangles · metres · Y up"
      para "Drag to orbit, right-drag to pan and scroll to zoom. Three.js displays a copper material for the named surface."
      react_component "LightwaveViewer", props: { points: model.points, faces: model.faces },
                      fallback: -> { tag.p("See the numerical mesh below. Enable JavaScript to rotate it.") }
    end
    panel "From bytes to mesh" do
      para "#{bytes.bytesize} bytes → FORM LWO2 → LwoMesh::Model → indexed BufferGeometry → Three.js mesh"
      para "PNTS float triples become positions. Reflect Z and reverse FACE winding for right-handed coordinates. PTAG assigns each face to the TAGS surface."
      model.chunks.each { |id, size| para "#{id} · #{size} bytes" }
      para "Unknown chunks skipped · #{model.unknown.join(', ')}"
      pre JSON.pretty_generate(points: model.points, faces: model.faces), style: "overflow: auto"
    end
  end
end
