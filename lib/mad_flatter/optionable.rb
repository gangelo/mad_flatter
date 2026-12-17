# frozen_string_literal: true

require_relative 'options'
require_relative 'options_validatable'

module MadFlatter
  # Defines methods and attributes to manage options.
  module Optionable
    include OptionsValidatable

    def options
      @options || Options.default
    end

    private

    def options=(value)
      options_hash = value.to_h

      # A service subclass can add rules that the record factory does not know about.
      validate_options! options: options_hash

      @options = Options.new(**options_hash)
    end
  end
end
