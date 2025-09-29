require 'net/http'

class BmiApi
  BASE_URL = "https://bmicalculatorapi.vercel.app/api/bmi".freeze

  def initialize
  end

  def get_bmi(patient)
    uri = URI("#{BASE_URL}/#{patient[:weight]}/#{convert_height_to_float(patient[:height])}")
    response = Net::HTTP.get(uri)
    result = JSON.parse(response)

    result.bmi
  rescue => e
    { error: "Unexpected error: #{e.message}", success: false }
  end

  def convert_height_to_float(height)
    height.to_f / 100
  end
end