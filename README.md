# Jekyll Pagefind Search plugin

[![Ruby](https://github.com/bangseongbeom/jekyll-pagefind-search/actions/workflows/main.yml/badge.svg)](https://github.com/bangseongbeom/jekyll-pagefind-search/actions/workflows/main.yml)
[![Ruby Code Style](https://img.shields.io/badge/code_style-standard-brightgreen.svg)](https://github.com/standardrb/standard)
[![Gem Version](https://badge.fury.io/rb/jekyll-pagefind-search.svg)](https://badge.fury.io/rb/jekyll-pagefind-search)

A Jekyll plugin that makes your site searchable with Pagefind.

Indexes the rendered HTML of every page, post and collection document with [Pagefind](https://pagefind.app/) and adds a `pagefind_url` Liquid filter that links to the files Pagefind generates.

## Installation

Add the gem to your site's `Gemfile`:

```ruby
group :jekyll_plugins do
  gem "jekyll-pagefind-search"
end
```

Then add it to the plugins in your site's `_config.yml`:

```yaml
plugins:
  - jekyll-pagefind-search
```

## Usage

Build your site as usual. After Jekyll writes the site, the plugin hands each rendered page to Pagefind, which writes the search index and the JavaScript and CSS for the search UI into the `pagefind` directory of the built site. The [Pagefind](https://github.com/bangseongbeom/pagefind-ruby) gem ships the Pagefind binary, so there is no Node.js to install and no `pagefind` command to run.

To link to one of these files from a layout, pass its name through the `pagefind_url` filter. For example, to load Pagefind's [Component UI](https://pagefind.app/docs/components/) in the `<head>`:

```liquid
<link rel="stylesheet" href="{{ 'pagefind-component-ui.css' | pagefind_url }}">
<script src="{{ 'pagefind-component-ui.js' | pagefind_url }}" defer></script>
```

To show a search button that opens a search modal:

```html
<pagefind-modal-trigger></pagefind-modal-trigger>
<pagefind-modal></pagefind-modal>
```

Every page, post and collection document that Jekyll writes as HTML is indexed. The following are not indexed:

- Pages, posts and collection documents with `pagefind: false` in their front matter
- Pages whose output is not HTML, such as `feed.xml`
- Documents in collections with `output: false`
- Static files, such as HTML files without front matter
- Pages without an `<html>` element, such as pages rendered without a layout, which Pagefind itself ignores

To choose what is indexed within a page, use Pagefind's own attributes in your layouts, such as [`data-pagefind-body`](https://pagefind.app/docs/indexing/).

To configure the plugin, add `pagefind` to your site's `_config.yml`:

```yaml
pagefind:
  output_subdir: assets/search
  exclude_selectors:
    - .post-meta
```

`output_subdir` is the directory within the built site that Pagefind writes to, `pagefind` by default. `pagefind_url` follows it. Every other key is passed as it is to [`Pagefind::Index.open`](https://github.com/bangseongbeom/pagefind-ruby#pagefindindex), which documents the options it takes, and a key it does not know fails the build.

If your site sets `baseurl`, `pagefind_url` includes it. The URLs in the search index leave it out, because Pagefind adds it to the links of search results itself. Pagefind works it out from the location of the default `pagefind` directory, so if you change `output_subdir`, tell Pagefind the base URL yourself, on the pages that have the search modal:

```liquid
<pagefind-config base-url="{{ '/' | relative_url }}"></pagefind-config>
```

## Development

After checking out the repo, run `bin/setup` to install dependencies. Then, run `rake test` to run the tests. You can also run `bin/console` for an interactive prompt that will allow you to experiment.

To install this gem onto your local machine, run `bundle exec rake install`. To release a new version, update the version number in `version.rb`, and then run `bundle exec rake release`, which will create a git tag for the version, push git commits and the created tag, and push the `.gem` file to [rubygems.org](https://rubygems.org).

## Contributing

Bug reports and pull requests are welcome on GitHub at https://github.com/bangseongbeom/jekyll-pagefind-search. This project is intended to be a safe, welcoming space for collaboration, and contributors are expected to adhere to the [code of conduct](https://github.com/bangseongbeom/jekyll-pagefind-search/blob/main/CODE_OF_CONDUCT.md).

## License

The gem is available as open source under the terms of the [MIT License](https://opensource.org/licenses/MIT).

## Code of Conduct

Everyone interacting in the Jekyll Pagefind Search plugin's codebases, issue trackers, chat rooms and mailing lists is expected to follow the [code of conduct](https://github.com/bangseongbeom/jekyll-pagefind-search/blob/main/CODE_OF_CONDUCT.md).
