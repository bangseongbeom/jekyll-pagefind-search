# frozen_string_literal: true

require "test_helper"

class TestJekyllPagefindSearch < Minitest::Test
  # Pagefind ignores pages that have no `<html>` element.
  LAYOUT = <<~HTML
    <!DOCTYPE html>
    <html lang="en">
      <head>
        <title>{{ page.title }}</title>
      </head>
      <body>
        {{ content }}
      </body>
    </html>
  HTML

  PAGE = <<~MARKDOWN
    ---
    layout: default
    title: About
    ---

    # About
  MARKDOWN

  def setup
    @source = Dir.mktmpdir("jekyll-pagefind-search-source")
    @destination = Dir.mktmpdir("jekyll-pagefind-search-destination")
    write_source("_layouts/default.html", LAYOUT)
  end

  def teardown
    FileUtils.remove_entry(@source)
    FileUtils.remove_entry(@destination)
  end

  def test_writes_search_bundle
    write_source("about.md", PAGE)

    build.process

    assert_output_exists "pagefind/pagefind.js"
    assert_output_exists "pagefind/pagefind-component-ui.css"
    assert_output_exists "pagefind/pagefind-component-ui.js"
  end

  def test_indexes_pages
    write_source("about.md", PAGE)

    build.process

    assert_equal ["/about.html"], indexed_urls
  end

  def test_indexes_posts
    write_source("_posts/1970-01-01-post.md", PAGE)

    build.process

    assert_equal ["/1970/01/01/post.html"], indexed_urls
  end

  def test_indexes_collection_documents
    write_source("_recipes/pasta.md", PAGE)

    build("collections" => {"recipes" => {"output" => true}}).process

    assert_equal ["/recipes/pasta.html"], indexed_urls
  end

  def test_follows_permalinks
    write_source("about.md", PAGE)

    build("permalink" => "pretty").process

    assert_equal ["/about/"], indexed_urls
  end

  def test_leaves_baseurl_out_of_urls
    write_source("about.md", PAGE)

    build("baseurl" => "/blog").process

    assert_equal ["/about.html"], indexed_urls
  end

  def test_skips_pages_with_pagefind_false
    write_source("about.md", PAGE)
    write_source("hidden.md", "---\nlayout: default\npagefind: false\n---\n\n# Hidden\n")

    build.process

    assert_output_exists "hidden.html"
    assert_equal ["/about.html"], indexed_urls
  end

  def test_skips_non_html_pages
    write_source("about.md", PAGE)
    write_source("feed.xml", "---\nlayout: default\n---\n\nFeed\n")

    build.process

    assert_output_exists "feed.xml"
    assert_equal ["/about.html"], indexed_urls
  end

  def test_skips_collections_without_output
    write_source("about.md", PAGE)
    write_source("_recipes/pasta.md", PAGE)

    build("collections" => {"recipes" => {"output" => false}}).process

    assert_equal ["/about.html"], indexed_urls
  end

  def test_skips_static_files
    write_source("about.md", PAGE)
    write_source("static.html", LAYOUT)

    build.process

    assert_output_exists "static.html"
    assert_equal ["/about.html"], indexed_urls
  end

  def test_writes_to_output_subdir
    write_source("about.md", PAGE)

    build("pagefind" => {"output_subdir" => "assets/search"}).process

    assert_output_exists "assets/search/pagefind.js"
    refute_output_exists "pagefind"
  end

  def test_passes_other_options_to_pagefind
    write_source("about.md", PAGE)

    build("pagefind" => {"write_playground" => true}).process

    assert_output_exists "pagefind/playground/index.html"
  end

  def test_reindexes_on_rebuild
    write_source("about.md", PAGE)
    site = build
    site.process
    FileUtils.rm(File.join(@source, "about.md"))
    write_source("contact.md", PAGE)

    site.process

    assert_equal ["/contact.html"], indexed_urls
  end

  def test_pagefind_url_points_into_search_bundle
    write_source("index.html", "---\n---\n{{ 'pagefind.js' | pagefind_url }}")

    build.process

    assert_equal "/pagefind/pagefind.js", read_output("index.html")
  end

  def test_pagefind_url_follows_baseurl_and_output_subdir
    write_source("index.html", "---\n---\n{{ 'pagefind.js' | pagefind_url }}")

    build("baseurl" => "/blog", "pagefind" => {"output_subdir" => "assets/search"}).process

    assert_equal "/blog/assets/search/pagefind.js", read_output("index.html")
  end

  private

  def build(config = {})
    Jekyll::Site.new(
      Jekyll.configuration(
        {"source" => @source, "destination" => @destination, "quiet" => true}.merge(config)
      )
    )
  end

  def write_source(path, content)
    path = File.join(@source, path)
    FileUtils.mkdir_p(File.dirname(path))
    File.write(path, content)
  end

  def read_output(path)
    File.read(File.join(@destination, path))
  end

  # Pagefind writes one fragment per indexed page: gzipped JSON behind a
  # `pagefind_dcd` signature.
  def indexed_urls
    fragments = Dir.glob(File.join(@destination, "pagefind", "fragment", "*.pf_fragment"))
    fragments.map { |path| JSON.parse(Zlib.gunzip(File.binread(path)).delete_prefix("pagefind_dcd"))["url"] }.sort
  end

  def assert_output_exists(path)
    assert File.file?(File.join(@destination, path)), "Expected #{path} in the output"
  end

  def refute_output_exists(path)
    refute File.exist?(File.join(@destination, path)), "Expected no #{path} in the output"
  end
end
