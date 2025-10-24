Gem::Specification.new do |spec|
  spec.name          = "contentful-uploader"
  spec.version       = "1.0.0"
  spec.authors       = ["Your Organization"]
  spec.email         = ["your-org@example.com"]

  spec.summary       = "Ruby CLI tool for uploading and publishing assets to Contentful"
  spec.description   = "A Ruby CLI tool for uploading and publishing assets to Contentful spaces with concurrent uploads and retry logic."
  spec.homepage      = "https://github.com/your-org/contentful-uploaders"
  spec.license       = "MIT"
  spec.required_ruby_version = ">= 2.7.0"

  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["source_code_uri"] = "https://github.com/your-org/contentful-uploaders"
  spec.metadata["changelog_uri"] = "https://github.com/your-org/contentful-uploaders/blob/main/CHANGELOG.md"

  # Specify which files should be added to the gem when it is released.
  spec.files = Dir.chdir(File.expand_path(__dir__)) do
    `git ls-files -z`.split("\x0").reject { |f| f.match(%r{\A(?:test|spec|features)/}) }
  end
  spec.bindir        = "exe"
  spec.executables   = spec.files.grep(%r{\Aexe/}) { |f| File.basename(f) }
  spec.require_paths = ["lib"]

  spec.add_dependency "contentful-management", "~> 2.0"
  spec.add_dependency "thor", "~> 1.0"
  spec.add_dependency "concurrent-ruby", "~> 1.1"
  spec.add_dependency "mime-types", "~> 3.4"
  spec.add_dependency "tty-progressbar", "~> 0.18"
  spec.add_dependency "colorize", "~> 0.8"

  spec.add_development_dependency "bundler", "~> 2.0"
  spec.add_development_dependency "rake", "~> 13.0"
  spec.add_development_dependency "rspec", "~> 3.0"
  spec.add_development_dependency "rubocop", "~> 1.0"
  spec.add_development_dependency "rubocop-rspec", "~> 2.0"
  spec.add_development_dependency "simplecov", "~> 0.21"
  spec.add_development_dependency "webmock", "~> 3.0"
  spec.add_development_dependency "vcr", "~> 6.0"
end