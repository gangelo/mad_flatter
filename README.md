# MadFlatter

[![Ruby](https://github.com/gangelo/mad_flatter/actions/workflows/ruby.yml/badge.svg)](https://github.com/gangelo/mad_flatter/actions/workflows/ruby.yml)

[![Gem Version](https://badge.fury.io/rb/mad_flatter.svg)](https://rubygems.org/gems/mad_flatter)

[![Documentation](https://img.shields.io/badge/docs-rubydoc.info-blue.svg)](https://www.rubydoc.info/gems/mad_flatter/)

[![Report Issues](https://img.shields.io/badge/report-issues-red.svg)](https://github.com/gangelo/mad_flatter/issues)

[![License](http://img.shields.io/badge/license-MIT-yellowgreen.svg)](#license)

MadFlatter flattens a nested Ruby `Hash` into a new hash. It joins each leaf's
path with underscores and uses the resulting symbols as keys.

```ruby
user0 = {
  name: 'john',
  wife: { name: 'mary' },
  children: {
    child0: 'sam',
    child1: 'martha'
  }
}

result0 = MadFlatter::Service.new.execute(hash: user0)
#=>
{
  :name=>"john",
  :wife_name=>"mary",
  :children_child0=>"sam",
  :children_child1=>"martha"
}
```

Use the `:namespace` option to prefix every output key. This lets you combine
flattened results from hashes with the same structure.

```ruby
# Continuing from the above example...
user1 = {
  name: 'james',
  wife: { name: 'molly' },
  children: {
    child0: 'steve',
    child1: 'maybell'
  }
}

options = { namespace: :ns1 }
result1 = MadFlatter::Service.new.execute(hash: user1, options: options)
#=>
{
  :ns1_name=>"james",
  :ns1_wife_name=>"molly",
  :ns1_children_child0=>"steve",
  :ns1_children_child1=>"maybell"
}

result0.merge(result1)
#=>
{
  :name=>"john",
  :wife_name=>"mary",
  :children_child0=>"sam",
  :children_child1=>"martha",
  :ns1_name=>"james",
  :ns1_wife_name=>"molly",
  :ns1_children_child0=>"steve",
  :ns1_children_child1=>"maybell"
}
```

The metadata can optionally be returned by setting the `:metadata` option
to true. This option is `false` by default. For example:

```ruby
best_cake = {
  name: 'black forest',
  options: {
    cherries: false
  }
}

options = { namespace: :best_cake, metadata: true }
result = MadFlatter::Service.new(options: options).execute(hash: best_cake)
#=>
{
  :best_cake_name=>
    {
      :value=>"black forest",
      :metadata=> {
        :key=>:name,
        :dig=>[]
      }
    },
  :best_cake_options_cherries=> {
    :value=>false,
    :metadata=> {
      :key=>:cherries,
      :dig=>[:options]
    }
  }
}

result.each_pair do |key, value|
  original_key = value[:metadata][:key]
  original_value = best_cake.dig(*value[:metadata][:dig], original_key)
  puts 'Original Hash key/value:'
  puts "\t#{original_key} => \"#{original_value}\""
  puts 'New Hash key/value:'
  puts "\t#{key} => \"#{value[:value]}\""
  puts
end
```

Prints:

```
Original Hash key/value:
	name => "black forest"
New Hash key/value:
	best_cake_name => "black forest"

Original Hash key/value:
	cherries => "false"
New Hash key/value:
	best_cake_options_cherries => "false"
```

Only hashes are traversed. Arrays and scalar values, including `nil` and
`false`, are kept as leaves. Empty nested hashes contribute no keys. Leaf
objects retain their original references. With metadata enabled, `:dig` and
`:key` preserve the original path and key types.

Constructor options become the defaults for a service. An individual
`execute` call can override them, including `metadata: false` or
`namespace: nil` to clear a prefix. The next call still uses the constructor
defaults. A namespace must be a symbol or `nil`.

If different paths produce the same key, MadFlatter raises `ArgumentError`
with that key. For example, `{ a_b: 1, a: { b: 2 } }` would produce `:a_b`
twice. Cyclic hashes also raise `ArgumentError`. A shared nested hash may
still appear at multiple independent paths.

When you pass an accumulator to `load_hash_info`, results are added only
after the traversal succeeds. Overrides of `load_hash_info` still run for
nested hashes.

## Installation

Add this line to your application's Gemfile:

```ruby
gem 'mad_flatter'
```

And then execute:

    $ bundle install

Or install it yourself as:

    $ gem install mad_flatter

## Compatibility

Version 4.0 supports CRuby 3.3, 3.4, and 4.0 (`>= 3.3`, `< 4.1`) and uses
`immutable_struct_ex` 2.x for option records. Active Support is no longer a
dependency. Applications that use its extensions should declare and load
Active Support directly.

## Development

The development default is Ruby 4.0.10. Run the checks from the repository root.

```shell
bin/setup
bundle exec rake
bundle exec bundle-audit check --update
bundle exec yard doc --no-output --no-save
```

`bin/console` opens an IRB session with MadFlatter loaded. CI runs tests and
lint on Linux, macOS, and Windows for each supported Ruby series.

## Releasing

After review and merge, wait for the full matrix on the release commit to pass.
Build and inspect the package from the repository root.

```shell
gem build mad_flatter.gemspec --output /tmp/mad_flatter.gem
ruby script/check_package.rb /tmp/mad_flatter.gem
```

The gemspec lists the release files explicitly. The package check also
requires every archive entry to be tracked in Git.

Verify the package from an isolated installation. Tag the green release commit
with an annotated `vVERSION` tag and publish the approved package to
[RubyGems](https://rubygems.org). Verify the download and record its publication
date, tag, release commit, and SHA-256 checksum in the changelog.

## Contributing

Bug reports and pull requests are welcome on [GitHub](https://github.com/gangelo/mad_flatter).
Contributors are expected to follow the [code of conduct](CODE_OF_CONDUCT.md).

## License

The gem is available as open source under the terms of the [MIT License](https://opensource.org/licenses/MIT).

## Code of Conduct

Everyone interacting in the MadFlatter project's codebases, issue trackers, chat rooms and mailing lists is expected to follow the [code of conduct](CODE_OF_CONDUCT.md).
