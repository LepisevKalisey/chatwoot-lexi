# Notifications of an agent with a custom role open only the conversations the role lets them
# open (Lexi::Conversations::CustomRoleScope). The others come back as no longer available, like
# after the agent leaves the inbox: the list, the counts and Delete still see them.
module Lexi::NotificationFinder
  private

  def accessible_conversations
    scope = super
    return scope if account_user.nil? || account_user.administrator?

    permissions = account_user.custom_role&.permissions
    return scope if permissions.nil?

    Lexi::Conversations::CustomRoleScope.call(scope, current_user, permissions)
  end
end
