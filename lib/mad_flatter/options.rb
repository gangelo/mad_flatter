# frozen_string_literal: true

require 'immutable_struct_ex'
require_relative 'options_defaultable'
require_relative 'options_validatable'

module MadFlatter
  # Defines methods to create options.
  module Options
    extend MadFlatter::OptionsDefaultable
    extend MadFlatter::OptionsValidatable

    STRING_OPTION_KEYS = OptionsValidatable::OPTIONS.to_h { |key| [key.to_s, key] }.freeze
    private_constant :STRING_OPTION_KEYS

    class << self
      def new(**options)
        options = normalize_option_keys(options)
        validate_options! options: options

        ImmutableStructEx.new(**options) do
          def namespace?
            return false unless respond_to? :namespace

            namespace || false
          end

          def metadata?
            # This should never return false since
            # the :metadata option is required.
            return false unless respond_to? :metadata

            metadata || false
          end
        end
      end

      def with_defaults(options, defaults: DEFAULT_OPTIONS)
        validate_options_type!(options: options) unless options.respond_to? :to_h

        new(**defaults.to_h, **options.to_h)
      end

      def default
        with_defaults({})
      end

      private

      def normalize_option_keys(options)
        return options if options.keys.none?(String)

        options.each_with_object({}) do |(key, value), normalized|
          name = STRING_OPTION_KEYS.fetch(key, key)
          raise ArgumentError, "duplicate member: #{name}" if normalized.key?(name)

          normalized[name] = value
        end
      end
    end
  end
end
