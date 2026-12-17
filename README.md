# kubik_templatable

Admin **content templates** for Kubik CMS: flag starter records, browse them in ActiveAdmin, and **duplicate** into new unpublished copies with WYSIWYG JSON, scalar fields, `Kubik::Upload` attachments (reusing `kubik_media_upload` IDs), and meta tags.

This is not “page layout” (`page_templates/*`) — use **content template** for that distinction in your glossary.

## Requirements

- Rails 7+, ActiveAdmin 3+
- **Recommended:** `kubik_metatagable` (provides `Kubik::ContentResourceAdmin` / `ContentResourceAdminSupport` so duplicate actions wire up automatically on resources that use `Kubik::ContentResourceAdminSupport`)
- **Typical host stack:** `kubik_publishable`, `kubik_media_library` (`Kubik::Uploadable`), `friendly_id` on sluggable models

Without `kubik_metatagable`, include `Kubik::TemplatableAdminAction` yourself on each ActiveAdmin resource.

## Installation

### From GitHub (Kubik apps)

```ruby
# Gemfile
gem "kubik_templatable", github: "kubik-cms/kubik_templatable", branch: "master"
```

```bash
bundle install
bin/rails g kubik:templatable:install
bin/rails db:migrate
```

The generator adds `content_template` (`boolean`, default `false`, null `false`) to `pages`, `news_articles`, `distilleries`, and `venues` if those tables exist. Edit the generated migration or add columns per model:

```ruby
add_column :my_models, :content_template, :boolean, default: false, null: false
```

### Local development (path gem)

```ruby
gem "kubik_templatable", path: "vendor/kubik_templatable"
# or a sibling checkout: path: "../kubik_templatable"
```

In devcontainer setups, register the mount in `kubik_gems_manifest.sh` and `docker-compose.yml` like other Kubik gems (`bin/kubik-gems local`).

## Quick start

### 1. Model

```ruby
class Page < ApplicationRecord
  include Kubik::Uploadable
  include Kubik::Metatagable
  include Kubik::Publishable
  kubik_publishable column: :published_at

  include Kubik::Templatable
  kubik_templatable uploads: {
    one: %i[header_image],
    many: []
  }, meta_tag: true
end
```

Nothing runs until the table has a **`content_template` column** — see [Feature gate](#feature-gate).

### 2. ActiveAdmin

```ruby
ActiveAdmin.register Page do
  include Kubik::ContentResourceAdminSupport # from kubik_metatagable

  kubik_templatable_admin   # scopes, "Create a new template", permit_params, filter — no-op if column missing

  # ... your existing permit_params, index, etc.

  form do |f|
    kubik_templatable_tabs f.object do
      tab "Details" do
        f.inputs do
          kubik_content_template_form_input(f)
          f.input :slug unless kubik_content_template_form?(f.object)
        end
      end
    end
    f.actions
  end
end
```

**Index:** default **All** scope excludes templates; **Templates** lists only `content_template` rows. **Create a new template** (index action) opens the new form with the flag preset.

**Create flow:** use **Create a new template** (or `?content_template=true` on the new URL). Use `kubik_templatable_tabs f.object do` instead of `tabs do` so the template callout sits once above the `.tabs` panel (sibling in the form, not inside it — jQuery UI tab init otherwise moves it below the strip). Not `.flash`. A hidden `content_template` field applies on create. Wrap publish fields and slug with `unless kubik_content_template_form?(f.object)`. Import `kubik_templatable/content_template_form_banner` in your ActiveAdmin stylesheet. After save, the flag is **locked** (model validation + update params stripped).

**Duplicate flow:** **Duplicate** (POST) on **show** for templates creates a normal record (`content_template: false`), resets publish state, uniquifies title/name via `" (copy)"`, clears slug for FriendlyId, and redirects to **edit**.

You cannot turn live content into a template after save — create a new template and duplicate from it instead.

### 3. Templates cannot be published

- `published?` is always `false` when `content_template?`
- `publish!` is a no-op for templates
- `before_validation` / `before_save` clear `published_at`, `published`, and `featured` while the flag is set

Public scopes still exclude templates (below) as a safety net.

### 4. Public / published scopes

**Models using `Kubik::Publishable`** — including `Kubik::Templatable` after `Kubik::Publishable` redefines `published` to exclude templates when the column exists.

**Custom `published` scopes** — merge the helper:

```ruby
scope :published, lambda {
  kubik_scope_excluding_content_templates(where(discarded_at: nil)).where(
    # your existing publish conditions
  )
}
```

**Boolean `published` column** (no `Kubik::Publishable`):

```ruby
scope :published, -> { kubik_scope_excluding_content_templates(where(published: true)) }
```

## `kubik_templatable` options

```ruby
kubik_templatable(
  uploads: {
    one: %i[header_image logo],           # has_one_kubik_upload associations
    many: %i[gallery_uploads]             # has_many_kubik_uploads associations
  },
  meta_tag: true,                         # copy Kubik::MetaTag + OG/Twitter upload rows (default: true)
  except: %i[legacy_slickr_id],         # extra columns to skip on duplicate
  copy_label_suffix: " (copy)",           # appended to title or name (default)
  identity_label: :title                  # force :title or :name; default: first present attribute
)
```

Duplication always skips IDs, timestamps, slug, `content_template`, publish fields (`published_at` / `published`, `featured`), version/preview/navigation-related columns listed in the gem.

## Feature gate

| Check | Purpose |
|--------|---------|
| `Model.kubik_content_template_supported?` | Table exists and has `content_template` column |
| `Kubik::ContentResourceAdmin.model_templatable?(Model)` | Model includes `Kubik::Templatable` **and** column present |

When the column is **absent**:

- No scopes, validations, or publish-scope overrides
- `content_template?` → `false`
- No ActiveAdmin filter, Templates scope, form input, or Duplicate action
- `duplicate_as_new_record!` raises `KubikTemplatable::Error`

You can include `Kubik::Templatable` on models before running migrations; UI stays hidden until the column exists.

## Programmatic duplication

```ruby
template = Page.content_templates.find(...)
copy = template.duplicate_as_new_record!
```

Only call on records with `content_template: true` (admin enforces this). Copies are always non-templates.

## News articles and `published_at` from `date`

If the host model auto-fills `published_at` from `date` on create, guard duplicates (Distillery Tours pattern):

```ruby
attr_accessor :duplicating_from_content_template

before_validation :assign_published_at_from_date, on: :create

def assign_published_at_from_date
  return if duplicating_from_content_template
  return if content_template?
  # ...
end
```

The duplicator sets `duplicating_from_content_template = true` when the attribute exists.

## Testing in host apps

```ruby
assert NewsArticle.kubik_content_template_supported?
assert Kubik::ContentResourceAdmin.model_templatable?(NewsArticle)

template = NewsArticle.create!(content_template: true, published_at: nil, /* required attrs */)
copy = template.duplicate_as_new_record!
assert_not copy.content_template?
```

## Version

See [CHANGELOG.md](CHANGELOG.md).

## License

MIT