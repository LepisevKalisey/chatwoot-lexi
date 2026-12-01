# frozen_string_literal: true

# fazer.ai gates its internal chat behind the FeatureAccess capability `internal_chat.access`:
# the API, notifications, the menu item and the routes all ask it. In LEXI the capability also
# needs the account feature `internal_chat` (L-018), off until a super admin switches it on, and
# while it is off nobody holds it, administrators included.
module Lexi::FeatureAccess
  ACCOUNT_FEATURES = { 'internal_chat.access' => 'internal_chat' }.freeze

  def allows?(account_user, capability)
    return false unless account_feature_on?(capability)

    super
  end

  def users_with(capability)
    return account.users.none unless account_feature_on?(capability)

    super
  end

  private

  def account_feature_on?(capability)
    feature = ACCOUNT_FEATURES[capability]
    feature.nil? || account.feature_enabled?(feature)
  end
end
