<div align="center">

# Obituary

<p align="center">
  <a href="https://rubygems.org/gems/obituary"><img src="https://img.shields.io/gem/v/obituary?style=flat-square&amp;label=gem&amp;color=319e8c&amp;logo=rubygems&amp;logoColor=white" alt="RubyGems version"></a>
  <a href="https://rubygems.org/gems/obituary"><img src="https://img.shields.io/gem/dt/obituary?style=flat-square&amp;label=downloads&amp;color=4d69af" alt="Total RubyGems downloads"></a>
  <a href="obituary.gemspec"><img src="https://img.shields.io/badge/Ruby-3.1%2B-cc342d?style=flat-square&amp;logo=ruby&amp;logoColor=white" alt="Ruby &gt;= 3.1.0"></a>
  <a href="https://github.com/ydah/obituary/actions/workflows/main.yml"><img src="https://img.shields.io/github/actions/workflow/status/ydah/obituary/main.yml?style=flat-square&amp;branch=main&amp;label=CI" alt="CI status"></a>
  <a href="LICENSE.txt"><img src="https://img.shields.io/badge/license-MIT-356aa0?style=flat-square" alt="MIT license"></a>
</p>

<p align="center">
  <a href="https://github.com/ydah/obituary/actions/workflows/codeql.yml"><img src="https://img.shields.io/github/actions/workflow/status/ydah/obituary/codeql.yml?style=flat-square&amp;branch=main&amp;label=CodeQL" alt="CodeQL status"></a>
  <a href="https://github.com/ydah/obituary/actions/workflows/zizmor.yml"><img src="https://img.shields.io/github/actions/workflow/status/ydah/obituary/zizmor.yml?style=flat-square&amp;branch=main&amp;label=zizmor" alt="zizmor status"></a>
  <a href="https://github.com/ydah/obituary/issues"><img src="https://img.shields.io/github/issues/ydah/obituary?style=flat-square&amp;label=issues" alt="Open issues"></a>
</p>

<p align="center">
  <a href="#installation">Installation</a> · <a href="#configuration">Configuration</a> · <a href="#development">Development</a> · <a href="#license">License</a>
</p>

</div>

Obituary detects archived GitHub repositories for your RubyGem dependencies. It can be used as a CLI command in CI or as an RSpec matcher to keep dependency health visible.

## Installation

Install the gem and add to the application's Gemfile by executing:

```bash
bundle add obituary
```

If bundler is not being used to manage dependencies, install the gem by executing:

```bash
gem install obituary
```

## Setup

Set your GitHub token in the environment so the GitHub API can be queried.

```bash
export GITHUB_TOKEN=your_token_here
```

## Configuration

Obituary reads `.obituary.yml` from the project root by default.

```yaml
include_transitive: false
github_token_env: "GITHUB_TOKEN"
ignore:
  - some_archived_but_ok_gem
overrides:
  some_gem: "https://github.com/owner/repo"
```

## Usage (CLI)

```bash
bundle exec obituary
bundle exec obituary --include-transitive
bundle exec obituary --format json
```

## Usage (RSpec)

```ruby
require "obituary/rspec"

RSpec.describe "Dependency health" do
  it "does not depend on archived gems" do
    expect(:bundle).not_to have_archived_gems
  end
end
```

## CI Example

```yaml
name: Dependency Health Check
on:
  schedule:
    - cron: '0 9 * * 1'
  workflow_dispatch:

jobs:
  check-archived:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: ruby/setup-ruby@v1
        with:
          bundler-cache: true
      - run: gem install obituary
      - run: obituary check
        env:
          GITHUB_TOKEN: ${{ secrets.GITHUB_TOKEN }}
```

## Limitations

- Only GitHub repositories are supported.
- Private repositories require a token with access.

## Development

After checking out the repo, run `bundle exec rspec` to run the tests.

## License

The gem is available as open source under the terms of the MIT License.
