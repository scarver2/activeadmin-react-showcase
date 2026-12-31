# data/lightwave/build_beacon.rb
# frozen_string_literal: true

# Original geometry. Rebuild with mise exec -- ruby data/lightwave/build_beacon.rb.
def chunk(id, payload)
  id + [ payload.bytesize ].pack("N") + payload + (payload.size.odd? ? "\0" : "")
end

def label(name)
  name + (name.size.even? ? "\0\0" : "\0")
end

def layer(id, name, points, faces, materials)
  chunk("LAYR", [ id ].pack("n") + "\0" * 14 + label(name)) +
    chunk("PNTS", points.flatten.pack("g*")) +
    chunk("POLS", "FACE" + faces.flat_map { |face| [ 3, *face ] }.pack("n*")) +
    chunk("PTAG", "SURF" + materials.each_with_index.flat_map { |tag, index| [ index, tag ] }.pack("n*"))
end

def ring(radius, height, sides)
  Array.new(sides) do |i|
    angle = 2 * Math::PI * i / sides
    [ radius * Math.cos(angle), height, radius * Math.sin(angle) ]
  end
end

colors = { "Copper" => [ 0.82, 0.25, 0.065 ], "Enamel" => [ 0.03, 0.51, 0.56 ], "Gold" => [ 0.98, 0.62, 0.14 ] }
body = "LWO2" + chunk("TAGS", colors.keys.map { |name| label(name) }.join)
points = ring(1, 0.18, 4) + [ [ 0, 1.6, 0 ], [ 0, -0.8, 0 ] ]
faces = 4.times.flat_map { |i| j = (i + 1) % 4; [ [ 4, j, i ], [ 5, i, j ] ] }
body << layer(0, "Beacon", points, faces, [ 0, 2 ] * 4)

sides = 16
points = ring(1.26, -1.08, sides) + ring(0.97, -1.08, sides)
faces = sides.times.flat_map do |i|
  j = (i + 1) % sides
  [ [ i, i + sides, j ], [ j, i + sides, j + sides ] ]
end
body << layer(1, "Halo", points, faces, Array.new(faces.size, 1))
colors.each do |name, rgb|
  body << chunk("SURF", label(name) + "\0\0COLR" + [ 14 ].pack("n") + rgb.pack("g3") + "\0\0")
end
body << chunk("DEMO", "Lab")
File.binwrite(File.join(__dir__, "beacon.lwo"), chunk("FORM", body))
