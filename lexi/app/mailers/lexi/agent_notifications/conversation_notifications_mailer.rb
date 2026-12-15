# Mails about a missed SLA target (L-024). Chatwoot ships their templates
# (app/views/mailers/agent_notifications/conversation_notifications_mailer/sla_missed_*.liquid) and
# the email switches in the notification settings, but the mailer methods are Enterprise's: without
# them the email job of an SLA notification raised. The third argument is what the notification
# carries as its secondary actor: LEXI's SlaEvent, or the SLA policy itself.
module Lexi::AgentNotifications::ConversationNotificationsMailer
  def sla_missed_first_response(conversation, agent, sla)
    sla_missed(:sla_missed_first_response, conversation, agent, sla)
  end

  def sla_missed_next_response(conversation, agent, sla)
    sla_missed(:sla_missed_next_response, conversation, agent, sla)
  end

  def sla_missed_resolution(conversation, agent, sla)
    sla_missed(:sla_missed_resolution, conversation, agent, sla)
  end

  private

  def sla_missed(type, conversation, agent, sla)
    return unless smtp_config_set_or_development?

    @agent = agent
    @conversation = conversation
    @sla_policy = sla.respond_to?(:sla_policy) ? sla.sla_policy : sla
    subject = I18n.t("mailer.agent_notifications.#{type}.subject", conversation_id: @conversation.display_id)
    @action_url = app_account_conversation_url(account_id: @conversation.account_id, id: @conversation.display_id)
    send_mail_with_liquid(to: @agent.email, subject: subject)
  end

  def liquid_droppables
    super.merge(sla_policy: @sla_policy)
  end
end
