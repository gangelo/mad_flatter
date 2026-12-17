# frozen_string_literal: true

RSpec.describe MadFlatter::Service do
  subject(:service) { described_class.new }

  it 'flattens hashes and retains arrays, false, and nil as leaf values' do
    members = [{ name: 'Ava' }].freeze
    input = { team: { members:, archived: false, note: nil }.freeze, empty: {}.freeze }.freeze

    result = service.execute(hash: input)

    expect(result).to eq(team_members: members, team_archived: false, team_note: nil)
    expect(result.fetch(:team_members)).to equal(members)
  end

  it 'retains the exact source path and key for namespaced metadata' do
    input = { 'team' => { 'lead' => { active: false }, 'other' => { note: nil } } }
    result = service.execute(hash: input, options: { namespace: :record, metadata: true })

    expect(result).to eq(
      record_team_lead_active: { value: false, metadata: { key: :active, dig: %w[team lead] } },
      record_team_other_note: { value: nil, metadata: { key: :note, dig: %w[team other] } }
    )
    result.each_value do |entry|
      path = entry.fetch(:metadata)
      expect(input.dig(*path.fetch(:dig), path.fetch(:key))).to eq(entry.fetch(:value))
    end
  end

  it 'loads a shared nested hash under each of its own paths' do
    shared = { leaf: 1 }.freeze

    expect(service.execute(hash: { left: shared, right: shared })).to eq(left_leaf: 1, right_leaf: 1)
  end

  it 'raises when different paths flatten to the same key' do
    expect { service.execute(hash: { team_lead: nil, team: { lead: 'Ava' } }) }
      .to raise_error(ArgumentError, 'Duplicate flattened key :team_lead')
  end

  it 'raises when a string key and a symbol key flatten to the same key' do
    expect { service.execute(hash: { 'lead' => false, lead: 'Ava' }, options: { metadata: true }) }
      .to raise_error(ArgumentError, 'Duplicate flattened key :lead')
  end

  it 'rejects an indirect cycle and can flatten an ordinary hash afterwards' do
    input = { team: {} }
    input[:team][:parent] = input

    expect { service.execute(hash: input) }.to raise_error(ArgumentError, 'Cannot flatten a cyclic hash')
    expect(service.execute(hash: { team: { lead: 'Ava' } })).to eq(team_lead: 'Ava')
  end

  it 'preserves constructor defaults when an individual call clears them' do
    configured = described_class.new(options: { namespace: :record, metadata: true })
    input = { lead: 'Ava' }

    expect(configured.execute(hash: input, options: { namespace: nil, metadata: false })).to eq(lead: 'Ava')
    expect(configured.execute(hash: input)).to eq(
      record_lead: { value: 'Ava', metadata: { key: :lead, dig: [] } }
    )
  end

  it 'rejects false as an option set at either public entry point' do
    expect { described_class.new(options: false) }.to raise_error(ArgumentError, /options .* is not a Hash/)
    expect { service.execute(hash: {}, options: false) }.to raise_error(ArgumentError, /options .* is not a Hash/)
  end

  it 'rejects false and blank strings as namespaces' do
    [false, ''].each do |namespace|
      expect { service.execute(hash: { lead: 'Ava' }, options: { namespace: }) }
        .to raise_error(ArgumentError, /option :namespace value is invalid/)
    end
  end
end
