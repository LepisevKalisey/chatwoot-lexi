require 'rails_helper'

# The LEXI image is built from lexi/docker/Dockerfile: fazer.ai's docker/Dockerfile without the
# steps that download Chatwoot Enterprise (L-017); the stand from .devcontainer/lexi/Dockerfile,
# which follows .devcontainer/Dockerfile; Coolify installs from lexi/docker/docker-compose.coolify.yaml,
# which follows docker-compose.coolify.yaml (L-022). Fails when an upstream sync changes an
# original: port the change to the LEXI file, then pin the new SHA256 in lexi/docker/upstream.json.
RSpec.describe Lexi do
  describe 'Docker image' do
    # Instructions only: the header comment names what was taken out
    let(:dockerfile) { Rails.root.join('lexi/docker/Dockerfile').readlines.grep_v(/\A\s*#/).join }

    JSON.parse(Rails.root.join('lexi/docker/upstream.json').read).each do |original, sha256|
      it "follows #{original} as reviewed" do
        expect(Digest::SHA256.file(Rails.root.join(original)).hexdigest).to eq(sha256)
      end
    end

    it 'neither downloads nor links enterprise/' do
      %w[enterprise-lock .enterprise_lock cw-enterprise official-enterprise enterprise.sh].each do |marker|
        expect(dockerfile).not_to include(marker)
      end
    end

    it 'is the Dockerfile the release workflow builds, from a tree without enterprise/' do
      workflow = Rails.root.join('.github/workflows/lexi-release.yml').read

      expect(workflow).to include('file: lexi/docker/Dockerfile')
      expect(workflow).to include('rm -rf enterprise spec/enterprise')
    end

    it 'is what the Coolify compose runs, with no Enterprise edition' do
      compose = YAML.safe_load(Rails.root.join('lexi/docker/docker-compose.coolify.yaml').read)
      chatwoot = compose['services'].values_at('rails', 'sidekiq')

      expect(chatwoot.pluck('image')).to all(start_with('ghcr.io/lepisevkalisey/'))
      expect(chatwoot.flat_map { |service| service['environment'] }.grep(/\ACW_EDITION=/)).to be_empty
    end
  end
end
