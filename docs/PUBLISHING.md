# Publishing `kubik_templatable`

Kubik Ruby gems are consumed from **GitHub** (`gem "…", github: "kubik-cms/…"`), not RubyGems.org. This doc is for maintainers extracting the gem from a host app (e.g. Distillery Tours) and publishing it under `kubik-cms`.

## 1. Create the repository

1. Create an empty repo: `kubik-cms/kubik_templatable` (private until ready).
2. Copy the gem tree (not the host app):

   ```bash
   rsync -a vendor/kubik_templatable/ ../kubik_templatable/
   cd ../kubik_templatable
   git init
   git add .
   git commit -m "Initial release: kubik_templatable 0.1.0"
   git remote add origin git@github.com:kubik-cms/kubik_templatable.git
   git push -u origin master
   ```

   Canonical dev checkout path in devcontainers: `../../kubik_templatable` → `/kubik_templatable`.

## 2. Verify the gem builds

```bash
bundle exec rake build
# gem pkg/kubik_templatable-0.1.0.gem
```

`kubik_templatable.gemspec` uses `git ls-files` when in a git repo; ensure all `lib/**` files are tracked.

## 3. Wire host applications

```ruby
# Gemfile — replace path source
gem "kubik_templatable", github: "kubik-cms/kubik_templatable", branch: "master"
```

Register in host `scripts/kubik_gems_manifest.sh`:

```bash
"kubik_templatable|/kubik_templatable||"
```

And `.devcontainer/docker-compose.yml`:

```yaml
- ${KUBIK_TEMPLATABLE_HOST_PATH:-../../kubik_templatable}:/kubik_templatable:cached
```

```bash
bin/kubik-gems sync
```

## 4. Versioning

1. Bump `KubikTemplatable::VERSION` in `lib/kubik_templatable/version.rb`.
2. Update `CHANGELOG.md`.
3. Tag: `git tag v0.1.0 && git push origin v0.1.0`.

Host apps pin via Bundler lockfile; branch `master` is the usual Kubik convention.

## 5. What stays in the host app

- **Migrations** — generator output is a starting point; apps own `db/migrate`.
- **Model `kubik_templatable` configs** — upload association names, `except` columns, publish-scope glue (e.g. `duplicating_from_content_template` on `NewsArticle`).
- **`CONTEXT.md` / ADRs** — product language for that app.

The gem owns behaviour; the host owns which models use it and association lists.

## 6. Optional follow-ups

- Add `test/` inside the gem with a minimal Rails app or `appraisal` matrices (match `kubik_publishable` when you add tests there).
- `.active_admin_sample/` host in the repo (pattern used by other Kubik gems) for manual QA.