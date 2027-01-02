# script/build_beacon_fixture.rb
# frozen_string_literal: true

require "active_record"
require "digest"
require "fileutils"
require "tmpdir"
require "vips"

# Pinned upstream test schema only. This fixed parser sample cannot restore a Contacts library.
require File.join(Gem::Specification.find_by_name("abbu").full_gem_path, "spec/support/compatibility_fixtures")

class BeaconRecord < ActiveRecord::Base
  self.table_name = "ZABCDRECORD"
  self.primary_key = "Z_PK"
end

Dir.mktmpdir("beacon") do |directory|
  target = File.join(directory, "Beacon.abbu")
  images = File.join(target, "Images")
  FileUtils.mkdir_p(images)
  database = File.join(target, "AddressBook-v22.abcddb")
  CompatibilityFixtures.build_database(database, :empty)
  BeaconRecord.establish_connection(adapter: "sqlite3", database: database, pragmas: { journal_mode: :delete })
  BeaconRecord.create!(Z_PK: 1, Z_ENT: 14, ZFIRSTNAME: "Nova", ZLASTNAME: "Beacon", ZIMAGEURI: "blue")
  BeaconRecord.create!(Z_PK: 2, Z_ENT: 14, ZFIRSTNAME: "Kit", ZLASTNAME: "Orbit")
  BeaconRecord.connection_pool.disconnect!
  image = File.join(images, "blue.png")
  Vips::Image.black(32, 32).new_from_image([ 24, 112, 220 ]).pngsave(image, strip: true)
  destination = File.expand_path("../tmp/Beacon.abbu", __dir__)
  Dir.mkdir(destination)
  FileUtils.cp_r([ database, images ], destination)
  [ database, image ].each { |file| puts "#{File.basename(file)} #{Digest::SHA256.file(file)}" }
end
