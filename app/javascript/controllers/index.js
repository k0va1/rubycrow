import { application } from "./application"

import SubscriberCountController from "./subscriber_count_controller"
application.register("subscriber-count", SubscriberCountController)

import ScrollRevealController from "./scroll_reveal_controller"
application.register("scroll-reveal", ScrollRevealController)

import LiveFeedController from "./live_feed_controller"
application.register("live-feed", LiveFeedController)

import CounterAnimationController from "./counter_animation_controller"
application.register("counter-animation", CounterAnimationController)

import NavbarController from "./navbar_controller"
application.register("navbar", NavbarController)

import ThemeController from "./theme_controller"
application.register("theme", ThemeController)

import AdminThemeController from "./admin_theme_controller"
application.register("admin-theme", AdminThemeController)

import AutoSubmitController from "./auto_submit_controller"
application.register("auto-submit", AutoSubmitController)

import NestedFormController from "./nested_form_controller"
application.register("nested-form", NestedFormController)

import SortableController from "./sortable_controller"
application.register("sortable", SortableController)

import SearchFormController from "./search_form_controller"
application.register("search-form", SearchFormController)

import LinkableSelectorController from "./linkable_selector_controller"
application.register("linkable-selector", LinkableSelectorController)

import LinkableAutofillController from "./linkable_autofill_controller"
application.register("linkable-autofill", LinkableAutofillController)

import ReviewShortcutsController from "./review_shortcuts_controller"
application.register("review-shortcuts", ReviewShortcutsController)
