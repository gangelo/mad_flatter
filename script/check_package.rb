# frozen_string_literal: true

require 'open3'
require 'rubygems/package'

abort 'Usage: ruby script/check_package.rb GEM_FILE' unless ARGV.one?

root = File.expand_path('..', __dir__)
private_paths = %r{
  (?:\A|/)
  (?:
    \.env(?:\.[^/]*)?\z|[^/]+\.bak\z|\.idea/|\.agents/|\.codex/|\.claude/|docs/ai/|
    scratch[^/]*\.rb\z|snippets\.rb\z|readme\.txt\z|
    [^/]+\.code-workspace\z|AGENTS\.md\z|CLAUDE\.md\z
  )
}x

tracked_output, status = Open3.capture2('git', '-C', root, 'ls-files', '-z')
abort 'Unable to inspect tracked files' unless status.success?

package = Gem::Package.new(ARGV.first)
tracked = tracked_output.split("\0")
private_files = (tracked + package.contents).grep(private_paths).uniq
abort "Private development files found: #{private_files.join(', ')}" unless private_files.empty?

untracked = package.contents - tracked
abort "Untracked gem files: #{untracked.join(', ')}" unless untracked.empty?

source_spec = Gem::Specification.load(File.join(root, 'mad_flatter.gemspec'))
abort 'Package name or version differs from the gemspec' unless package.spec.full_name == source_spec.full_name

required = source_spec.files | %w[
  README.md CHANGELOG.md LICENSE.txt CODE_OF_CONDUCT.md
  lib/mad_flatter.rb lib/mad_flatter/version.rb sig/mad_flatter.rbs
]
missing = required - package.contents
unexpected = package.contents - source_spec.files
abort "Missing public gem files: #{missing.join(', ')}" unless missing.empty?
abort "Unexpected gem files: #{unexpected.join(', ')}" unless unexpected.empty?

puts "Verified #{package.contents.length} public gem files and no tracked private development files."
