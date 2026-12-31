# gems/lwo_mesh/lwo_mesh.gemspec
# frozen_string_literal: true

Gem::Specification.new do |spec|
  spec.name = "lwo_mesh"
  spec.version = "0.1.0"
  spec.authors = [ "Stan Carver II" ]
  spec.summary = "Bounded reader for single-surface triangular LightWave LWO2 models"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.2"
  spec.files = %w[lib/lwo_mesh.rb LICENSE README.md]
end
