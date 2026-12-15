require 'rails_helper'

# Notifications of an agent with a custom role open only the conversations the role lets them
# open (Lexi::NotificationFinder), with the conversation list's rules.
RSpec.describe NotificationFinder do
  let(:account) { create(:account) }
  let(:agent) { create(:user, account: account, role: :agent) }
  let(:inbox) { create(:inbox, account: account) }
  let!(:own) { create(:conversation, account: account, inbox: inbox, assignee: agent) }
  let!(:unassigned) { create(:conversation, account: account, inbox: inbox) }
  let!(:others) do
    create(:conversation, account: account, inbox: inbox, assignee: create(:user, account: account, role: :agent))
  end
  let(:conversation_ids) { [own.id, unassigned.id, others.id] }

  before { create(:inbox_member, user: agent, inbox: inbox) }

  def give_role(*permissions)
    role = create(:custom_role, account: account, permissions: permissions)
    account.account_users.find_by(user: agent).update!(custom_role: role)
  end

  def accessible_ids
    described_class.new(agent, account).accessible_conversation_ids(conversation_ids)
  end

  it 'opens every conversation of the inbox for an agent without a custom role' do
    expect(accessible_ids).to match_array(conversation_ids)
  end

  it 'opens every conversation of the inbox with conversation_manage' do
    give_role('conversation_manage')

    expect(accessible_ids).to match_array(conversation_ids)
  end

  it 'opens unassigned and own conversations with conversation_unassigned_manage' do
    give_role('conversation_unassigned_manage')

    expect(accessible_ids).to contain_exactly(own.id, unassigned.id)
    expect(described_class.new(agent, account).conversation_accessible?(others.id)).to be(false)
  end

  it 'opens own conversations and those the agent takes part in with conversation_participating_manage' do
    give_role('conversation_participating_manage')
    create(:conversation_participant, conversation: others, user: agent, account: account)

    expect(accessible_ids).to contain_exactly(own.id, others.id)
  end

  it 'opens no conversation for a role without conversation permissions' do
    give_role('report_manage')

    expect(accessible_ids).to be_empty
  end
end
