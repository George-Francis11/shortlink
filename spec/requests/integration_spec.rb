require "rails_helper"

RSpec.describe "ShortLink Integration", type: :request do
  describe "full encode/decode flow" do
    it "encodes and decodes multiple different URLs correctly" do
      urls = [
        "https://codesubmit.io/library/react",
        "https://example.com/page1",
        "https://example.com/page2",
        "http://test.com/path?query=value"
      ]

      urls.each do |original_url|
        # Encode
        post "/encode", params: { url: original_url }
        expect(response).to have_http_status(:ok)
        encoded_body = JSON.parse(response.body)
        short_url = encoded_body["short_url"]
        expect(short_url).to be_present

        # Decode
        post "/decode", params: { short_url: short_url }
        expect(response).to have_http_status(:ok)
        decoded_body = JSON.parse(response.body)
        expect(decoded_body["original_url"]).to eq(original_url)
      end
    end

    it "maintains idempotency across multiple encode requests" do
      original_url = "https://example.com/test"

      # First encode
      post "/encode", params: { url: original_url }
      first_short_url = JSON.parse(response.body)["short_url"]

      # Second encode (should return same short URL)
      post "/encode", params: { url: original_url }
      second_short_url = JSON.parse(response.body)["short_url"]

      expect(second_short_url).to eq(first_short_url)

      # Both should decode to the same original URL
      post "/decode", params: { short_url: first_short_url }
      decoded_from_first = JSON.parse(response.body)["original_url"]

      post "/decode", params: { short_url: second_short_url }
      decoded_from_second = JSON.parse(response.body)["original_url"]

      expect(decoded_from_first).to eq(original_url)
      expect(decoded_from_second).to eq(original_url)
    end

    it "verifies Base62 offset is working correctly" do
      # Encode first URL
      post "/encode", params: { url: "https://example.com/first" }
      first_short_url = JSON.parse(response.body)["short_url"]
      first_code = first_short_url.split("/").last

      # Encode second URL
      post "/encode", params: { url: "https://example.com/second" }
      second_short_url = JSON.parse(response.body)["short_url"]
      second_code = second_short_url.split("/").last

      # Both codes should be non-trivial (not single characters)
      expect(first_code.length).to be > 1
      expect(second_code.length).to be > 1

      # Both should decode correctly
      post "/decode", params: { short_url: first_short_url }
      expect(response).to have_http_status(:ok)

      post "/decode", params: { short_url: second_short_url }
      expect(response).to have_http_status(:ok)
    end

    it "handles rapid sequential encode/decode operations" do
      urls = (1..10).map { |i| "https://example.com/page#{i}" }

      short_urls = urls.map do |url|
        post "/encode", params: { url: url }
        expect(response).to have_http_status(:ok)
        JSON.parse(response.body)["short_url"]
      end

      # Verify all can be decoded
      urls.each_with_index do |original_url, index|
        post "/decode", params: { short_url: short_urls[index] }
        expect(response).to have_http_status(:ok)
        decoded = JSON.parse(response.body)["original_url"]
        expect(decoded).to eq(original_url)
      end
    end
  end
end

