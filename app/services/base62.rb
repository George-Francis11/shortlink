class Base62
    CHARS = "0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ".freeze

    def self.encode(number)
        return CHARS[0] if number.zero?
        result = ""
        base = CHARS.length
        while number > 0
            result = CHARS[number % base] + result
            number /= base
        end
        result.reverse
    end
    
    def self.decode(string)
        base = CHARS.length
        number = 0

        string.each_char do |char|
            number = number * base + CHARS.index(char)
        end
        
        number
    end
end
