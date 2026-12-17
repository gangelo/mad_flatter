# frozen_string_literal: true

RSpec.describe MadFlatter::Service do
  it 'runs a subclass override at every nested path' do
    filtered_service = Class.new(described_class) do
      def load_hash_info(hash:, namespace: nil, dig: [], hash_info: {})
        visible = hash.reject { |key, _| key == :hidden }
        super(hash: visible, namespace:, dig:, hash_info:)
      end
    end

    input = { hidden: 1, team: { hidden: 2, visible: 3 } }
    expect(filtered_service.new.execute(hash: input)).to eq(team_visible: 3)
  end

  it 'detects cycles even when an override makes a shallow copy of each hash' do
    copying_service = Class.new(described_class) do
      def load_hash_info(hash:, **options)
        super(hash: hash.dup, **options)
      end
    end

    input = {}
    input[:child] = input

    expect { copying_service.new.execute(hash: input) }.to raise_error(ArgumentError, 'Cannot flatten a cyclic hash')
  end

  it 'keeps a custom leaf writer active when metadata output is off' do
    scaled_service = Class.new(described_class) do
      private

      def assign_hash_info(hash_info:, key:, value:, namespace:, dig:)
        super(hash_info:, key:, value: value * 10, namespace:, dig:)
      end
    end

    expect(scaled_service.new.execute(hash: { team: { count: 3 } })).to eq(team_count: 30)
  end

  it 'provides metadata records to a custom stripping hook' do
    path_service = Class.new(described_class) do
      private

      def strip_metadata(hash)
        hash.transform_values { |record| record.fetch(:metadata).fetch(:dig) }
      end
    end

    expect(path_service.new.execute(hash: { team: { count: 3 } })).to eq(team_count: [:team])
  end

  it 'honors a singleton override installed after an ordinary call' do
    service = described_class.new
    input = { team: { count: 3 } }
    expect(service.execute(hash: input)).to eq(team_count: 3)

    def service.strip_metadata(hash)
      hash.transform_values { |record| record.fetch(:value) * 10 }
    end

    expect(service.execute(hash: input)).to eq(team_count: 30)
  end

  it 'leaves a supplied accumulator and path intact when a duplicate key is found' do
    service = described_class.new
    path = [:team]
    previous = { value: false, metadata: { key: :kept, dig: [:team] } }
    accumulator = { team_kept: previous }

    expect { service.load_hash_info(hash: { added: 1, kept: true }, dig: path, hash_info: accumulator) }
      .to raise_error(ArgumentError, 'Duplicate flattened key :team_kept')
    expect(accumulator).to eq(team_kept: previous)
    expect(path).to eq([:team])
  end

  it 'keeps accumulator identity and entries after a successful load' do
    service = described_class.new
    previous = { value: false, metadata: { key: :kept, dig: [] } }
    accumulator = { kept: previous }

    result = service.load_hash_info(hash: { team: { added: 1 } }, hash_info: accumulator)

    expect(result).to equal(accumulator)
    expect(result).to eq(kept: previous, team_added: { value: 1, metadata: { key: :added, dig: [:team] } })
  end

  it 'does not treat instance state on a caller-supplied Hash as a metadata option' do
    accumulator = Class.new(Hash) do
      def initialize
        super
        @values_only = true
      end
    end.new

    result = described_class.new.load_hash_info(hash: { active: false }, hash_info: accumulator)

    expect(result).to equal(accumulator)
    expect(result).to eq(active: { value: false, metadata: { key: :active, dig: [] } })
  end

  it 'leaves a supplied accumulator intact when a cycle follows a valid leaf' do
    input = { added: true }
    input[:child] = input
    accumulator = {}

    expect { described_class.new.load_hash_info(hash: input, hash_info: accumulator) }
      .to raise_error(ArgumentError, 'Cannot flatten a cyclic hash')
    expect(accumulator).to be_empty
  end

  it 'keeps an unchanged frozen accumulator and still rejects writes to it' do
    service = described_class.new
    accumulator = { kept: { value: 1, metadata: { key: :kept, dig: [] } } }.freeze

    expect(service.load_hash_info(hash: {}, hash_info: accumulator)).to equal(accumulator)
    expect { service.load_hash_info(hash: { added: 2 }, hash_info: accumulator) }.to raise_error(FrozenError)
  end

  it 'honors a custom blank? predicate on a nonempty Hash' do
    blank_hash = Class.new(Hash) { def blank? = true }.new
    blank_hash[:hidden] = :value

    expect(described_class.new.execute(hash: blank_hash)).to eq({})
  end
end

RSpec.describe MadFlatter::Options do
  it 'accepts mixed symbol and string keys in a direct options record' do
    options = described_class.new(metadata: true, **{ 'namespace' => :team })

    expect(options.to_h).to eq(metadata: true, namespace: :team)
  end

  it 'rejects duplicate spellings of an option instead of silently choosing a value' do
    expect { described_class.new(metadata: false, **{ 'metadata' => true }) }
      .to raise_error(ArgumentError, /duplicate member: metadata/)
  end

  it 'honors Hash subclasses with equivalent string and symbol keys' do
    indifferent_options = Class.new(Hash) do
      def [](key) = super(key.to_s)
      def except(*keys) = super(*keys.map(&:to_s))
    end.new
    indifferent_options['metadata'] = false
    indifferent_options['namespace'] = :team

    expect { described_class.validate_options!(options: indifferent_options) }.not_to raise_error
    indifferent_options['unknown'] = true
    expect { described_class.validate_options!(options: indifferent_options) }
      .to raise_error(ArgumentError, /option keys were unrecognized.*unknown/)
  end
end
