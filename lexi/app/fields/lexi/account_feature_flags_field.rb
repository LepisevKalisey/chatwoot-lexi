# frozen_string_literal: true

require 'administrate/field/base'

# Account feature flags as checkboxes named enabled_features[feature_<name>], the parameter
# SuperAdmin::AccountsController#resource_params already turns into selected_feature_flags.
# That setter clears every flag first. The controller re-adds enabled `hidden` features itself;
# the other flags the form does not show (Chatwoot-internal and deprecated ones) are carried in
# hidden inputs while enabled, instead of being switched off.
class Lexi::AccountFeatureFlagsField < Administrate::Field::Base
  # [[name, display_name, enabled], ...]: regular features, premium ones, then LEXI's (L-018)
  def features
    core = SuperAdmin::AccountFeaturesHelper.partition_features(data).reduce(:merge).map do |(name, display_name), enabled|
      [name, display_name, enabled]
    end
    core + lexi_features
  end

  def hidden_enabled_features
    shown = features.map(&:first)
    data.select { |name, enabled| enabled && shown.exclude?(name) }.keys
  end

  private

  def lexi_features
    return [] unless resource.respond_to?(:lexi_features)

    resource.lexi_features.map { |name, enabled| [name, Lexi::Account::FEATURES[name], enabled] }
  end
end
