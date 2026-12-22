require 'rake/testtask'

Rake::TestTask.new(:test) do |t|
  t.pattern = 'test/**/*_test.rb'
  t.warning = false
end

namespace :sources do
  desc 'Check whether the live APIfy feeds and image hosts the app uses still work'
  task :check do
    require_relative 'lib/source_check'
    results = SourceCheck.run
    broken = results.reject(&:ok)
    abort "#{broken.size} of #{results.size} sources are broken. Use /?source=mock to run the app on mock data." if broken.any?
  end
end

task default: :test
