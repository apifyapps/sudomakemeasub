require 'json'
require 'net/http'
require 'uri'

# Checks whether the live data sources the app depends on still answer the way
# the app expects. Run it with `bundle exec rake sources:check`.
module SourceCheck
  APIFY_FEEDS = %w[subway_subs subway_breads subway_cheeses subway_ingredients subway_sauces].freeze

  SOURCES = [
    *APIFY_FEEDS.map do |feed|
      { name: "APIfy feed #{feed}", url: "http://apify.heroku.com/api/#{feed}.json?callback=cb", expect: :apify_jsonp }
    end,
    { name: 'Subway Australia site (image host)', url: 'http://www.subway.com.au/', expect: :html },
    { name: 'placehold.it (missing-image placeholder)', url: 'http://placehold.it/120x120', expect: :image }
  ].freeze

  Result = Struct.new(:name, :url, :ok, :detail)

  module_function

  # Decides whether a response is what the app needs. Kept separate from the
  # network code so it can be tested without the network.
  def classify(expect, status, content_type, body)
    return [false, "HTTP #{status}"] unless status.to_i.between?(200, 299)

    case expect
    when :apify_jsonp
      payload = body.to_s[/\A\s*[\w.$]+\((.*)\)\s*;?\s*\z/m, 1]
      return [false, 'not a JSONP response'] unless payload

      data = JSON.parse(payload)
      data = JSON.parse(data) if data.is_a?(String)
      unless data.is_a?(Array) && data.all? { |item| item.is_a?(Hash) && item['name'] && item['image'] }
        return [false, 'JSONP payload is not a list of {name, image} items']
      end

      [true, "#{data.size} items"]
    when :image
      content_type.to_s.start_with?('image/') ? [true, content_type] : [false, "not an image (#{content_type})"]
    else
      [true, "HTTP #{status}"]
    end
  rescue JSON::ParserError
    [false, 'payload is not valid JSON']
  end

  def fetch(url, limit: 3)
    uri = URI(url)
    response = Net::HTTP.start(uri.host, uri.port, use_ssl: uri.scheme == 'https', open_timeout: 10, read_timeout: 15) do |http|
      http.get(uri.request_uri)
    end
    if response.is_a?(Net::HTTPRedirection) && limit.positive?
      return fetch(URI.join(url, response['location']).to_s, limit: limit - 1)
    end

    response
  end

  def check(source)
    response = fetch(source[:url])
    ok, detail = classify(source[:expect], response.code, response['content-type'], response.body)
    Result.new(source[:name], source[:url], ok, detail)
  rescue StandardError => e
    Result.new(source[:name], source[:url], false, "#{e.class}: #{e.message}")
  end

  def run(sources = SOURCES, out: $stdout)
    results = sources.map { |source| check(source) }
    results.each do |r|
      out.puts "#{r.ok ? 'OK    ' : 'BROKEN'}  #{r.name}  #{r.url}  (#{r.detail})"
    end
    results
  end
end
