# Changelog

## 0.2.1 (2025-12-17)

- Fix ActiveAdmin **All** scope (block scope; works with kubik_publishable index scopes).
- Fix update param stripping: use `active_admin_config.param_key` (ActiveAdmin::Resource).
- Fix `ContentDuplicator` has_one uploads: use `create_<association>!` when the target has no row yet.
- `kubik_templatable_tabs` renders the template banner above `.tabs` (jQuery UI tab init safe).
- Ship banner SCSS via engine assets; banner partial no longer uses `.flash` classes.
- Template admin: hide publish/unpublish on templates; relabel edit/destroy on show; **Duplicate** on index.
- Register `ActiveAdminForm` and ResourceDSL helpers in `to_prepare` (reload-safe).

## 0.2.0 (2025-12-16)

- Index **All** scope excludes content templates by default; **Templates** is a separate scope.
- **Create a new template** index action opens the new form with `content_template` set (banner, hidden field).
- Template forms: banner at top via `kubik_content_template_form_banner`; publish/slug fields left to the host app (`kubik_content_template_form?`).
- Removed optional template checkbox from the regular new-record flow (use the dedicated action).

## 0.1.0 (2025-12-16)

- Initial release: `Kubik::Templatable`, `Kubik::ContentDuplicator`, ActiveAdmin DSL and duplicate action.
- Content templates cannot be published (`PublishableOverrides`, publish fields cleared).
- `content_template` flag set only on create (locked after save; admin update params stripped).
- Feature gated on `content_template` database column.
- Install generator for common Kubik content tables.
- Integrates with `Kubik::ContentResourceAdmin` when `kubik_metatagable` is present.