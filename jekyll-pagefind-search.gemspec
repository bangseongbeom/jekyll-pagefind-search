# frozen_string_literal: true

require_relative "lib/jekyll-pagefind-search/version"

Gem::Specification.new do |spec|
  spec.name = "jekyll-pagefind-search"
  spec.version = JekyllPagefindSearch::VERSION
  spec.authors = ["방성범 (Bang Seongbeom)"]
  spec.email = ["bangseongbeom@gmail.com"]

  spec.summary = "A Jekyll plugin that makes your site searchable with Pagefind."
  spec.description = <<~DESCRIPTION
    Indexes the rendered HTML of every page, post and collection document with
    Pagefind and adds a pagefind_url Liquid filter that links to the files
    Pagefind generates.
  DESCRIPTION
  spec.homepage = "https://github.com/bangseongbeom/jekyll-pagefind-search"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.2.0"
  spec.metadata["allowed_push_host"] = "https://rubygems.org"
  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["source_code_uri"] = "https://github.com/bangseongbeom/jekyll-pagefind-search"
  spec.metadata["changelog_uri"] = "https://github.com/bangseongbeom/jekyll-pagefind-search/blob/main/CHANGELOG.md"

  # Uncomment the line below to require MFA for gem pushes.
  # This helps protect your gem from supply chain attacks by ensuring
  # no one can publish a new version without multi-factor authentication.
  # See: https://guides.rubygems.org/mfa-requirement-opt-in/
  spec.metadata["rubygems_mfa_required"] = "true"

  # Specify which files should be added to the gem when it is released.
  # The `git ls-files -z` loads the files in the RubyGem that have been added into git.
  gemspec = File.basename(__FILE__)
  spec.files = IO.popen(%w[git ls-files -z], chdir: __dir__, err: IO::NULL) do |ls|
    ls.readlines("\x0", chomp: true).reject do |f|
      (f == gemspec) ||
        f.start_with?(*%w[bin/ Gemfile .gitignore test/ .github/ .standard.yml])
    end
  end
  spec.bindir = "exe"
  spec.executables = spec.files.grep(%r{\Aexe/}) { |f| File.basename(f) }
  spec.require_paths = ["lib"]

  spec.add_dependency "jekyll", ">= 4.0", "< 5.0"
  spec.add_dependency "pagefind", "~> 1.6"

  # For more information and examples about making a new gem, check out our
  # guide at: https://guides.rubygems.org/make-your-own-gem/
end
