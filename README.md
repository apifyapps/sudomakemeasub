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

## Data sources

The app loads its menu from five APIfy feeds (`subway_subs`, `subway_breads`,
`subway_cheeses`, `subway_ingredients`, `subway_sauces`) on apify.heroku.com,
and its pictures from www.subway.com.au.

- `bundle exec rake sources:check` reports whether each live source still works.
  The "Live sources" GitHub workflow runs it weekly and on demand.
- Open http://localhost:9292/?source=mock to run the app on the mock copies in
  `mock/*.json`. The app serves them at `/mock/api/<feed>.json` in the same
  JSONP format APIfy used, with generated placeholder pictures.

## Tests

```sh
bundle exec rake test
npm run typecheck
bundle exec rake sources:check   # needs network access
```
