require 'rails_helper'

# fazer.ai's internal chat capability needs the LEXI account feature internal_chat (L-018, L-020).
# The account is created without the factory, so the feature has its real default: off.
RSpec.describe FeatureAccess do
  subject(:access) { described_class.new(account) }

  let(:account) { Account.create!(name: 'LEXI account') }
  let(:administrator) { create(:user, account: account, role: :administrator) }
  let(:agent) { create(:user, account: account, role: :agent) }
  let(:administrator_membership) { administrator.account_users.find_by(account: account) }
  let(:agent_membership) { agent.account_users.find_by(account: account) }

  context 'when the account feature is off' do
    it 'grants the internal chat to nobody' do
      expect(access.allows?(administrator_membership, 'internal_chat.access')).to be(false)
      expect(access.allows?(agent_membership, 'internal_chat.access')).to be(false)
      expect(access.granted(administrator_membership)).not_to include('internal_chat.access')
      expect(access.users_with('internal_chat.access')).to be_empty
    end
  end

  context 'when the account feature is on' do
    before { account.enable_features!('internal_chat') }

    it 'grants the internal chat as fazer.ai does' do
      expect(access.allows?(administrator_membership, 'internal_chat.access')).to be(true)
      expect(access.allows?(agent_membership, 'internal_chat.access')).to be(true)
      expect(access.users_with('internal_chat.access')).to include(administrator, agent)
    end
  end
end
