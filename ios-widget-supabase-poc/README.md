# Supabase Widget Smoke Test

This folder contains a minimal iOS WidgetKit proof of concept for testing whether the widget extension can talk directly to Supabase without App Groups.

## Setup

1. Run `../supabase/widget_test.sql` in the Supabase SQL editor.
2. Replace `WidgetSupabaseConfig.projectURL` and `WidgetSupabaseConfig.anonKey` in `WidgetSupabaseConfig.swift`.
3. Add `WidgetSupabaseConfig.swift` and `SupabaseWidgetSmokeTest.swift` to the widget extension target in Xcode.
4. In the widget timeline provider, call `SupabaseWidgetSmokeTestClient.fetchLatestMessage()` and display the returned `message`.
5. For an iOS 17+ interactive widget, wire `AcknowledgeWidgetTestIntent(rowID:)` to a widget `Button` to test server updates from the widget.

## Expected result

- The widget fetches `Hello from Supabase widget smoke test` from Supabase.
- Tapping the interactive-widget button can set `acknowledged = true` on the server.
- The main app can also fetch the same table and will see the updated server value.

## Production notes

The SQL policies in this smoke test intentionally allow anonymous reads and updates so the widget can be tested quickly. Do not use those policies for private production task data. Replace them with authenticated, user-scoped Row Level Security or a restricted Edge Function before shipping.
