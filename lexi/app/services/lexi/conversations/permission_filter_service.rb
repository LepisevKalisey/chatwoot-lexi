# Conversation lists for an agent with a custom role, inside the inboxes the agent belongs to,
# narrowed by Lexi::Conversations::CustomRoleScope.
module Lexi::Conversations::PermissionFilterService
  def perform
    permissions = custom_role_permissions
    return super if permissions.nil?

    Lexi::Conversations::CustomRoleScope.call(accessible_conversations, user, permissions)
  end

  private

  def custom_role_permissions
    current_account_user = account_user
    return if current_account_user.nil? || current_account_user.administrator?

    current_account_user.custom_role&.permissions
  end
end
