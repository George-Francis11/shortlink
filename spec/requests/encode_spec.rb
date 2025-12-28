require "rails_helper"

RSpec.describe "POST /encode", type: :request do
  let(:url) { "https://codesubmit.io/library/react" }

  it "encodes a URL into a short URL" do
    post "/encode", params: { url: }

    expect(response).to have_http_status(:ok)

    body = JSON.parse(response.body)
    expect(body["short_url"]).to be_present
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
end
