require 'bundler/setup'
require 'sinatra/base'
require 'haml'
require 'sass-embedded'
require './config'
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
end
