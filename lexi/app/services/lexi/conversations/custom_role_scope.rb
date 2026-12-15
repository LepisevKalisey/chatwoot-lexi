# The conversations of a scope that a custom role lets its agent open: all of them
# (conversation_manage), unassigned ones and their own (conversation_unassigned_manage), or their
# own and those they take part in (conversation_participating_manage). The widest granted
# permission wins; a role with none of them opens nothing. Same rules as
# Lexi::ConversationPolicy#show?. Used by the conversation list and by notifications.
module Lexi::Conversations::CustomRoleScope
  module_function

  def call(scope, user, permissions)
    return scope if permissions.include?('conversation_manage')

    own = scope.where(assignee_id: user.id)
    return own.or(scope.where(assignee_id: nil, assignee_agent_bot_id: nil)) if permissions.include?('conversation_unassigned_manage')
    return own.or(scope.where(id: ConversationParticipant.where(user_id: user.id).select(:conversation_id))) if participating?(permissions)

    scope.none
  end

  def participating?(permissions)
    permissions.include?('conversation_participating_manage')
  end
end
