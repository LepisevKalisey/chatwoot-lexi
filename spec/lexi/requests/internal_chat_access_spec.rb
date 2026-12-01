require 'rails_helper'

# fazer.ai's internal chat API answers only while the LEXI account feature is on (L-018, L-020).
# The account is created without the factory, so the feature has its real default: off.
describe 'LEXI internal chat access', type: :request do
  let(:account) { Account.create!(name: 'LEXI account') }
  let(:administrator) { create(:user, account: account, role: :administrator) }

  it 'refuses the internal chat API while the account feature is off' do
    get "/api/v1/accounts/#{account.id}/internal_chat/channels",
        headers: administrator.create_new_auth_token, as: :json

    expect(response).to have_http_status(:unauthorized)
  end

  it 'answers once the account feature is on' do
    account.enable_features!('internal_chat')

    get "/api/v1/accounts/#{account.id}/internal_chat/channels",
        headers: administrator.create_new_auth_token, as: :json

    expect(response).to have_http_status(:success)
  end

  it 'leaves the capability out of the user payload while the feature is off' do
    get '/api/v1/profile', headers: administrator.create_new_auth_token, as: :json

    membership = response.parsed_body['accounts'].find { |item| item['id'] == account.id }
    expect(membership['feature_access']).not_to include('internal_chat.access')
  end
end
