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

  it "returns not found for unknown short URLs" do
    post "/decode", params: { short_url: "http://localhost:3000/ZZZZZZ" }

    expect(response).to have_http_status(:not_found)
  end
end
