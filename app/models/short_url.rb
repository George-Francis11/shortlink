class ShortUrl < ApplicationRecord
    validates :original_url, presence: true
    validates :short_code, presence: true, uniqueness: true

    before_validation :generate_short_code, on: :create

    private

    def generate_short_code
        return if self.short_code.present?
        self.short_code = "temp"
    end
end
