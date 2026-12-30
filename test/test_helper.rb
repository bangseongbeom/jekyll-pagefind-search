# frozen_string_literal: true

$LOAD_PATH.unshift File.expand_path("../lib", __dir__)
require "jekyll-pagefind-search"

require "fileutils"
require "json"
require "minitest/autorun"
require "tmpdir"
require "zlib"
