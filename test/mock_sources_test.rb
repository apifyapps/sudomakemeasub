ENV['APP_ENV'] = 'test'

require 'json'
require 'minitest/autorun'
require 'rack/test'
require_relative '../app'

class MockSourcesTest < Minitest::Test
  include Rack::Test::Methods

  FEEDS = %w[subway_subs subway_breads subway_cheeses subway_ingredients subway_sauces].freeze

  def app
    RandomSub
  end

  def test_each_mock_feed_answers_jsonp_like_apify
    FEEDS.each do |feed|
      get "/mock/api/#{feed}.json", callback: 'jQuery123_456'

      assert last_response.ok?, "#{feed} returned #{last_response.status}"
      payload = last_response.body[/\AjQuery123_456\((.*)\);\z/m, 1]
      refute_nil payload, "#{feed} is not JSONP"
      items = JSON.parse(JSON.parse(payload))
      refute_empty items
      items.each do |item|
        refute_empty item.fetch('name')
        assert_match %r{\A/mock/images/[a-z0-9-]+\.svg\z}, item.fetch('image')
      end
    end
  end

  def test_mock_feed_without_callback_is_plain_json
    get '/mock/api/subway_breads.json'

    assert_match %r{\Aapplication/json}, last_response.content_type
    assert_includes JSON.parse(last_response.body).map { |item| item['name'] }, 'Wheat Bread'
  end

  def test_mock_feed_rejects_unknown_feeds_and_bad_callbacks
    get '/mock/api/secrets.json'
    assert_equal 404, last_response.status

    get '/mock/api/subway_subs.json', callback: 'alert(1)//'
    assert_match %r{\Aapplication/json}, last_response.content_type
  end

  def test_mock_images_and_placeholder_are_svg
    get '/mock/images/wheat-bread.svg'
    assert_match %r{\Aimage/svg\+xml}, last_response.content_type
    assert_includes last_response.body, 'wheat bread'

    get '/images/placeholder.svg', text: '<No Image>'
    assert_includes last_response.body, '&lt;No Image&gt;'
  end
end
