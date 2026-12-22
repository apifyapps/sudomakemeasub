ENV['APP_ENV'] = 'test'

require 'minitest/autorun'
require 'rack/test'
require_relative '../app'

class RandomSubTest < Minitest::Test
  include Rack::Test::Methods

  def app
    RandomSub
  end

  def test_home_page_renders_layout_and_sub_template
    get '/'

    assert last_response.ok?
    body = last_response.body
    assert_includes body, '<title>Random Sub</title>'
    assert_includes body, 'src="/javascripts/app.js"'
    assert_includes body, 'src="/javascripts/jquery.min.js"'
    assert_includes body, 'src="/javascripts/bootstrap.min.js"'
    # The page is rendered inside the layout, not escaped into it.
    assert_match(/<button[^>]*id="generate-random-sub"/, body)
    refute_includes body, '&lt;'
    assert_includes body, 'random_ingredient_template'
    assert_includes body, %(onError="setDefaultImage(this);")
  end

  def test_stylesheets_compile_from_scss
    %w[styles buttons bootstrap.min bootstrap-responsive.min].each do |name|
      get "/stylesheets/#{name}.css"

      assert last_response.ok?, "#{name}.css returned #{last_response.status}"
      assert_match %r{\Atext/css}, last_response.content_type
      refute_empty last_response.body.strip
    end
    get '/stylesheets/styles.css'
    assert_includes last_response.body, '#generate-random-sub'
  end

  def test_unknown_stylesheet_is_not_found
    get '/stylesheets/missing.css'
    assert_equal 404, last_response.status
  end
end
