require 'sinatra/base'

class RandomSub < Sinatra::Base
  configure do
    enable :sessions
  end

  set :root, File.dirname(__FILE__)
  set :sass_dir, File.join(root, 'public', 'stylesheets', 'sass')
  set :css_cache, {}
  set :mock_dir, File.join(root, 'mock')
end
