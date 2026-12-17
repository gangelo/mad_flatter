# frozen_string_literal: true

module MadFlatter
  # Keeps a caller's blankness rule without requiring Active Support.
  module HashBlankable
    private

    def blank_hash?(hash)
      hash.respond_to?(:blank?) ? hash.blank? : hash.empty?
    end
  end

  private_constant :HashBlankable
end
