# spec/services/contact_archives/beacon_sample_spec.rb
# frozen_string_literal: true

require "rails_helper"

RSpec.describe ContactArchives::BeaconSample do
  it "opens the fixed test schema strictly without changing the fixture" do
    sample = described_class.new
    database = described_class::ROOT.join("AddressBook-v22.abcddb")
    expect(sample.archive).to be_sqlite
    expect(sample.archive.contacts.map(&:full_name)).to contain_exactly("Nova Beacon", "Kit Orbit")
    expect(sample.archive.diagnostics).to be_empty
    expect(Digest::SHA256.file(database).hexdigest).to eq("a12a168a6eef5dfc363b6e24bf7d174dedaef26bdca15b277e2efca9fbdf9ada")
  end

  it "rejects unrelated paths, oversized bytes and altered images" do
    sample = described_class.new
    person = sample.archive.contacts.find(&:image_path)
    expect(sample.preview(person)).to start_with("data:image/png;base64,")
    allow(described_class::IMAGE).to receive(:binread).with(1025).and_return("x" * 1025, "other")
    expect(sample.preview(person)).to be_nil
    expect(sample.preview(person)).to be_nil
    person.image_path = "/unrelated/blue.png"
    expect(sample.preview(person)).to be_nil
  end
end
