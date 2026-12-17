# frozen_string_literal: true

module MadFlatter
  # Flattens hash leaves into namespaced keys and retains their source paths.
  module HashInformable
    # The working hash carries the current ancestors through the public recursive hook.
    module TraversalState
      attr_accessor :mad_flatter_values_only

      def with_ancestor(hash)
        ancestors = (@mad_flatter_ancestors ||= {}.compare_by_identity)
        raise ArgumentError, 'Cannot flatten a cyclic hash' if ancestors.key?(hash)

        ancestors[hash] = true
        begin
          yield
        ensure
          ancestors.delete(hash)
        end
      end
    end
    private_constant :TraversalState

    def load_hash_info(hash:, namespace: nil, dig: [], hash_info: {})
      return collect_hash_info(hash, namespace, dig, hash_info) if hash_info.is_a?(TraversalState)

      # Only copy the accumulated results back after the entire traversal succeeds.
      working = hash_info.dup.extend(TraversalState)
      working.mad_flatter_values_only = false
      working.with_ancestor(hash) { collect_hash_info(hash, namespace, dig.dup, working) }
      return hash_info if hash_info.frozen? && hash_info.eql?(working)

      hash_info.replace(working)
    end

    private

    def load_hash_values(hash, namespace)
      working = {}.extend(TraversalState)
      working.mad_flatter_values_only = true
      working.with_ancestor(hash) { collect_hash_info(hash, namespace, [], working) }
      {}.replace(working)
    end

    def collect_hash_info(hash, namespace, dig, hash_info)
      values_only = hash_info.mad_flatter_values_only
      hash.each do |key, value|
        if value.is_a?(Hash)
          hash_info.with_ancestor(value) do
            dig.push(key)
            load_hash_info(hash: value, namespace:, dig:, hash_info:)
          ensure
            dig.pop
          end
        elsif values_only
          hash_info[unique_flat_key(hash_info, namespace, dig, key)] = value
        else
          assign_hash_info(hash_info:, key:, value:, namespace:, dig:)
        end
      end
      hash_info
    end

    def assign_hash_info(hash_info:, key:, value:, namespace:, dig:)
      hash_key = unique_flat_key(hash_info, namespace, dig, key)
      hash_info[hash_key] = {
        value: value,
        metadata: {
          key: key,
          dig: dig.dup
        }
      }
    end

    def unique_flat_key(hash_info, namespace, dig, key)
      parts = [namespace, *dig, key]
      parts.compact!
      hash_key = parts.join('_').to_sym
      raise ArgumentError, "Duplicate flattened key #{hash_key.inspect}" if hash_info.key?(hash_key)

      hash_key
    end
  end
end
