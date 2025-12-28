require "rails_helper"

RSpec.describe Base62 do
  it "encodes and decodes a number correctly" do
    number = 12345

    encoded = described_class.encode(number)
    decoded = described_class.decode(encoded)

    expect(decoded).to eq(number)
  end

  it "produces non-trivial codes using offset" do
    encoded = described_class.encode(1)

    expect(encoded.length).to be > 1
  end

  it "is deterministic" do
    encoded1 = described_class.encode(999)
    encoded2 = described_class.encode(999)

    expect(encoded1).to eq(encoded2)
  end
end
