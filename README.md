# PushGem

Rakefile > `require "push_gem"`  
Console > `rake gem:push[author_name,gem_name]` to push a gem to RubyGems.org  
Console > `rake gem:check[author_name,gem_name]` to run tests for a gem

## Tests and releases

Run `bundle exec rspec` to test PushGem itself. The consumer-facing `gem:push` task is not used by CI.

Releases to RubyGems.org use Trusted Publishing. A maintainer must configure the
publisher for owner `milkeclair`, repository `push_gem`, workflow `release.yml`,
and environment `release` on RubyGems.org. Configure the GitHub `release`
environment to allow only release tags (`v*`) and restrict who can create those tags.
No RubyGems API key is needed. The workflow does not publish to GitHub Packages.

After updating `PushGem::VERSION` on `main` and checking CI, intentionally push a
matching version tag (for example `v1.2.3`). The workflow rejects mismatched tags
and tags that do not point at the current green `main` commit, tests and builds the tagged source, then publishes
only the resulting gem artifact. Pushing to `main` alone does not publish.
