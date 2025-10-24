# frozen_string_literal: true

Gem::Specification.new do |spec|
  spec.name          = "contentful-uploader"
  spec.version       = "1.0.0"
  spec.summary       = "Ruby CLI for uploading assets to Contentful"
  spec.authors       = ["Contentful Uploaders"]
  spec.files         = Dir["lib/**/*.rb"] + ["exe/contentful-uploader"]
  spec.executables   = ["contentful-uploader"]
  spec.require_paths = ["lib"]

  spec.add_dependency "contentful-management", ">= 3.7"
  spec.add_dependency "thor", ">= 1.2"

  spec.add_development_dependency "rspec", ">= 3.12"
  spec.add_development_dependency "rubocop", ">= 1.60"
end
