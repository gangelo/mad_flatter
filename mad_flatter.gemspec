# frozen_string_literal: true

require_relative "lib/mad_flatter/version"

Gem::Specification.new do |spec|
  spec.name = "mad_flatter"
  spec.version = MadFlatter::VERSION
  spec.authors = ["gangelo"]
  spec.email = ["web.gma@gmail.com"]

  spec.summary = "Flatten nested Ruby hashes into symbol keys"
  spec.description = "Flatten nested hashes with optional namespaces and metadata about the original keys and paths."
  spec.homepage = "https://github.com/gangelo/mad_flatter"
  spec.license = "MIT"
  spec.required_ruby_version = Gem::Requirement.new(">= 3.3", "< 4.1")

  spec.metadata["source_code_uri"] = "https://github.com/gangelo/mad_flatter"
  spec.metadata["changelog_uri"] = "https://github.com/gangelo/mad_flatter/blob/main/CHANGELOG.md"
  spec.metadata["rubygems_mfa_required"] = "true"

  spec.files = %w[
    CHANGELOG.md
    CODE_OF_CONDUCT.md
    LICENSE.txt
    README.md
    lib/mad_flatter.rb
    lib/mad_flatter/hash_blankable.rb
    lib/mad_flatter/hash_informable.rb
    lib/mad_flatter/hash_loadable.rb
    lib/mad_flatter/metadata_optionable.rb
    lib/mad_flatter/namespace_optionable.rb
    lib/mad_flatter/optionable.rb
    lib/mad_flatter/options.rb
    lib/mad_flatter/options_defaultable.rb
    lib/mad_flatter/options_validatable.rb
    lib/mad_flatter/service.rb
    lib/mad_flatter/version.rb
    sig/mad_flatter.rbs
  ]
  spec.require_paths = ["lib"]

  spec.add_dependency 'immutable_struct_ex', '~> 2.0'

  spec.post_install_message = <<~POST_INSTALL
    Thank you for installing mad_flatter.

    View the mad_flatter README.md here: https://github.com/gangelo/mad_flatter
    View the mad_flatter CHANGELOG.md: https://github.com/gangelo/mad_flatter/blob/main/CHANGELOG.md

                *
               ***
             *******
            *********
     ***********************
        *****************
          *************
         ******* *******
        *****       *****
       ***             ***
      **                 **

    Using mad_flatter? mad_flatter is made available free of charge. Please consider giving mad_flatter a STAR on GitHub as well as sharing mad_flatter with your fellow developers on social media.

    Knowing that mad_flatter is being used and appreciated is a great motivator to continue developing and improving mad_flatter.

    >>> Star it on github: https://github.com/gangelo/mad_flatter
    >>> Share on social media: https://rubygems.org/gems/mad_flatter

    Thank you!

    <3 Gene
  POST_INSTALL
end
