require "rails_helper"

RSpec.describe Base62 do
  describe ".encode" do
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

    it "applies the offset correctly" do
      # ID 1 should encode to offset + 1 = 100001
      encoded = described_class.encode(1)
      decoded = described_class.decode(encoded)

      expect(decoded).to eq(1)
      expect(encoded).not_to eq("1") # Should not be trivial
    end

    it "handles the offset boundary correctly" do
      # Test at the offset boundary
      encoded_at_offset = described_class.encode(100_000)
      decoded_at_offset = described_class.decode(encoded_at_offset)
      expect(decoded_at_offset).to eq(100_000)

      encoded_above_offset = described_class.encode(100_001)
      decoded_above_offset = described_class.decode(encoded_above_offset)
      expect(decoded_above_offset).to eq(100_001)
    end

    it "handles large numbers correctly" do
      large_numbers = [1000, 10_000, 100_000, 1_000_000, 10_000_000]

      large_numbers.each do |number|
        encoded = described_class.encode(number)
        decoded = described_class.decode(encoded)
        expect(decoded).to eq(number)
      end
    end

    it "produces codes with increasing length for larger numbers" do
      small_encoded = described_class.encode(1)
      large_encoded = described_class.encode(1_000_000)

      expect(large_encoded.length).to be >= small_encoded.length
    end

    it "handles zero correctly" do
      encoded = described_class.encode(0)
      decoded = described_class.decode(encoded)

      expect(decoded).to eq(0)
    end
  end

  describe ".decode" do
    it "decodes valid base62 strings correctly" do
      # Test with actual encoded values
      test_cases = [
        [described_class.encode(100_000), 100_000],
        [described_class.encode(100_001), 100_001],
        [described_class.encode(100_002), 100_002]
      ]

      test_cases.each do |encoded, expected|
        decoded = described_class.decode(encoded)
        expect(decoded).to eq(expected)
      end
    end

    it "handles single character codes" do
      # Single character after offset
      encoded = described_class.encode(100_000)
      decoded = described_class.decode(encoded[0]) if encoded.length > 0

      # Should handle gracefully or raise error
      expect { described_class.decode("a") }.not_to raise_error
    end

    it "is case sensitive" do
      # Base62 is case sensitive - 'a' and 'A' are different
      decoded_a = described_class.decode("a")
      decoded_A = described_class.decode("A")

      expect(decoded_a).not_to eq(decoded_A)
    end

    it "round-trips correctly for various numbers" do
      test_numbers = [1, 10, 100, 1000, 10_000, 100_000, 1_000_000]

      test_numbers.each do |number|
        encoded = described_class.encode(number)
        decoded = described_class.decode(encoded)
        expect(decoded).to eq(number), "Failed round-trip for #{number}: encoded=#{encoded}, decoded=#{decoded}"
      end
    end
  end

  describe "edge cases" do
    it "handles the minimum valid ID (1)" do
      encoded = described_class.encode(1)
      expect(encoded).to be_present
      expect(described_class.decode(encoded)).to eq(1)
    end

    it "produces unique encodings for different numbers" do
      encoded_1 = described_class.encode(1)
      encoded_2 = described_class.encode(2)
      encoded_3 = described_class.encode(3)

      expect(encoded_1).not_to eq(encoded_2)
      expect(encoded_2).not_to eq(encoded_3)
      expect(encoded_1).not_to eq(encoded_3)
    end
  end
end
