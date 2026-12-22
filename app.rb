require 'bundler/setup'
require 'sinatra/base'
require 'haml'
require 'sass-embedded'
require 'json'
require './config'
require './lib/placeholder_svg'
require './helper'

class RandomSub < Sinatra::Base
  get '/' do
    haml :index
  end

  # Compiles public/stylesheets/sass/<name>.scss on request (this replaces the
  # retired Sass::Plugin::Rack). Compiled CSS is cached outside development.
  get '/stylesheets/:name.css' do
    name = params[:name]
    halt 404 unless name.match?(/\A[\w.-]+\z/)

    path = File.join(settings.sass_dir, "#{name}.scss")
    halt 404 unless File.file?(path)

    content_type :css
    if settings.development?
      Sass.compile(path).css
    else
      settings.css_cache[name] ||= Sass.compile(path).css
    end
  end

  # Mock copies of the APIfy feeds, for running the app while the live feeds
  # are down: open /?source=mock. They answer like APIfy did: JSONP whose
  # payload is the JSON list encoded as a string.
  get '/mock/api/:feed.json' do
    feed = params[:feed]
    halt 404 unless feed.match?(/\Asubway_[a-z]+\z/)

    path = File.join(settings.mock_dir, "#{feed}.json")
    halt 404 unless File.file?(path)

    items = File.read(path)
    callback = params[:callback].to_s
    if callback.match?(/\A[A-Za-z_$][\w$.]*\z/)
      content_type 'application/javascript'
      "#{callback}(#{JSON.generate(items)});"
    else
      content_type :json
      items
    end
  end

  get '/mock/images/:name.svg' do
    content_type 'image/svg+xml'
    PlaceholderSvg.render(params[:name].tr('-', ' '))
  end

  get '/images/placeholder.svg' do
    content_type 'image/svg+xml'
    PlaceholderSvg.render(params[:text] || 'No Image')
  end
end
