# sudo make me a sub

Random Subway sub generator, built with [APIfy](https://github.com/sathish316/apify).

## Requirements

- Ruby 4.0 (see `.ruby-version`; 3.4 also works)
- Node.js 22 or newer, for the TypeScript build

## Run it

```sh
bundle install
npm install
npm run build        # compiles src/app.ts and copies jQuery into public/javascripts
bundle exec rackup   # serves the app on http://localhost:9292
```

Stylesheets in `public/stylesheets/sass` are compiled on request by `sass-embedded`.

## Tests

```sh
bundle exec rake test
npm run typecheck
```
