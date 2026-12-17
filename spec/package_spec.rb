# frozen_string_literal: true

require 'fileutils'
require 'open3'
require 'rubygems/package'
require 'tmpdir'

RSpec.describe 'the release archive' do
  let(:untracked_path) { 'lib/temporary_note.rb' }
  let(:source_root) { File.expand_path('..', __dir__) }

  around do |example|
    Dir.mktmpdir('mad-flatter-package-') do |root|
      @checkout = root
      prepare_checkout
      example.run
    end
  end

  it 'omits a Ruby file added to lib after the release sources were staged' do
    archive = build_fixture
    files = Gem::Package.new(archive).contents

    expect(files).to include('lib/mad_flatter.rb', 'README.md')
    expect(files).not_to include(untracked_path)

    output, status = command(Gem.ruby, 'script/check_package.rb', archive)
    expect(status.success?).to be(true), output
  end

  it 'rejects the archive if the gemspec explicitly includes an untracked file' do
    gemspec = File.join(@checkout, 'mad_flatter.gemspec')
    contents = File.read(gemspec)
    File.write(gemspec, contents.sub('  spec.require_paths', "  spec.files << '#{untracked_path}'\n  spec.require_paths"))
    archive = build_fixture
    expect(Gem::Package.new(archive).contents).to include(untracked_path)

    output, status = command(Gem.ruby, 'script/check_package.rb', archive)
    expect(status.success?).to be(false)
    expect(output).to include("Untracked gem files: #{untracked_path}")
  end

  def prepare_checkout
    paths = %w[mad_flatter.gemspec lib sig script README.md CHANGELOG.md LICENSE.txt CODE_OF_CONDUCT.md]
    paths.each { |path| FileUtils.cp_r(File.join(source_root, path), @checkout) }
    run!('git', 'init', '--quiet')
    run!('git', 'add', '--all')
    File.write(File.join(@checkout, untracked_path), "# unpublished fixture\n")
    expect(run!('git', 'status', '--short', '--', untracked_path).strip).to eq("?? #{untracked_path}")
  end

  def build_fixture
    archive = File.join(@checkout, 'fixture.gem')
    runner = 'require "rubygems/gem_runner"; Gem::GemRunner.new.run(ARGV)'
    run!(Gem.ruby, '-e', runner, '--', 'build', 'mad_flatter.gemspec', '--norc', '--output', archive)
    archive
  end

  def run!(*args)
    output, status = command(*args)
    expect(status.success?).to be(true), output
    output
  end

  def command(*args)
    Bundler.with_unbundled_env { Open3.capture2e(*args, chdir: @checkout) }
  end
end
