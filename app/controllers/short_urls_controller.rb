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

    def decode
        short_url_param = params[:short_url]

        if short_url_param.blank?
            return render json: { error: "short_url is required" }, status: :bad_request
        end

        code = extract_code(short_url_param)

        id = Base62.decode(code)

        short_url = ShortUrl.find_by(id:)

        if short_url.nil?
            return render json: { error: "short_url not found" }, status: :not_found
        end

        render json: { original_url: short_url.original_url }, status: :ok

    rescue StandardError => e
        render json: { error: e.message }, status: :internal_server_error
    end

    private

    def extract_code(short_url_param)
        short_url_param.split("/").last
    end

    def build_short_url(short_url)
        "#{request.base_url}/#{short_url.short_code}"
    end
end
