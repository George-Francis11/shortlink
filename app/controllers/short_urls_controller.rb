class ShortUrlsController < ApplicationController
    def encode
      original_url = params[:url]
  
      if original_url.blank?
        return render json: { error: "url is required" }, status: :bad_request
      end
  
      short_url = ShortUrl.find_or_initialize_by(original_url:)
  
      if short_url.new_record?
        short_url.save!
        short_url.update!(short_code: Base62.encode(short_url.id))
      end
  
      render json: {
        short_url: build_short_url(short_url)
      }
    rescue ActiveRecord::RecordInvalid => e
      render json: { error: e.message }, status: :unprocessable_entity
    end
  
    private
  
    def build_short_url(short_url)
      "#{request.base_url}/#{short_url.short_code}"
    end
  end
  