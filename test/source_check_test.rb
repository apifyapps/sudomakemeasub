require 'json'
require 'minitest/autorun'
require_relative '../lib/source_check'

class SourceCheckTest < Minitest::Test
  def apify_body(items)
    "cb(#{JSON.generate(JSON.generate(items))});"
  end

  def test_apify_jsonp_with_items_is_ok
    ok, detail = SourceCheck.classify(:apify_jsonp, '200', 'application/javascript',
                                      apify_body([{ 'name' => 'Tuna', 'image' => '/tuna.jpg' }]))
    assert ok
    assert_equal '1 items', detail
  end

  def test_error_status_is_broken
    assert_equal [false, 'HTTP 404'], SourceCheck.classify(:apify_jsonp, '404', 'text/html', 'No such app')
  end

  def test_html_instead_of_jsonp_is_broken
    ok, detail = SourceCheck.classify(:apify_jsonp, '200', 'text/html', '<html>parked domain</html>')
    refute ok
    assert_equal 'not a JSONP response', detail
  end

  def test_jsonp_with_wrong_shape_is_broken
    ok, = SourceCheck.classify(:apify_jsonp, '200', 'application/javascript', apify_body([{ 'title' => 'x' }]))
    refute ok
  end

  def test_image_source_needs_an_image
    assert SourceCheck.classify(:image, '200', 'image/png', '').first
    refute SourceCheck.classify(:image, '200', 'text/html', '<html>').first
  end

  def test_network_errors_are_reported_as_broken
    source = { name: 'nowhere', url: 'http://nonexistent.invalid/', expect: :html }
    result = SourceCheck.check(source)
    refute result.ok
    refute_empty result.detail
  end
end
