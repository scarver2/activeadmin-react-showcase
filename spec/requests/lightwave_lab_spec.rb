# spec/requests/lightwave_lab_spec.rb
# frozen_string_literal: true

require "rails_helper"

RSpec.describe "LightWave projection" do
  it "rejects invalid framing, unbounded input and out-of-range indices" do
    bytes = Rails.root.join("data/lightwave/beacon.lwo").binread
    reader = LwoMesh::Reader.new
    expect(reader.read(bytes).unknown).to eq([ "DEMO" ])
    broken = bytes.dup
    broken[broken.index("FACE") + 6, 2] = [ 999 ].pack("n")
    [ bytes.chop, "x" * 70_000, broken, bytes.sub("PNTS", "ZZZZ") ].each do |bad|
      expect { reader.read(bad) }.to raise_error(LwoMesh::Invalid)
    end
    get admin_lightwave_lab_path
    expect(response).to redirect_to(new_admin_user_session_path)
    sign_in create(:admin_user)
    get admin_lightwave_lab_path
    expect(response.body).to include("Copper", "DEMO", "8 triangles")
  end
end
