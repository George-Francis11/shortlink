require "rails_helper"

RSpec.describe "POST /encode", type: :request do
  let(:url) { "https://codesubmit.io/library/react" }

  it "encodes a URL into a short URL" do
    post "/encode", params: { url: }

    expect(response).to have_http_status(:ok)

    body = JSON.parse(response.body)
    expect(body["short_url"]).to be_present
    expect(body["short_url"]).to match(%r{^http://.*/\w+$})
  end

  it "returns the same short URL when encoding the same URL twice" do
    post "/encode", params: { url: }
    first_response = JSON.parse(response.body)

    post "/encode", params: { url: }
    second_response = JSON.parse(response.body)

    expect(second_response["short_url"]).to eq(first_response["short_url"])
  end

  it "returns an error when url is missing" do
    post "/encode", params: {}

    expect(response).to have_http_status(:bad_request)

    body = JSON.parse(response.body)
    expect(body["error"]).to eq("url is required")
  end

  it "returns an error when url is an empty string" do
    post "/encode", params: { url: "" }

    expect(response).to have_http_status(:bad_request)

    body = JSON.parse(response.body)
    expect(body["error"]).to eq("url is required")
  end

  it "returns an error when url is whitespace only" do
    post "/encode", params: { url: "   " }

    expect(response).to have_http_status(:bad_request)

    body = JSON.parse(response.body)
    expect(body["error"]).to eq("url is required")
  end

  it "handles different URL formats correctly" do
    urls = [
      "http://example.com",
      "https://example.com",
      "https://example.com/",
      "https://example.com/path",
      "https://example.com/path?query=value",
      "https://example.com/path#fragment"
    ]

    urls.each do |test_url|
      post "/encode", params: { url: test_url }
      expect(response).to have_http_status(:ok)
      body = JSON.parse(response.body)
      expect(body["short_url"]).to be_present
    end
  end

  it "produces different short URLs for different original URLs" do
    url1 = "https://example.com/page1"
    url2 = "https://example.com/page2"

    post "/encode", params: { url: url1 }
    short_url1 = JSON.parse(response.body)["short_url"]

    post "/encode", params: { url: url2 }
    short_url2 = JSON.parse(response.body)["short_url"]

    expect(short_url1).not_to eq(short_url2)
  end

  it "includes the base URL in the short URL response" do
    post "/encode", params: { url: url }

    body = JSON.parse(response.body)
    short_url = body["short_url"]

    expect(short_url).to start_with("http://")
    expect(short_url).to include("/")
  end
end
