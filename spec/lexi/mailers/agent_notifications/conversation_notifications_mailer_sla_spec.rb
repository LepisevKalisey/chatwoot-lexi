require 'rails_helper'

# Mails about a missed SLA target (Lexi::AgentNotifications::ConversationNotificationsMailer),
# rendered with Chatwoot's sla_missed_*.liquid templates.
RSpec.describe AgentNotifications::ConversationNotificationsMailer do
  let(:account) { create(:account) }
  let(:agent) { create(:user, account: account, role: :agent) }
  let(:inbox) { create(:inbox, account: account, name: 'Support') }
  let(:conversation) { create(:conversation, account: account, inbox: inbox, assignee: agent) }
  let(:sla_policy) { create(:sla_policy, account: account, name: 'Gold') }

  around { |example| with_modified_env(SMTP_ADDRESS: 'smtp.example.test') { example.run } }

  %w[sla_missed_first_response sla_missed_next_response sla_missed_resolution].each do |type|
    it "sends #{type} about the conversation, its inbox and the policy" do
      mail = described_class.with(account: account).public_send(type, conversation, agent, sla_policy).deliver_now

      expect(mail.to).to eq([agent.email])
      expect(mail.subject).to include("##{conversation.display_id}")
      expect(mail.body.decoded).to include('Support', 'Gold', "/conversations/#{conversation.display_id}")
    end
  end

  it 'reads the policy from the SLA event a notification carries' do
    applied_sla = create(:applied_sla, conversation: conversation, sla_policy: sla_policy)
    sla_event = create(:sla_event, applied_sla: applied_sla, conversation: conversation, event_type: 'nrt')

    mail = described_class.with(account: account).sla_missed_next_response(conversation, agent, sla_event).deliver_now

    expect(mail.body.decoded).to include('Gold')
  end
end
