# LEXI: an example that runs without a transaction keeps what it writes. The Instagram message
# builder spec does, and GlobalConfigService saves INSTAGRAM_API_VERSION on the way, so the
# ConfigLoader spec that runs later in the same process finds a config it did not expect. Such
# examples get the installation configs they added removed afterwards.
RSpec.configure do |config|
  config.around do |example|
    next example.run if example.example_group.use_transactional_tests

    existing_ids = InstallationConfig.pluck(:id)
    begin
      example.run
    ensure
      InstallationConfig.where.not(id: existing_ids).delete_all
    end
  end
end
