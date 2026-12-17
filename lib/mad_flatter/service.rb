# frozen_string_literal: true

require_relative 'hash_loadable'
require_relative 'optionable'

module MadFlatter
  # This class provides functionality to load and flatten a Hash.
  # Default options passed to the constructor may be overridden with
  # options passed to the #execute method.
  class Service
    include HashLoadable
    include Optionable

    def initialize(options: nil)
      self.options = Options.with_defaults options
    end

    def execute(hash:, options: nil)
      options = Options.with_defaults(options, defaults: self.options)

      load_hash(hash, options)
    end
  end
end
