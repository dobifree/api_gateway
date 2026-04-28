# spec/services/stats_processor_service_spec.rb
require "rails_helper"

RSpec.describe StatsProcessorService do
  describe ".process" do
    subject(:result) { described_class.process(payload) }

    context "with valid numbers" do
      let(:payload) { { numbers: [2, 4, 4, 4, 5, 5, 7, 9] } }

      it { expect(result.success).to be true }
      it { expect(result.data[:mean]).to eq(5.0) }
      it { expect(result.data[:std_dev]).to eq(2.0) }
      it { expect(result.data[:mode]).to eq([4]) }
    end

    context "with a single element" do
      let(:payload) { { numbers: [42] } }

      it { expect(result.success).to be true }
      it { expect(result.data[:median]).to eq(42) }
    end

    context "with empty array" do
      let(:payload) { { numbers: [] } }

      it { expect(result.success).to be false }
      it { expect(result.error).to include("empty") }
    end

    context "when numbers is nil" do
      let(:payload) { {} }

      it { expect(result.success).to be false }
    end
  end
end