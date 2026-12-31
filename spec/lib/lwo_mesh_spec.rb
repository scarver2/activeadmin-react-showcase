# spec/lib/lwo_mesh_spec.rb
# frozen_string_literal: true

require "rails_helper"

RSpec.describe LwoMesh::Reader do
  subject(:reader) { described_class.new }

  let(:bytes) { Rails.root.join("data/lightwave/beacon.lwo").binread }

  def replace_at(chunk, offset, replacement)
    bytes.dup.tap { |data| data[data.index(chunk) + offset, replacement.size] = replacement }
  end

  def append(extra)
    (bytes + extra).tap { |data| data[4, 4] = [ data.size - 8 ].pack("N") }
  end

  it "retains separate layers, material assignments and static RGB" do
    model = reader.read(bytes)
    expect(model.layers.map(&:name)).to eq(%w[Beacon Halo])
    expect(model.surfaces.map(&:name)).to eq(%w[Copper Enamel Gold])
    expect(model.layers.first.surface_ids).to eq([ 0, 2 ] * 4)
    expect(model.layers.last.surface_ids.uniq).to eq([ 1 ])
    expect(model.surfaces.first.color.first).to be_within(0.001).of(0.82)
  end

  it "accepts the exact byte and chunk ceilings and rejects one over" do
    size = 65_536 - bytes.size - 8
    full = append("FILL" + [ size ].pack("N") + "x" * size)
    expect(reader.read(full).unknown).to include("FILL")
    expect { reader.read(full + "x") }.to raise_error(LwoMesh::Invalid)
    extra = "MORE" + "\0" * 4
    remaining = 32 - reader.read(bytes).chunks.length
    expect(reader.read(append(extra * remaining)).chunks.size).to eq(32)
    expect { reader.read(append(extra * (remaining + 1))) }.to raise_error(LwoMesh::Invalid)
  end

  it "rejects malformed chunks, unsupported geometry, invalid colors and broken references" do
    [
      nil, append("TAIL"), append("MORE" + [ 0xffffffff ].pack("N")), append("PNTS" + "\0" * 4),
      replace_at("PNTS", 8, [ Float::NAN ].pack("g")), replace_at("PNTS", 8, [ 101 ].pack("g")),
      replace_at("FACE", 4, [ 4 ].pack("n")), replace_at("FACE", 6, [ 1, 1 ].pack("n2")),
      replace_at("PTAG", 14, [ 3 ].pack("n")), replace_at("PTAG", 16, [ 0 ].pack("n")),
      replace_at("COLR", 6, [ Float::INFINITY ].pack("g")), replace_at("COLR", 18, [ 1 ].pack("n")),
      replace_at("TAGS", 8, "X"), replace_at("LAYR", 8, [ 1 ].pack("n"))
    ].each { |bad| expect { reader.read(bad) }.to raise_error(LwoMesh::Invalid) }
  end
end
