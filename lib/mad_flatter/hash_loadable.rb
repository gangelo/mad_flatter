# frozen_string_literal: true

require_relative 'hash_blankable'
require_relative 'hash_informable'

module MadFlatter
  # Provides methods to load and return information about a given hash.
  module HashLoadable
    include HashBlankable
    include HashInformable

    private

    def load_hash(hash, options)
      raise ArgumentError, "Argument hash is not a Hash (#{hash.class})" unless hash.is_a? Hash

      return {} if blank_hash?(hash)
      return load_hash_values(hash, options.namespace) if !options.metadata? && standard_hash_hooks?

      hash_info = load_hash_info(hash: hash, namespace: options.namespace)
      return hash_info if options.metadata?

      strip_metadata(hash_info)
    end

    def strip_metadata(hash)
      hash.transform_values do |metadata|
        metadata[:value]
      end
    end

    def standard_hash_hooks?
      # Custom hooks receive the original metadata-bearing records.
      STANDARD_HASH_HOOKS.all? do |hook|
        implementation = method(hook.name).unbind
        implementation == hook
      end
    end

    STANDARD_HASH_HOOKS = [
      HashInformable.instance_method(:load_hash_info),
      HashInformable.instance_method(:collect_hash_info),
      HashInformable.instance_method(:assign_hash_info),
      instance_method(:strip_metadata)
    ].freeze
    private_constant :STANDARD_HASH_HOOKS
  end
end
