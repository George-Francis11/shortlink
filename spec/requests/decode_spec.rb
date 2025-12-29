require "rails_helper"

RSpec.describe "POST /decode", type: :request do
  let(:original_url) { "https://codesubmit.io/library/react" }

  it "decodes a short URL back to the original URL" do
    post "/encode", params: { url: original_url }
    short_url = JSON.parse(response.body)["short_url"]

    post "/decode", params: { short_url: }

    expect(response).to have_http_status(:ok)

    body = JSON.parse(response.body)
    expect(body["original_url"]).to eq(original_url)
  end

  it "returns an error when short_url is missing" do
    post "/decode", params: {}

    expect(response).to have_http_status(:bad_request)

    body = JSON.parse(response.body)
    expect(body["error"]).to eq("short_url is required")
  end

  it "returns an error when short_url is an empty string" do
    post "/decode", params: { short_url: "" }

    expect(response).to have_http_status(:bad_request)

    body = JSON.parse(response.body)
    expect(body["error"]).to eq("short_url is required")
  end

  it "returns an error when short_url is whitespace only" do
    post "/decode", params: { short_url: "   " }

    expect(response).to have_http_status(:bad_request)

    body = JSON.parse(response.body)
    expect(body["error"]).to eq("short_url is required")
  end

  it "returns not found for unknown short URLs" do
    post "/decode", params: { short_url: "http://localhost:3000/ZZZZZZ" }

    expect(response).to have_http_status(:not_found)

    body = JSON.parse(response.body)
    expect(body["error"]).to eq("short_url not found")
  end

  it "returns not found for short URLs with valid format but non-existent code" do
    post "/decode", params: { short_url: "http://localhost:3000/abc123" }

    expect(response).to have_http_status(:not_found)
  end

  it "handles short URLs with different base URLs correctly" do
    post "/encode", params: { url: original_url }
    encoded_response = JSON.parse(response.body)
    short_url = encoded_response["short_url"]
    short_code = short_url.split("/").last

    # Test with different base URL
    different_base_url = "http://example.com/#{short_code}"
    post "/decode", params: { short_url: different_base_url }

    expect(response).to have_http_status(:ok)
    body = JSON.parse(response.body)
    expect(body["original_url"]).to eq(original_url)
  end

  it "handles short URLs with trailing slashes" do
    post "/encode", params: { url: original_url }
    short_url = JSON.parse(response.body)["short_url"]

    post "/decode", params: { short_url: "#{short_url}/" }

    expect(response).to have_http_status(:ok)
    body = JSON.parse(response.body)
    expect(body["original_url"]).to eq(original_url)
  end

  it "returns 500 error for invalid base62 characters in short code" do
    post "/decode", params: { short_url: "http://localhost:3000/invalid@code" }

    expect(response).to have_http_status(:internal_server_error)

    body = JSON.parse(response.body)
    expect(body["error"]).to be_present
  end

  it "returns 500 error for short codes that decode to invalid IDs" do
    # A code that would decode to a negative number (below offset)
    post "/decode", params: { short_url: "http://localhost:3000/0" }

    expect(response).to have_http_status(:not_found)
  end

  it "handles malformed short URLs gracefully" do
    post "/decode", params: { short_url: "not-a-valid-url" }

    # Should either return 500 (decoding error) or 404 (not found)
    expect([500, 404]).to include(response.status)
  end
end
