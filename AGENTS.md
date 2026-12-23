# sudomakemeasub

"sudo make me a sub": a random Subway sandwich generator. The page builds a sub
from menu data that APIfy scraped (five feeds: `subway_subs`, `subway_breads`,
`subway_cheeses`, `subway_ingredients`, `subway_sauces`) and pictures from
www.subway.com.au. Sinatra 4 on Ruby 4.0 with TypeScript in the browser. One of
the APIfy apps (github.com/apifyapps). The APIfy host (apify.heroku.com) is
offline, so use the mock data when running or testing.

## Commands

```sh
bundle install && npm install
npm run build                    # src/app.ts and jQuery -> public/javascripts
bundle exec rackup               # http://localhost:9292, add ?source=mock for the mock feeds
bundle exec rake test
npm run typecheck
bundle exec rake sources:check   # do the live feeds still answer? (needs network)
```

## Layout

- `app.rb`, `config.rb`, `helper.rb`, `config.ru`: the Sinatra app; serves the mock feeds at `/mock/api/<feed>.json`
- `lib/source_check.rb`: live feed check behind `rake sources:check` (the "Live sources" workflow runs it weekly)
- `lib/placeholder_svg.rb`: generated placeholder pictures for mock mode
- `mock/*.json`: mock copies of the five feeds, in APIfy's JSONP shape
- `src/app.ts`: browser code
- `views/`: Haml templates; `public/stylesheets/sass/`: SCSS compiled on request by `sass-embedded`
- `test/`: minitest + rack-test

## Conventions

- `public/javascripts/app.js` and `public/javascripts/jquery.min.js` are build output; change `src/` or `package.json` instead.
- Keep the mock feeds in the same shape as the APIfy feeds so the app works against either.

<!-- agentic-engineering:skills:start (managed by apify-commons/agentic-engineering-setup.sh) -->
## Agent skills

Skills live in `.agents/skills`, and `.claude/skills` is a symlink to it.
`.agents/skills.yaml` lists them: the pstack skills (start with `poteto-mode`,
which picks the right workflow for a task), the `pdlc-*` product development
skills, and `ponytail-review` for reviewing a change before a PR.

The skills come from git repos pinned as submodules in `.agents/skills-repos`,
which `git clone --recurse-submodules` leaves out. After cloning, and after editing `.agents/skills.yaml`, run
`.agents/install-skills.sh`. Don't edit files under `.agents/skills-repos`:
change a source's `ref` in `.agents/skills.yaml` instead. A skill made for this
repo alone goes in `.agents/skills/<name>/SKILL.md` as a normal folder.
Skills that need per-repo settings (the `pdlc-*` skills) keep them under
`config:` in `.agents/skills.yaml`, which is committed.
<!-- agentic-engineering:skills:end -->
