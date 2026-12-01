# LEXI (L-020): fazer.ai's internal chat is a LEXI account feature, off by default. fazer.ai's own
# specs expect the chat to be there, so accounts built by the factory have it on unless a spec
# sets it; spec/lexi checks the default on accounts created without the factory.
FactoryBot.modify do
  factory :account do
    after(:build) do |account|
      account.settings = { 'lexi_internal_chat' => true }.merge(account.settings || {})
    end
  end
end
