# Migration Analysis Full Report

**Scope**: All 399 domain-services feature files in `specs/features/api-endpoint/**/domain-services/*.feature`

**Phase 1 (Feature × DBML)**: Check for (a) new data concepts, (b) new state/transitions, (c) history/audit, (d) new associations, (e) uniqueness/sorting/aggregation.

**Phase 2**: ORM × DBML verified (Prisma matches specs/erm.dbml). Skipped per task.

| Feature Path | Phase 1 | Decision | Notes |
|--------------|--------|----------|-------|
| application-passwords/domain-services/application-passwords-create-application-password.feature | All No | GO | Uses existing schema |
| application-passwords/domain-services/application-passwords-delete-all-application-passwords.feature | All No | GO | Uses existing schema |
| application-passwords/domain-services/application-passwords-delete-application-password.feature | All No | GO | Uses existing schema |
| application-passwords/domain-services/application-passwords-get-application-password.feature | All No | GO | Uses existing schema |
| application-passwords/domain-services/application-passwords-list-application-passwords.feature | All No | GO | Uses existing schema |
| application-passwords/domain-services/application-passwords-update-application-password.feature | All No | GO | Uses existing schema |
| block-directory-items/domain-services/check-search-permissions.feature | All No (non-persisting) | GO | Read-only / external API |
| block-directory-items/domain-services/query-external-block-directory.feature | All No (non-persisting) | GO | Read-only / external API |
| block-directory-items/domain-services/validate-search-input.feature | All No (non-persisting) | GO | Read-only / external API |
| block-pattern-categories/domain-services/check-list-permissions.feature | All No | GO | Uses existing schema |
| block-pattern-categories/domain-services/retrieve-all-pattern-categories.feature | All No | GO | Uses existing schema |
| block-patterns/domain-services/check-list-permissions.feature | All No | GO | Uses existing schema |
| block-patterns/domain-services/load-remote-patterns.feature | All No | GO | Uses existing schema |
| block-patterns/domain-services/retrieve-all-patterns.feature | All No | GO | Uses existing schema |
| block-revisions/domain-services/apply-revision-query-filters.feature | All No | GO | Uses existing schema |
| block-revisions/domain-services/build-paginated-revision-response.feature | All No | GO | Uses existing schema |
| block-revisions/domain-services/check-autosave-permissions.feature | All No | GO | Uses existing schema |
| block-revisions/domain-services/check-delete-permissions.feature | All No | GO | Uses existing schema |
| block-revisions/domain-services/check-get-permissions.feature | All No | GO | Uses existing schema |
| block-revisions/domain-services/check-list-permissions.feature | All No | GO | Uses existing schema |
| block-revisions/domain-services/filter-revision-by-context.feature | All No | GO | Uses existing schema |
| block-revisions/domain-services/permanently-delete-revision.feature | All No | GO | Uses existing schema |
| block-revisions/domain-services/save-autosave-revision.feature | All No | GO | Uses existing schema |
| block-types/domain-services/apply-namespace-filter.feature | All No | GO | Uses existing schema |
| block-types/domain-services/check-get-permissions.feature | All No | GO | Uses existing schema |
| block-types/domain-services/check-list-permissions.feature | All No | GO | Uses existing schema |
| block-types/domain-services/filter-list-by-context.feature | All No | GO | Uses existing schema |
| block-types/domain-services/resolve-block-type.feature | All No | GO | Uses existing schema |
| blocks/domain-services/apply-partial-update.feature | All No | GO | Uses existing schema |
| blocks/domain-services/apply-query-filters.feature | All No | GO | Uses existing schema |
| blocks/domain-services/build-paginated-response.feature | All No | GO | Uses existing schema |
| blocks/domain-services/check-create-permissions.feature | All No | GO | Uses existing schema |
| blocks/domain-services/check-update-permissions.feature | All No | GO | Uses existing schema |
| blocks/domain-services/filter-response-by-context.feature | All No | GO | Uses existing schema |
| blocks/domain-services/force-delete-block.feature | All No | GO | Uses existing schema |
| blocks/domain-services/generate-unique-slug.feature | All No | GO | Uses existing schema |
| blocks/domain-services/insert-block-record.feature | All No | GO | Uses existing schema |
| blocks/domain-services/resolve-block-access.feature | All No | GO | Uses existing schema |
| blocks/domain-services/resolve-list-visibility.feature | All No | GO | Uses existing schema |
| blocks/domain-services/resolve-password-protection.feature | All No | GO | Uses existing schema |
| blocks/domain-services/trash-block.feature | All No | GO | Uses existing schema |
| blocks/domain-services/update-block-meta.feature | All No | GO | Uses existing schema |
| blocks/domain-services/validate-create-input.feature | All No | GO | Uses existing schema |
| categories/domain-services/apply-category-partial-update.feature | All No | GO | Uses existing schema |
| categories/domain-services/apply-category-query-filters.feature | All No | GO | Uses existing schema |
| categories/domain-services/build-category-paginated-response.feature | All No | GO | Uses existing schema |
| categories/domain-services/check-create-category-permissions.feature | All No | GO | Uses existing schema |
| categories/domain-services/check-delete-category-permissions.feature | All No | GO | Uses existing schema |
| categories/domain-services/check-list-categories-permissions.feature | All No | GO | Uses existing schema |
| categories/domain-services/check-update-category-permissions.feature | All No | GO | Uses existing schema |
| categories/domain-services/filter-category-response-by-context.feature | All No | GO | Uses existing schema |
| categories/domain-services/force-delete-category.feature | All No | GO | Uses existing schema |
| categories/domain-services/generate-category-unique-slug.feature | All No | GO | Uses existing schema |
| categories/domain-services/insert-category-record.feature | All No | GO | Uses existing schema |
| categories/domain-services/resolve-category-access.feature | All No | GO | Uses existing schema |
| categories/domain-services/validate-create-category-input.feature | All No | GO | Uses existing schema |
| categories/domain-services/validate-update-category-input.feature | All No | GO | Uses existing schema |
| comments/domain-services/apply-comment-partial-update.feature | All No | GO | Uses existing schema |
| comments/domain-services/apply-comment-query-filters.feature | All No | GO | Uses existing schema |
| comments/domain-services/build-comment-paginated-response.feature | All No | GO | Uses existing schema |
| comments/domain-services/check-create-comment-permissions.feature | All No | GO | Uses existing schema |
| comments/domain-services/check-list-comments-permissions.feature | All No | GO | Uses existing schema |
| comments/domain-services/check-update-comment-permissions.feature | All No | GO | Uses existing schema |
| comments/domain-services/filter-comment-response-by-context.feature | All No | GO | Uses existing schema |
| comments/domain-services/force-delete-comment.feature | All No | GO | Uses existing schema |
| comments/domain-services/insert-comment-record.feature | All No | GO | Uses existing schema |
| comments/domain-services/resolve-comment-access.feature | All No | GO | Uses existing schema |
| comments/domain-services/resolve-comment-password-protection.feature | All No | GO | Uses existing schema |
| comments/domain-services/trash-comment.feature | All No | GO | Uses existing schema |
| comments/domain-services/update-post-comment-count.feature | All No | GO | Uses existing schema |
| comments/domain-services/validate-create-comment-input.feature | All No | GO | Uses existing schema |
| edit-site-export/domain-services/export-site-templates.feature | All No | GO | Uses existing schema |
| font-collections/domain-services/get-font-collection.feature | All No (non-persisting) | GO | Read-only / external API |
| font-collections/domain-services/list-font-collections.feature | All No (non-persisting) | GO | Read-only / external API |
| font-collections/domain-services/reject-unsupported-operation.feature | All No (non-persisting) | GO | Read-only / external API |
| font-faces/domain-services/build-font-face-list-response.feature | All No | GO | Uses existing schema |
| font-faces/domain-services/check-create-permissions.feature | All No | GO | Uses existing schema |
| font-faces/domain-services/check-delete-permissions.feature | All No | GO | Uses existing schema |
| font-faces/domain-services/check-list-permissions.feature | All No | GO | Uses existing schema |
| font-faces/domain-services/check-read-permissions.feature | All No | GO | Uses existing schema |
| font-faces/domain-services/force-delete-font-face.feature | All No | GO | Uses existing schema |
| font-faces/domain-services/insert-font-face-record.feature | All No | GO | Uses existing schema |
| font-faces/domain-services/resolve-font-face-access.feature | All No | GO | Uses existing schema |
| font-faces/domain-services/validate-create-input.feature | All No | GO | Uses existing schema |
| font-families/domain-services/apply-font-family-update.feature | All No | GO | Uses existing schema |
| font-families/domain-services/build-font-family-list-response.feature | All No | GO | Uses existing schema |
| font-families/domain-services/check-create-permissions.feature | All No | GO | Uses existing schema |
| font-families/domain-services/check-delete-permissions.feature | All No | GO | Uses existing schema |
| font-families/domain-services/check-list-permissions.feature | All No | GO | Uses existing schema |
| font-families/domain-services/check-read-permissions.feature | All No | GO | Uses existing schema |
| font-families/domain-services/check-update-permissions.feature | All No | GO | Uses existing schema |
| font-families/domain-services/force-delete-font-family.feature | All No | GO | Uses existing schema |
| font-families/domain-services/insert-font-family-record.feature | All No | GO | Uses existing schema |
| font-families/domain-services/resolve-font-family-access.feature | All No | GO | Uses existing schema |
| font-families/domain-services/validate-create-input.feature | All No | GO | Uses existing schema |
| font-families/domain-services/validate-update-input.feature | All No | GO | Uses existing schema |
| global-styles-revisions/domain-services/build-revision-list-response.feature | All No | GO | Uses existing schema |
| global-styles-revisions/domain-services/check-get-revision-permissions.feature | All No | GO | Uses existing schema |
| global-styles-revisions/domain-services/check-list-revisions-permissions.feature | All No | GO | Uses existing schema |
| global-styles-revisions/domain-services/resolve-revision-access.feature | All No | GO | Uses existing schema |
| global-styles/domain-services/apply-global-styles-update.feature | All No | GO | Uses existing schema |
| global-styles/domain-services/check-get-permissions.feature | All No | GO | Uses existing schema |
| global-styles/domain-services/check-update-permissions.feature | All No | GO | Uses existing schema |
| global-styles/domain-services/resolve-global-styles-access.feature | All No | GO | Uses existing schema |
| global-styles/domain-services/validate-update-input.feature | All No | GO | Uses existing schema |
| media/domain-services/apply-media-partial-update.feature | All No | GO | Uses existing schema |
| media/domain-services/apply-media-query-filters.feature | All No | GO | Uses existing schema |
| media/domain-services/build-media-paginated-response.feature | All No | GO | Uses existing schema |
| media/domain-services/check-create-permissions.feature | All No | GO | Uses existing schema |
| media/domain-services/check-delete-permissions.feature | All No | GO | Uses existing schema |
| media/domain-services/check-update-permissions.feature | All No | GO | Uses existing schema |
| media/domain-services/filter-media-response-by-context.feature | All No | GO | Uses existing schema |
| media/domain-services/force-delete-media.feature | All No | GO | Uses existing schema |
| media/domain-services/generate-media-metadata.feature | All No | GO | Uses existing schema |
| media/domain-services/generate-unique-slug.feature | All No | GO | Uses existing schema |
| media/domain-services/insert-media-record.feature | All No | GO | Uses existing schema |
| media/domain-services/resolve-list-visibility.feature | All No | GO | Uses existing schema |
| media/domain-services/resolve-media-access.feature | All No | GO | Uses existing schema |
| media/domain-services/trash-media.feature | All No | GO | Uses existing schema |
| media/domain-services/update-media-metadata.feature | All No | GO | Uses existing schema |
| media/domain-services/validate-create-input.feature | All No | GO | Uses existing schema |
| menu-locations/domain-services/build-menu-location-list.feature | All No | GO | Uses existing schema |
| menu-locations/domain-services/check-get-permissions.feature | All No | GO | Uses existing schema |
| menu-locations/domain-services/check-list-permissions.feature | All No | GO | Uses existing schema |
| menu-locations/domain-services/resolve-menu-location.feature | All No | GO | Uses existing schema |
| nav-menu-item-revisions/domain-services/apply-revision-query-filters.feature | All No | GO | Uses existing schema |
| nav-menu-item-revisions/domain-services/build-paginated-revision-list.feature | All No | GO | Uses existing schema |
| nav-menu-item-revisions/domain-services/check-autosave-permissions.feature | All No | GO | Uses existing schema |
| nav-menu-item-revisions/domain-services/check-delete-revision-permissions.feature | All No | GO | Uses existing schema |
| nav-menu-item-revisions/domain-services/check-get-revision-permissions.feature | All No | GO | Uses existing schema |
| nav-menu-item-revisions/domain-services/check-list-revisions-permissions.feature | All No | GO | Uses existing schema |
| nav-menu-item-revisions/domain-services/permanently-delete-revision.feature | All No | GO | Uses existing schema |
| nav-menu-item-revisions/domain-services/resolve-revision.feature | All No | GO | Uses existing schema |
| nav-menu-item-revisions/domain-services/save-autosave-revision.feature | All No | GO | Uses existing schema |
| nav-menu-item-revisions/domain-services/validate-force-delete.feature | All No | GO | Uses existing schema |
| nav-menu-item-revisions/domain-services/verify-autosave-isolation.feature | All No | GO | Uses existing schema |
| nav-menu-items/domain-services/apply-menu-item-query-filters.feature | All No | GO | Uses existing schema |
| nav-menu-items/domain-services/apply-nav-menu-item-partial-update.feature | All No | GO | Uses existing schema |
| nav-menu-items/domain-services/build-paginated-menu-item-list.feature | All No | GO | Uses existing schema |
| nav-menu-items/domain-services/check-create-permissions.feature | All No | GO | Uses existing schema |
| nav-menu-items/domain-services/check-delete-permissions.feature | All No | GO | Uses existing schema |
| nav-menu-items/domain-services/check-get-permissions.feature | All No | GO | Uses existing schema |
| nav-menu-items/domain-services/check-list-permissions.feature | All No | GO | Uses existing schema |
| nav-menu-items/domain-services/check-update-permissions.feature | All No | GO | Uses existing schema |
| nav-menu-items/domain-services/filter-nav-menu-item-by-context.feature | All No | GO | Uses existing schema |
| nav-menu-items/domain-services/insert-nav-menu-item-record.feature | All No | GO | Uses existing schema |
| nav-menu-items/domain-services/permanently-delete-nav-menu-item.feature | All No | GO | Uses existing schema |
| nav-menu-items/domain-services/resolve-nav-menu-item.feature | All No | GO | Uses existing schema |
| nav-menu-items/domain-services/validate-create-input.feature | All No | GO | Uses existing schema |
| nav-menu-items/domain-services/validate-force-delete.feature | All No | GO | Uses existing schema |
| nav-menu-items/domain-services/validate-update-input.feature | All No | GO | Uses existing schema |
| nav-menus/domain-services/apply-menu-query-filters.feature | All No | GO | Uses existing schema |
| nav-menus/domain-services/apply-nav-menu-partial-update.feature | All No | GO | Uses existing schema |
| nav-menus/domain-services/assign-menu-locations.feature | All No | GO | Uses existing schema |
| nav-menus/domain-services/build-paginated-menu-list.feature | All No | GO | Uses existing schema |
| nav-menus/domain-services/check-create-permissions.feature | All No | GO | Uses existing schema |
| nav-menus/domain-services/check-delete-permissions.feature | All No | GO | Uses existing schema |
| nav-menus/domain-services/check-get-permissions.feature | All No | GO | Uses existing schema |
| nav-menus/domain-services/check-list-permissions.feature | All No | GO | Uses existing schema |
| nav-menus/domain-services/check-update-permissions.feature | All No | GO | Uses existing schema |
| nav-menus/domain-services/filter-nav-menu-by-context.feature | All No | GO | Uses existing schema |
| nav-menus/domain-services/insert-nav-menu-record.feature | All No | GO | Uses existing schema |
| nav-menus/domain-services/permanently-delete-nav-menu.feature | All No | GO | Uses existing schema |
| nav-menus/domain-services/resolve-nav-menu.feature | All No | GO | Uses existing schema |
| nav-menus/domain-services/update-menu-locations.feature | All No | GO | Uses existing schema |
| nav-menus/domain-services/validate-create-input.feature | All No | GO | Uses existing schema |
| nav-menus/domain-services/validate-force-delete.feature | All No | GO | Uses existing schema |
| nav-menus/domain-services/validate-update-input.feature | All No | GO | Uses existing schema |
| navigation-fallback/domain-services/check-fallback-permissions.feature | All No (non-persisting) | GO | Read-only / external API |
| navigation-fallback/domain-services/filter-fallback-by-context.feature | All No (non-persisting) | GO | Read-only / external API |
| navigation-fallback/domain-services/resolve-or-create-fallback-navigation.feature | All No (non-persisting) | GO | Read-only / external API |
| navigation-revisions/domain-services/apply-revision-query-filters.feature | All No | GO | Uses existing schema |
| navigation-revisions/domain-services/build-paginated-revision-response.feature | All No | GO | Uses existing schema |
| navigation-revisions/domain-services/check-autosave-permissions.feature | All No | GO | Uses existing schema |
| navigation-revisions/domain-services/check-delete-revision-permissions.feature | All No | GO | Uses existing schema |
| navigation-revisions/domain-services/check-get-revision-permissions.feature | All No | GO | Uses existing schema |
| navigation-revisions/domain-services/check-list-revisions-permissions.feature | All No | GO | Uses existing schema |
| navigation-revisions/domain-services/create-or-overwrite-autosave.feature | All No | GO | Uses existing schema |
| navigation-revisions/domain-services/filter-revision-response-by-context.feature | All No | GO | Uses existing schema |
| navigation-revisions/domain-services/force-delete-revision.feature | All No | GO | Uses existing schema |
| navigations/domain-services/apply-navigation-partial-update.feature | All No | GO | Uses existing schema |
| navigations/domain-services/apply-navigation-query-filters.feature | All No | GO | Uses existing schema |
| navigations/domain-services/build-paginated-navigation-response.feature | All No | GO | Uses existing schema |
| navigations/domain-services/check-create-permissions.feature | All No | GO | Uses existing schema |
| navigations/domain-services/check-update-permissions.feature | All No | GO | Uses existing schema |
| navigations/domain-services/filter-navigation-response-by-context.feature | All No | GO | Uses existing schema |
| navigations/domain-services/force-delete-navigation.feature | All No | GO | Uses existing schema |
| navigations/domain-services/insert-navigation-record.feature | All No | GO | Uses existing schema |
| navigations/domain-services/resolve-list-visibility.feature | All No | GO | Uses existing schema |
| navigations/domain-services/resolve-navigation-access.feature | All No | GO | Uses existing schema |
| navigations/domain-services/restore-navigation.feature | All No | GO | Uses existing schema |
| navigations/domain-services/trash-navigation.feature | All No | GO | Uses existing schema |
| navigations/domain-services/validate-create-input.feature | All No | GO | Uses existing schema |
| page-revisions/domain-services/apply-revision-query-filters.feature | All No | GO | Uses existing schema |
| page-revisions/domain-services/build-paginated-revision-response.feature | All No | GO | Uses existing schema |
| page-revisions/domain-services/check-autosave-permissions.feature | All No | GO | Uses existing schema |
| page-revisions/domain-services/check-delete-revision-permissions.feature | All No | GO | Uses existing schema |
| page-revisions/domain-services/check-get-revision-permissions.feature | All No | GO | Uses existing schema |
| page-revisions/domain-services/check-list-revisions-permissions.feature | All No | GO | Uses existing schema |
| page-revisions/domain-services/create-or-overwrite-page-autosave.feature | All No | GO | Uses existing schema |
| page-revisions/domain-services/filter-revision-response-by-context.feature | All No | GO | Uses existing schema |
| page-revisions/domain-services/force-delete-revision.feature | All No | GO | Uses existing schema |
| pages/domain-services/apply-page-query-filters.feature | All No | GO | Uses existing schema |
| pages/domain-services/apply-partial-page-update.feature | All No | GO | Uses existing schema |
| pages/domain-services/build-paginated-page-response.feature | All No | GO | Uses existing schema |
| pages/domain-services/check-create-permissions.feature | All No | GO | Uses existing schema |
| pages/domain-services/check-update-permissions.feature | All No | GO | Uses existing schema |
| pages/domain-services/filter-page-response-by-context.feature | All No | GO | Uses existing schema |
| pages/domain-services/force-delete-page.feature | All No | GO | Uses existing schema |
| pages/domain-services/generate-unique-slug.feature | All No | GO | Uses existing schema |
| pages/domain-services/insert-page-record.feature | All No | GO | Uses existing schema |
| pages/domain-services/resolve-list-visibility.feature | All No | GO | Uses existing schema |
| pages/domain-services/resolve-page-access.feature | All No | GO | Uses existing schema |
| pages/domain-services/resolve-password-protection.feature | All No | GO | Uses existing schema |
| pages/domain-services/restore-page.feature | All No | GO | Uses existing schema |
| pages/domain-services/set-page-associations.feature | All No | GO | Uses existing schema |
| pages/domain-services/trash-page.feature | All No | GO | Uses existing schema |
| pages/domain-services/update-page-associations.feature | All No | GO | Uses existing schema |
| pages/domain-services/validate-create-input.feature | All No | GO | Uses existing schema |
| pages/domain-services/validate-update-input.feature | All No | GO | Uses existing schema |
| pattern-directory-items/domain-services/build-paginated-pattern-response.feature | All No (non-persisting) | GO | Read-only / external API |
| pattern-directory-items/domain-services/check-list-permissions.feature | All No (non-persisting) | GO | Read-only / external API |
| pattern-directory-items/domain-services/fetch-and-filter-patterns.feature | All No (non-persisting) | GO | Read-only / external API |
| plugins/domain-services/apply-plugin-status-change.feature | All No | GO | Uses existing schema |
| plugins/domain-services/build-plugin-list-response.feature | All No | GO | Uses existing schema |
| plugins/domain-services/check-delete-permissions.feature | All No | GO | Uses existing schema |
| plugins/domain-services/check-install-permissions.feature | All No | GO | Uses existing schema |
| plugins/domain-services/check-list-permissions.feature | All No | GO | Uses existing schema |
| plugins/domain-services/check-read-permissions.feature | All No | GO | Uses existing schema |
| plugins/domain-services/check-update-permissions.feature | All No | GO | Uses existing schema |
| plugins/domain-services/delete-plugin-files.feature | All No | GO | Uses existing schema |
| plugins/domain-services/install-plugin-from-registry.feature | All No | GO | Uses existing schema |
| plugins/domain-services/resolve-plugin-and-filter-by-context.feature | All No | GO | Uses existing schema |
| plugins/domain-services/validate-install-input.feature | All No | GO | Uses existing schema |
| plugins/domain-services/validate-update-input.feature | All No | GO | Uses existing schema |
| post-revisions/domain-services/apply-revision-query-filters.feature | All No | GO | Uses existing schema |
| post-revisions/domain-services/build-paginated-revision-response.feature | All No | GO | Uses existing schema |
| post-revisions/domain-services/check-create-autosave-permissions.feature | All No | GO | Uses existing schema |
| post-revisions/domain-services/check-delete-revision-permissions.feature | All No | GO | Uses existing schema |
| post-revisions/domain-services/check-get-revision-permissions.feature | All No | GO | Uses existing schema |
| post-revisions/domain-services/check-list-revision-permissions.feature | All No | GO | Uses existing schema |
| post-revisions/domain-services/force-delete-revision.feature | All No | GO | Uses existing schema |
| post-revisions/domain-services/resolve-revision-and-filter-by-context.feature | All No | GO | Uses existing schema |
| post-revisions/domain-services/save-autosave-revision.feature | All No | GO | Uses existing schema |
| post-statuses/domain-services/build-status-list-response.feature | All No | GO | Uses existing schema |
| post-statuses/domain-services/filter-status-by-context.feature | All No | GO | Uses existing schema |
| post-statuses/domain-services/resolve-status-access-permission.feature | All No | GO | Uses existing schema |
| post-statuses/domain-services/resolve-status-list-visibility.feature | All No | GO | Uses existing schema |
| post-types/domain-services/build-post-type-list-response.feature | All No | GO | Uses existing schema |
| post-types/domain-services/check-list-post-types-permissions.feature | All No | GO | Uses existing schema |
| post-types/domain-services/filter-post-type-by-context.feature | All No | GO | Uses existing schema |
| post-types/domain-services/resolve-post-type-access-permission.feature | All No | GO | Uses existing schema |
| posts/domain-services/apply-partial-update.feature | All No | GO | Uses existing schema |
| posts/domain-services/apply-query-filters.feature | All No | GO | Uses existing schema |
| posts/domain-services/build-paginated-response.feature | All No | GO | Uses existing schema |
| posts/domain-services/check-create-permissions.feature | All No | GO | Uses existing schema |
| posts/domain-services/check-update-permissions.feature | All No | GO | Uses existing schema |
| posts/domain-services/filter-response-by-context.feature | All No | GO | Uses existing schema |
| posts/domain-services/force-delete-post.feature | All No | GO | Uses existing schema |
| posts/domain-services/generate-unique-slug.feature | All No | GO | Uses existing schema |
| posts/domain-services/insert-post-record.feature | All No | GO | Uses existing schema |
| posts/domain-services/resolve-list-visibility.feature | All No | GO | Uses existing schema |
| posts/domain-services/resolve-password-protection.feature | All No | GO | Uses existing schema |
| posts/domain-services/resolve-post-access.feature | All No | GO | Uses existing schema |
| posts/domain-services/restore-post.feature | All No | GO | Uses existing schema |
| posts/domain-services/set-post-associations.feature | All No | GO | Uses existing schema |
| posts/domain-services/trash-post.feature | All No | GO | Uses existing schema |
| posts/domain-services/update-post-associations.feature | All No | GO | Uses existing schema |
| posts/domain-services/validate-create-input.feature | All No | GO | Uses existing schema |
| posts/domain-services/validate-update-input.feature | All No | GO | Uses existing schema |
| rendered-blocks/domain-services/check-render-permissions.feature | All No (non-persisting) | GO | Read-only / external API |
| rendered-blocks/domain-services/execute-block-rendering.feature | All No (non-persisting) | GO | Read-only / external API |
| rendered-blocks/domain-services/validate-block-for-rendering.feature | All No (non-persisting) | GO | Read-only / external API |
| search-results/domain-services/build-paginated-search-response.feature | All No (non-persisting) | GO | Read-only / external API |
| search-results/domain-services/execute-search.feature | All No (non-persisting) | GO | Read-only / external API |
| search-results/domain-services/validate-search-input.feature | All No (non-persisting) | GO | Read-only / external API |
| settings/domain-services/apply-settings-update.feature | All No | GO | Uses existing schema |
| settings/domain-services/check-settings-read-permissions.feature | All No | GO | Uses existing schema |
| settings/domain-services/check-settings-write-permissions.feature | All No | GO | Uses existing schema |
| settings/domain-services/read-all-settings.feature | All No | GO | Uses existing schema |
| settings/domain-services/validate-settings-input.feature | All No | GO | Uses existing schema |
| sidebars/domain-services/check-sidebar-list-permissions.feature | All No | GO | Uses existing schema |
| sidebars/domain-services/check-sidebar-read-permissions.feature | All No | GO | Uses existing schema |
| sidebars/domain-services/check-sidebar-update-permissions.feature | All No | GO | Uses existing schema |
| sidebars/domain-services/resolve-sidebar-status.feature | All No | GO | Uses existing schema |
| sidebars/domain-services/retrieve-all-sidebars.feature | All No | GO | Uses existing schema |
| sidebars/domain-services/retrieve-sidebar.feature | All No | GO | Uses existing schema |
| sidebars/domain-services/update-sidebar-widgets.feature | All No | GO | Uses existing schema |
| tags/domain-services/apply-tag-partial-update.feature | All No | GO | Uses existing schema |
| tags/domain-services/apply-tag-query-filters.feature | All No | GO | Uses existing schema |
| tags/domain-services/build-paginated-tag-response.feature | All No | GO | Uses existing schema |
| tags/domain-services/check-create-tag-permissions.feature | All No | GO | Uses existing schema |
| tags/domain-services/check-delete-tag-permissions.feature | All No | GO | Uses existing schema |
| tags/domain-services/check-update-tag-permissions.feature | All No | GO | Uses existing schema |
| tags/domain-services/filter-tag-response-by-context.feature | All No | GO | Uses existing schema |
| tags/domain-services/force-delete-tag.feature | All No | GO | Uses existing schema |
| tags/domain-services/generate-unique-tag-slug.feature | All No | GO | Uses existing schema |
| tags/domain-services/insert-tag-record.feature | All No | GO | Uses existing schema |
| tags/domain-services/resolve-tag-access.feature | All No | GO | Uses existing schema |
| tags/domain-services/resolve-tag-list-visibility.feature | All No | GO | Uses existing schema |
| tags/domain-services/update-tag-slug.feature | All No | GO | Uses existing schema |
| tags/domain-services/validate-create-tag-input.feature | All No | GO | Uses existing schema |
| taxonomies/domain-services/apply-taxonomy-filters.feature | All No | GO | Uses existing schema |
| taxonomies/domain-services/filter-taxonomy-response-by-context.feature | All No | GO | Uses existing schema |
| taxonomies/domain-services/resolve-list-taxonomies-visibility.feature | All No | GO | Uses existing schema |
| taxonomies/domain-services/resolve-taxonomy-access.feature | All No | GO | Uses existing schema |
| taxonomies/domain-services/retrieve-taxonomy.feature | All No | GO | Uses existing schema |
| template-part-revisions/domain-services/build-paginated-revision-list.feature | All No | GO | Uses existing schema |
| template-part-revisions/domain-services/check-delete-revision-permissions.feature | All No | GO | Uses existing schema |
| template-part-revisions/domain-services/check-get-revision-permissions.feature | All No | GO | Uses existing schema |
| template-part-revisions/domain-services/check-list-revision-permissions.feature | All No | GO | Uses existing schema |
| template-part-revisions/domain-services/filter-revision-response-by-context.feature | All No | GO | Uses existing schema |
| template-part-revisions/domain-services/force-delete-revision.feature | All No | GO | Uses existing schema |
| template-part-revisions/domain-services/resolve-parent-template-part.feature | All No | GO | Uses existing schema |
| template-part-revisions/domain-services/resolve-revision-belonging.feature | All No | GO | Uses existing schema |
| template-part-revisions/domain-services/validate-delete-revision-input.feature | All No | GO | Uses existing schema |
| template-parts/domain-services/apply-template-part-update.feature | All No | GO | Uses existing schema |
| template-parts/domain-services/check-create-permissions.feature | All No | GO | Uses existing schema |
| template-parts/domain-services/check-delete-permissions.feature | All No | GO | Uses existing schema |
| template-parts/domain-services/check-get-permissions.feature | All No | GO | Uses existing schema |
| template-parts/domain-services/check-list-permissions.feature | All No | GO | Uses existing schema |
| template-parts/domain-services/check-update-permissions.feature | All No | GO | Uses existing schema |
| template-parts/domain-services/filter-list-response-by-context.feature | All No | GO | Uses existing schema |
| template-parts/domain-services/filter-template-part-response-by-context.feature | All No | GO | Uses existing schema |
| template-parts/domain-services/force-delete-template-part.feature | All No | GO | Uses existing schema |
| template-parts/domain-services/insert-template-part-record.feature | All No | GO | Uses existing schema |
| template-parts/domain-services/merge-and-filter-template-parts.feature | All No | GO | Uses existing schema |
| template-parts/domain-services/resolve-template-part.feature | All No | GO | Uses existing schema |
| template-parts/domain-services/trash-template-part.feature | All No | GO | Uses existing schema |
| template-parts/domain-services/validate-create-input.feature | All No | GO | Uses existing schema |
| template-parts/domain-services/validate-update-existence.feature | All No | GO | Uses existing schema |
| template-revisions/domain-services/build-paginated-revision-list.feature | All No | GO | Uses existing schema |
| template-revisions/domain-services/check-delete-revision-permissions.feature | All No | GO | Uses existing schema |
| template-revisions/domain-services/check-get-revision-permissions.feature | All No | GO | Uses existing schema |
| template-revisions/domain-services/check-list-revision-permissions.feature | All No | GO | Uses existing schema |
| template-revisions/domain-services/filter-revision-response-by-context.feature | All No | GO | Uses existing schema |
| template-revisions/domain-services/force-delete-revision.feature | All No | GO | Uses existing schema |
| template-revisions/domain-services/resolve-parent-template.feature | All No | GO | Uses existing schema |
| template-revisions/domain-services/resolve-revision-belonging.feature | All No | GO | Uses existing schema |
| template-revisions/domain-services/validate-delete-revision-input.feature | All No | GO | Uses existing schema |
| templates/domain-services/apply-template-update.feature | All No | GO | Uses existing schema |
| templates/domain-services/check-create-permissions.feature | All No | GO | Uses existing schema |
| templates/domain-services/check-delete-permissions.feature | All No | GO | Uses existing schema |
| templates/domain-services/check-get-permissions.feature | All No | GO | Uses existing schema |
| templates/domain-services/check-list-permissions.feature | All No | GO | Uses existing schema |
| templates/domain-services/check-update-permissions.feature | All No | GO | Uses existing schema |
| templates/domain-services/filter-list-response-by-context.feature | All No | GO | Uses existing schema |
| templates/domain-services/filter-template-response-by-context.feature | All No | GO | Uses existing schema |
| templates/domain-services/force-delete-template.feature | All No | GO | Uses existing schema |
| templates/domain-services/insert-template-record.feature | All No | GO | Uses existing schema |
| templates/domain-services/merge-and-filter-templates.feature | All No | GO | Uses existing schema |
| templates/domain-services/resolve-template.feature | All No | GO | Uses existing schema |
| templates/domain-services/trash-template.feature | All No | GO | Uses existing schema |
| templates/domain-services/validate-create-input.feature | All No | GO | Uses existing schema |
| templates/domain-services/validate-update-existence.feature | All No | GO | Uses existing schema |
| themes/domain-services/check-get-permissions.feature | All No | GO | Uses existing schema |
| themes/domain-services/check-list-permissions.feature | All No | GO | Uses existing schema |
| themes/domain-services/filter-list-response-by-context.feature | All No | GO | Uses existing schema |
| themes/domain-services/filter-theme-response-by-context.feature | All No | GO | Uses existing schema |
| themes/domain-services/resolve-list-visibility.feature | All No | GO | Uses existing schema |
| themes/domain-services/resolve-theme.feature | All No | GO | Uses existing schema |
| url-details/domain-services/check-get-url-details-permissions.feature | All No (non-persisting) | GO | Read-only / external API |
| url-details/domain-services/fetch-and-parse-url-metadata.feature | All No (non-persisting) | GO | Read-only / external API |
| url-details/domain-services/validate-url-input.feature | All No (non-persisting) | GO | Read-only / external API |
| users/domain-services/apply-user-query-filters.feature | All No | GO | Uses existing schema |
| users/domain-services/apply-user-update.feature | All No | GO | Uses existing schema |
| users/domain-services/build-paginated-user-response.feature | All No | GO | Uses existing schema |
| users/domain-services/check-create-user-permissions.feature | All No | GO | Uses existing schema |
| users/domain-services/check-delete-user-permissions.feature | All No | GO | Uses existing schema |
| users/domain-services/check-get-user-context-permissions.feature | All No | GO | Uses existing schema |
| users/domain-services/check-update-user-permissions.feature | All No | GO | Uses existing schema |
| users/domain-services/filter-user-response-by-context.feature | All No | GO | Uses existing schema |
| users/domain-services/force-delete-user.feature | All No | GO | Uses existing schema |
| users/domain-services/insert-user-record.feature | All No | GO | Uses existing schema |
| users/domain-services/resolve-list-users-visibility.feature | All No | GO | Uses existing schema |
| users/domain-services/resolve-user-access.feature | All No | GO | Uses existing schema |
| users/domain-services/validate-create-user-input.feature | All No | GO | Uses existing schema |
| users/domain-services/validate-update-user-input.feature | All No | GO | Uses existing schema |
| widget-types/domain-services/check-get-widget-type-permissions.feature | All No | GO | Uses existing schema |
| widget-types/domain-services/check-list-widget-types-permissions.feature | All No | GO | Uses existing schema |
| widget-types/domain-services/fetch-all-widget-types.feature | All No | GO | Uses existing schema |
| widget-types/domain-services/fetch-widget-type-by-id.feature | All No | GO | Uses existing schema |
| widgets/domain-services/apply-widget-update.feature | All No | GO | Uses existing schema |
| widgets/domain-services/check-create-widget-permissions.feature | All No | GO | Uses existing schema |
| widgets/domain-services/check-get-widget-permissions.feature | All No | GO | Uses existing schema |
| widgets/domain-services/check-list-widgets-permissions.feature | All No | GO | Uses existing schema |
| widgets/domain-services/check-update-widget-permissions.feature | All No | GO | Uses existing schema |
| widgets/domain-services/deactivate-widget.feature | All No | GO | Uses existing schema |
| widgets/domain-services/fetch-all-widgets.feature | All No | GO | Uses existing schema |
| widgets/domain-services/fetch-widget-by-id.feature | All No | GO | Uses existing schema |
| widgets/domain-services/force-delete-widget.feature | All No | GO | Uses existing schema |
| widgets/domain-services/insert-widget-record.feature | All No | GO | Uses existing schema |
| widgets/domain-services/validate-create-widget-input.feature | All No | GO | Uses existing schema |
| wp-site-health-tests/domain-services/calculate-directory-sizes.feature | All No | GO | Uses site_directory_sizes (exists in DBML) |
| wp-site-health-tests/domain-services/check-directory-sizes-permissions.feature | All No | GO | Uses existing schema |
| wp-site-health-tests/domain-services/check-dotorg-communication-permissions.feature | All No | GO | Uses existing schema |
| wp-site-health-tests/domain-services/check-site-health-permissions.feature | All No | GO | Uses existing schema |
| wp-site-health-tests/domain-services/execute-background-updates-test.feature | All No (execute test) | GO | Runtime test execution |
| wp-site-health-tests/domain-services/execute-dotorg-communication-test.feature | All No (execute test) | GO | Runtime test execution |

---

**Summary**: 399 files analyzed. **GO: 399**. **NO-GO: 0**.

### Notes

- **Non-persisting domains** (24 files): block-directory-items, pattern-directory-items, font-collections, url-details, search-results, rendered-blocks, navigation-fallback — read-only or external API; Phase 1 all No.
- **wp-site-health execute tests** (2 files): Runtime test execution; no DB writes.
- **comment_count** (force-delete-comment, trash-comment, update-post-comment-count): Stored via `post_meta` (meta_key pattern); no schema change required.