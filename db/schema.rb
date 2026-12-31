# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_12_31_000300) do
  create_table "account_documents", force: :cascade do |t|
    t.string "account_id", null: false
    t.index ["account_id"], name: "index_account_documents_on_account_id", unique: true
  end

  create_table "account_reports", force: :cascade do |t|
    t.integer "admin_user_id", null: false
    t.string "request_key", null: false
    t.json "fields", null: false
    t.string "region"
    t.string "ordering", null: false
    t.string "state", default: "queued", null: false
    t.text "result"
    t.datetime "expires_at", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["admin_user_id", "request_key"], name: "index_account_reports_on_admin_user_id_and_request_key", unique: true
    t.index ["admin_user_id"], name: "index_account_reports_on_admin_user_id"
    t.index ["expires_at"], name: "index_account_reports_on_expires_at"
  end

  create_table "accounts", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "lock_version", default: 0, null: false
    t.string "name", null: false
    t.string "plan", null: false
    t.string "region", null: false
    t.string "status", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_accounts_on_name", unique: true
    t.index ["status"], name: "index_accounts_on_status"
  end

  create_table "active_admin_comments", force: :cascade do |t|
    t.integer "author_id"
    t.string "author_type"
    t.text "body"
    t.datetime "created_at", null: false
    t.string "namespace"
    t.integer "resource_id"
    t.string "resource_type"
    t.datetime "updated_at", null: false
    t.index ["author_type", "author_id"], name: "index_active_admin_comments_on_author"
    t.index ["namespace"], name: "index_active_admin_comments_on_namespace"
    t.index ["resource_type", "resource_id"], name: "index_active_admin_comments_on_resource"
  end

  create_table "active_storage_attachments", force: :cascade do |t|
    t.integer "blob_id", null: false
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.integer "record_id", null: false
    t.string "record_type", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.string "content_type"
    t.datetime "created_at", null: false
    t.string "filename", null: false
    t.string "key", null: false
    t.text "metadata"
    t.string "service_name", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.integer "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "admin_users", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.datetime "remember_created_at"
    t.datetime "reset_password_sent_at"
    t.string "reset_password_token"
    t.string "theme_preference", default: "v3", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_admin_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_admin_users_on_reset_password_token", unique: true
  end

  create_table "agent_events", force: :cascade do |t|
    t.integer "agent_run_id", null: false
    t.text "content", null: false
    t.datetime "created_at", null: false
    t.string "kind", null: false
    t.json "metadata", default: {}, null: false
    t.datetime "occurred_at", null: false
    t.integer "progress", default: 0, null: false
    t.integer "sequence", null: false
    t.datetime "updated_at", null: false
    t.index ["agent_run_id", "sequence"], name: "index_agent_events_on_agent_run_id_and_sequence", unique: true
    t.index ["agent_run_id"], name: "index_agent_events_on_agent_run_id"
    t.check_constraint "kind IN ('status', 'response', 'citation', 'result')", name: "agent_events_valid_kind"
    t.check_constraint "progress BETWEEN 0 AND 100", name: "agent_events_progress_range"
  end

  create_table "agent_runs", force: :cascade do |t|
    t.integer "admin_user_id", null: false
    t.datetime "cancel_requested_at"
    t.datetime "created_at", null: false
    t.datetime "finished_at"
    t.integer "progress", default: 0, null: false
    t.string "prompt", null: false
    t.string "public_id", null: false
    t.string "state", default: "queued", null: false
    t.string "summary"
    t.datetime "updated_at", null: false
    t.index ["admin_user_id", "created_at"], name: "index_agent_runs_on_admin_user_id_and_created_at"
    t.index ["admin_user_id"], name: "index_agent_runs_on_admin_user_id"
    t.index ["public_id"], name: "index_agent_runs_on_public_id", unique: true
    t.check_constraint "progress BETWEEN 0 AND 100", name: "agent_runs_progress_range"
    t.check_constraint "state IN ('queued', 'running', 'completed', 'cancelled')", name: "agent_runs_valid_state"
  end

  create_table "architecture_decisions", force: :cascade do |t|
    t.integer "admin_user_id", null: false
    t.integer "predecessor_id"
    t.integer "dependency_id"
    t.string "state", default: "proposed", null: false
    t.text "title", null: false
    t.text "context", null: false
    t.text "direction", null: false
    t.text "alternatives", null: false
    t.text "consequences", null: false
    t.text "invariants", null: false
    t.text "evidence", null: false
    t.text "implementation", null: false
    t.text "tests", null: false
    t.text "documentation", null: false
    t.datetime "accepted_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["admin_user_id"], name: "index_architecture_decisions_on_admin_user_id"
    t.index ["dependency_id"], name: "index_architecture_decisions_on_dependency_id"
    t.index ["predecessor_id"], name: "index_architecture_decisions_on_predecessor_id"
  end

  create_table "audit_profiles", force: :cascade do |t|
    t.integer "admin_user_id", null: false
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.string "plan", null: false
    t.text "preferences", default: "{}", null: false
    t.datetime "updated_at", null: false
    t.index ["admin_user_id"], name: "index_audit_profiles_on_admin_user_id"
  end

  create_table "bulk_region_batches", force: :cascade do |t|
    t.integer "admin_user_id", null: false
    t.datetime "created_at", null: false
    t.string "region", null: false
    t.json "results", default: {}, null: false
    t.json "selection", default: [], null: false
    t.string "state", default: "preview", null: false
    t.datetime "updated_at", null: false
    t.index ["admin_user_id"], name: "index_bulk_region_batches_on_admin_user_id"
  end

  create_table "chat_messages", force: :cascade do |t|
    t.integer "author_id", null: false
    t.text "body", null: false
    t.integer "chat_room_id", null: false
    t.datetime "created_at", null: false
    t.datetime "edited_at"
    t.string "public_id"
    t.integer "reply_to_message_id"
    t.integer "sequence", null: false
    t.datetime "updated_at", null: false
    t.datetime "withdrawn_at"
    t.index ["author_id"], name: "index_chat_messages_on_author_id"
    t.index ["chat_room_id", "sequence"], name: "index_chat_messages_on_chat_room_id_and_sequence", unique: true
    t.index ["chat_room_id"], name: "index_chat_messages_on_chat_room_id"
    t.index ["id", "chat_room_id"], name: "index_chat_messages_on_id_and_chat_room_id", unique: true
    t.index ["public_id"], name: "index_chat_messages_on_public_id", unique: true
    t.index ["reply_to_message_id"], name: "index_chat_messages_on_reply_to_message_id"
    t.check_constraint "length(body) BETWEEN 1 AND 500", name: "chat_messages_body_length"
    t.check_constraint "sequence > 0", name: "chat_messages_positive_sequence"
  end

  create_table "chat_participants", force: :cascade do |t|
    t.integer "admin_user_id"
    t.integer "chat_room_id", null: false
    t.datetime "created_at", null: false
    t.string "display_name", null: false
    t.string "key", null: false
    t.datetime "last_read_at"
    t.integer "last_read_message_id"
    t.boolean "legacy_identity", default: true, null: false
    t.datetime "updated_at", null: false
    t.index ["admin_user_id"], name: "index_chat_participants_on_admin_user_id"
    t.index ["chat_room_id", "admin_user_id"], name: "index_chat_participants_on_chat_room_id_and_admin_user_id", unique: true, where: "admin_user_id IS NOT NULL"
    t.index ["chat_room_id", "key"], name: "index_chat_participants_on_chat_room_id_and_key", unique: true
    t.index ["chat_room_id"], name: "index_chat_participants_on_chat_room_id"
    t.index ["id", "chat_room_id"], name: "index_chat_participants_on_id_and_chat_room_id", unique: true
    t.index ["last_read_message_id"], name: "index_chat_participants_on_last_read_message_id"
    t.check_constraint "(legacy_identity = TRUE AND admin_user_id IS NULL) OR (legacy_identity = FALSE AND admin_user_id IS NOT NULL)", name: "chat_participants_identity_authority"
  end

  create_table "chat_rooms", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "last_activity_at"
    t.string "name", null: false
    t.string "public_id", null: false
    t.integer "realtime_version", default: 0, null: false
    t.string "topic"
    t.datetime "updated_at", null: false
    t.index ["last_activity_at", "id"], name: "index_chat_rooms_on_last_activity_at_and_id"
    t.index ["public_id"], name: "index_chat_rooms_on_public_id", unique: true
    t.check_constraint "realtime_version >= 0", name: "chat_rooms_realtime_version_nonnegative"
    t.check_constraint "topic IS NULL OR length(topic) BETWEEN 1 AND 160", name: "chat_rooms_topic_length"
  end

  create_table "ckeditor_articles", force: :cascade do |t|
    t.integer "admin_user_id", null: false
    t.text "body_html", null: false
    t.datetime "created_at", null: false
    t.integer "lock_version", default: 0, null: false
    t.string "summary"
    t.string "title", null: false
    t.datetime "updated_at", null: false
    t.index ["admin_user_id", "title"], name: "index_ckeditor_articles_on_admin_user_id_and_title"
    t.index ["admin_user_id"], name: "index_ckeditor_articles_on_admin_user_id"
  end

  create_table "contacts", force: :cascade do |t|
    t.integer "account_id", null: false
    t.datetime "created_at", null: false
    t.string "email", null: false
    t.string "first_name", null: false
    t.string "job_title", null: false
    t.string "last_name", null: false
    t.string "relationship_role", null: false
    t.datetime "updated_at", null: false
    t.index ["account_id", "last_name", "first_name"], name: "index_contacts_on_account_id_and_last_name_and_first_name"
    t.index ["account_id", "relationship_role"], name: "index_contacts_on_account_id_and_relationship_role"
    t.index ["account_id"], name: "index_contacts_on_account_id"
    t.index ["email"], name: "index_contacts_on_email", unique: true
  end

  create_table "content_blocks", force: :cascade do |t|
    t.string "block_type", null: false
    t.text "body", null: false
    t.integer "content_document_id", null: false
    t.datetime "created_at", null: false
    t.integer "position", null: false
    t.datetime "updated_at", null: false
    t.index ["content_document_id", "position"], name: "index_content_blocks_on_content_document_id_and_position", unique: true
    t.index ["content_document_id"], name: "index_content_blocks_on_content_document_id"
  end

  create_table "content_documents", force: :cascade do |t|
    t.integer "admin_user_id", null: false
    t.datetime "created_at", null: false
    t.integer "lock_version", default: 0, null: false
    t.string "title", null: false
    t.datetime "updated_at", null: false
    t.index ["admin_user_id"], name: "index_content_documents_on_admin_user_id"
  end

  create_table "csv_import_rows", force: :cascade do |t|
    t.integer "contact_id"
    t.datetime "created_at", null: false
    t.integer "csv_import_id", null: false
    t.text "error"
    t.integer "row_number", null: false
    t.string "status", default: "pending", null: false
    t.datetime "updated_at", null: false
    t.index ["contact_id"], name: "index_csv_import_rows_on_contact_id"
    t.index ["csv_import_id", "row_number"], name: "index_csv_import_rows_on_csv_import_id_and_row_number", unique: true
    t.index ["csv_import_id"], name: "index_csv_import_rows_on_csv_import_id"
  end

  create_table "csv_imports", force: :cascade do |t|
    t.integer "admin_user_id", null: false
    t.datetime "confirmed_at"
    t.datetime "created_at", null: false
    t.text "errors_json", default: "[]", null: false
    t.integer "failed_rows", default: 0, null: false
    t.integer "imported_rows", default: 0, null: false
    t.text "mappings_json", default: "{}", null: false
    t.integer "processed_rows", default: 0, null: false
    t.integer "row_count", default: 0, null: false
    t.string "status", default: "draft", null: false
    t.string "token", null: false
    t.datetime "updated_at", null: false
    t.index ["admin_user_id"], name: "index_csv_imports_on_admin_user_id"
    t.index ["token"], name: "index_csv_imports_on_token", unique: true
  end

  create_table "daily_metrics", force: :cascade do |t|
    t.integer "account_id", null: false
    t.integer "active_users", default: 0, null: false
    t.datetime "created_at", null: false
    t.integer "error_count", default: 0, null: false
    t.integer "p95_ms", default: 0, null: false
    t.date "recorded_on", null: false
    t.integer "request_count", default: 0, null: false
    t.integer "revenue_cents", default: 0, null: false
    t.datetime "updated_at", null: false
    t.index ["account_id", "recorded_on"], name: "index_daily_metrics_on_account_id_and_recorded_on", unique: true
    t.index ["account_id"], name: "index_daily_metrics_on_account_id"
    t.index ["recorded_on"], name: "index_daily_metrics_on_recorded_on"
  end

  create_table "handoff_events", force: :cascade do |t|
    t.string "action", null: false
    t.string "actor", null: false
    t.string "command_id", null: false
    t.datetime "created_at", null: false
    t.text "evidence", null: false
    t.integer "handoff_item_id", null: false
    t.integer "sequence", null: false
    t.datetime "updated_at", null: false
    t.index ["handoff_item_id", "command_id"], name: "index_handoff_events_on_handoff_item_id_and_command_id", unique: true
    t.index ["handoff_item_id", "sequence"], name: "index_handoff_events_on_handoff_item_id_and_sequence", unique: true
    t.index ["handoff_item_id"], name: "index_handoff_events_on_handoff_item_id"
  end

  create_table "handoff_items", force: :cascade do |t|
    t.integer "admin_user_id", null: false
    t.datetime "created_at", null: false
    t.integer "lock_version", default: 0, null: false
    t.integer "progress", default: 0, null: false
    t.string "public_id", null: false
    t.string "state", default: "human", null: false
    t.string "title", null: false
    t.datetime "updated_at", null: false
    t.index ["admin_user_id"], name: "index_handoff_items_on_admin_user_id"
    t.index ["public_id"], name: "index_handoff_items_on_public_id", unique: true
    t.check_constraint "progress BETWEEN 0 AND 100", name: "handoff_items_progress"
    t.check_constraint "state IN ('human', 'agent', 'approval', 'completed', 'cancelled')", name: "handoff_items_state"
  end

  create_table "hierarchy_nodes", force: :cascade do |t|
    t.integer "admin_user_id", null: false
    t.string "ancestry", default: "/", null: false
    t.integer "ancestry_depth", default: 0, null: false
    t.datetime "created_at", null: false
    t.integer "lock_version", default: 0, null: false
    t.integer "position", default: 0, null: false
    t.string "title", null: false
    t.datetime "updated_at", null: false
    t.index ["admin_user_id", "ancestry", "position"], name: "idx_on_admin_user_id_ancestry_position_3cc0d07b3f"
    t.index ["admin_user_id"], name: "index_hierarchy_nodes_on_admin_user_id"
    t.index ["ancestry"], name: "index_hierarchy_nodes_on_ancestry"
  end

  create_table "image_annotations", force: :cascade do |t|
    t.integer "admin_user_id", null: false
    t.datetime "created_at", null: false
    t.json "edit_specification", default: {"brightness" => 1.0, "contrast" => 1.0, "crop_height" => 1.0, "crop_width" => 1.0, "crop_x" => 0.0, "crop_y" => 0.0, "flip_x" => false, "flip_y" => false, "grayscale" => false, "rotation" => 0, "saturation" => 1.0, "sepia" => false}, null: false
    t.decimal "focal_x", precision: 6, scale: 5, default: "0.5", null: false
    t.decimal "focal_y", precision: 6, scale: 5, default: "0.5", null: false
    t.string "label", default: "Subject", null: false
    t.decimal "region_height", precision: 6, scale: 5
    t.decimal "region_width", precision: 6, scale: 5
    t.decimal "region_x", precision: 6, scale: 5
    t.decimal "region_y", precision: 6, scale: 5
    t.integer "showcase_asset_id", null: false
    t.datetime "updated_at", null: false
    t.index ["admin_user_id", "showcase_asset_id"], name: "index_image_annotations_on_admin_user_id_and_showcase_asset_id", unique: true
    t.index ["admin_user_id"], name: "index_image_annotations_on_admin_user_id"
    t.index ["showcase_asset_id"], name: "index_image_annotations_on_showcase_asset_id"
  end

  create_table "integration_receipts", force: :cascade do |t|
    t.integer "admin_user_id", null: false
    t.string "request_key", null: false
    t.string "scenario", null: false
    t.string "state", null: false
    t.integer "attempt", default: 0, null: false
    t.integer "tick", default: 0, null: false
    t.integer "retry_at"
    t.integer "last_sequence", default: 0, null: false
    t.json "events", default: [], null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["admin_user_id", "scenario", "request_key"], name: "idx_on_admin_user_id_scenario_request_key_e63f9bde32", unique: true
    t.index ["admin_user_id"], name: "index_integration_receipts_on_admin_user_id"
  end

  create_table "material_spheres", force: :cascade do |t|
    t.integer "admin_user_id", null: false
    t.datetime "created_at", null: false
    t.string "finish", default: "candy-red", null: false
    t.integer "lock_version", default: 0, null: false
    t.string "name", null: false
    t.datetime "updated_at", null: false
    t.index ["admin_user_id"], name: "index_material_spheres_on_admin_user_id"
  end

  create_table "message_attachments", force: :cascade do |t|
    t.integer "chat_room_id", null: false
    t.datetime "created_at", null: false
    t.integer "message_id", null: false
    t.string "public_id", null: false
    t.datetime "updated_at", null: false
    t.index ["chat_room_id"], name: "index_message_attachments_on_chat_room_id"
    t.index ["message_id"], name: "index_message_attachments_on_message_id", unique: true
    t.index ["public_id"], name: "index_message_attachments_on_public_id", unique: true
  end

  create_table "message_dispositions", force: :cascade do |t|
    t.integer "chat_room_id", null: false
    t.datetime "created_at", null: false
    t.string "kind", null: false
    t.integer "membership_id", null: false
    t.integer "message_id", null: false
    t.datetime "updated_at", null: false
    t.index ["chat_room_id"], name: "index_message_dispositions_on_chat_room_id"
    t.index ["membership_id"], name: "index_message_dispositions_on_membership_id"
    t.index ["message_id", "membership_id"], name: "index_message_dispositions_on_message_and_membership", unique: true
    t.index ["message_id"], name: "index_message_dispositions_on_message_id"
    t.check_constraint "kind IN ('like', 'dislike', 'question')", name: "message_dispositions_kind"
  end

  create_table "message_mentions", force: :cascade do |t|
    t.integer "chat_room_id", null: false
    t.datetime "created_at", null: false
    t.string "mention_text", null: false
    t.integer "mentioned_membership_id", null: false
    t.integer "message_id", null: false
    t.datetime "updated_at", null: false
    t.index ["chat_room_id"], name: "index_message_mentions_on_chat_room_id"
    t.index ["mentioned_membership_id"], name: "index_message_mentions_on_mentioned_membership_id"
    t.index ["message_id", "mentioned_membership_id"], name: "index_message_mentions_on_message_and_membership", unique: true
    t.index ["message_id"], name: "index_message_mentions_on_message_id"
    t.check_constraint "length(mention_text) BETWEEN 2 AND 81", name: "message_mentions_text_length"
  end

  create_table "noticed_events", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "notifications_count", default: 0, null: false
    t.json "params", default: {}, null: false
    t.integer "record_id"
    t.string "record_type"
    t.string "type", null: false
    t.datetime "updated_at", null: false
    t.index ["record_type", "record_id"], name: "index_noticed_events_on_record"
  end

  create_table "noticed_notifications", force: :cascade do |t|
    t.string "attention_kind", default: "fyi", null: false
    t.datetime "created_at", null: false
    t.datetime "dismissed_at"
    t.integer "event_id", null: false
    t.integer "lock_version", default: 0, null: false
    t.string "priority", default: "normal", null: false
    t.datetime "read_at"
    t.integer "recipient_id", null: false
    t.string "recipient_type", null: false
    t.datetime "seen_at"
    t.datetime "snoozed_until"
    t.string "type", null: false
    t.datetime "updated_at", null: false
    t.index ["event_id"], name: "index_noticed_notifications_on_event_id"
    t.index ["recipient_type", "recipient_id", "attention_kind", "priority"], name: "index_noticed_notifications_on_recipient_kind_priority"
    t.index ["recipient_type", "recipient_id", "dismissed_at", "snoozed_until", "read_at"], name: "index_noticed_notifications_on_recipient_attention"
    t.index ["recipient_type", "recipient_id"], name: "index_noticed_notifications_on_recipient"
    t.check_constraint "attention_kind IN ('fyi', 'requires_action')", name: "noticed_notifications_attention_kind"
    t.check_constraint "priority IN ('normal', 'high')", name: "noticed_notifications_priority"
  end

  create_table "onboarding_drafts", force: :cascade do |t|
    t.string "account_kind", default: "standard", null: false
    t.integer "admin_user_id", null: false
    t.string "company_name", default: "", null: false
    t.string "compliance_contact", default: "", null: false
    t.string "contact_email", default: "", null: false
    t.datetime "created_at", null: false
    t.integer "current_step", default: 1, null: false
    t.integer "lock_version", default: 0, null: false
    t.string "status", default: "draft", null: false
    t.datetime "submitted_at"
    t.datetime "updated_at", null: false
    t.index ["admin_user_id", "status"], name: "index_onboarding_drafts_on_admin_user_id_and_status"
    t.index ["admin_user_id"], name: "index_onboarding_drafts_on_admin_user_id"
    t.check_constraint "current_step BETWEEN 1 AND 3", name: "onboarding_drafts_step"
    t.check_constraint "status IN ('draft', 'submitted')", name: "onboarding_drafts_status"
  end

  create_table "operation_events", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "error"
    t.string "idempotency_key", null: false
    t.string "message", null: false
    t.datetime "occurred_at", null: false
    t.integer "operation_id", null: false
    t.integer "progress", null: false
    t.string "result"
    t.integer "sequence", null: false
    t.string "state", null: false
    t.datetime "updated_at", null: false
    t.index ["idempotency_key"], name: "index_operation_events_on_idempotency_key", unique: true
    t.index ["operation_id", "sequence"], name: "index_operation_events_on_operation_id_and_sequence", unique: true
    t.index ["operation_id"], name: "index_operation_events_on_operation_id"
    t.check_constraint "progress BETWEEN 0 AND 100", name: "operation_events_progress_range"
    t.check_constraint "state IN ('queued', 'running', 'completed', 'failed', 'cancelled')", name: "operation_events_valid_state"
  end

  create_table "operations", force: :cascade do |t|
    t.integer "admin_user_id", null: false
    t.string "cancel_idempotency_key"
    t.datetime "cancel_requested_at"
    t.datetime "claim_expires_at"
    t.integer "claim_generation", default: 0, null: false
    t.string "claim_key"
    t.datetime "created_at", null: false
    t.string "error"
    t.datetime "finished_at"
    t.string "kind", default: "successful_demo", null: false
    t.integer "lock_version", default: 0, null: false
    t.string "message", default: "Waiting for a worker", null: false
    t.integer "progress", default: 0, null: false
    t.string "public_id", null: false
    t.string "request_idempotency_key"
    t.string "result"
    t.integer "retry_of_id"
    t.datetime "started_at"
    t.string "state", default: "queued", null: false
    t.datetime "updated_at", null: false
    t.index ["admin_user_id", "created_at"], name: "index_operations_on_admin_user_id_and_created_at"
    t.index ["admin_user_id", "request_idempotency_key"], name: "index_operations_on_admin_user_id_and_request_idempotency_key", unique: true, where: "request_idempotency_key IS NOT NULL"
    t.index ["admin_user_id"], name: "index_operations_on_admin_user_id"
    t.index ["claim_key"], name: "index_operations_on_claim_key", unique: true, where: "claim_key IS NOT NULL"
    t.index ["public_id"], name: "index_operations_on_public_id", unique: true
    t.index ["retry_of_id"], name: "index_operations_on_retry_of_id"
    t.check_constraint "(claim_key IS NULL AND claim_expires_at IS NULL) OR (claim_key IS NOT NULL AND claim_expires_at IS NOT NULL)", name: "operations_claim_lease_complete"
    t.check_constraint "claim_generation >= 0", name: "operations_claim_generation_nonnegative"
    t.check_constraint "kind IN ('successful_demo', 'failing_demo')", name: "operations_valid_kind"
    t.check_constraint "progress BETWEEN 0 AND 100", name: "operations_progress_range"
    t.check_constraint "state IN ('queued', 'running', 'completed', 'failed', 'cancelled')", name: "operations_valid_state"
  end

  create_table "preview_messages", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "html_body", null: false
    t.string "recipient", null: false
    t.string "sender", null: false
    t.string "subject", null: false
    t.text "text_body", null: false
    t.datetime "updated_at", null: false
  end

  create_table "reversible_change_events", force: :cascade do |t|
    t.integer "admin_user_id", null: false
    t.datetime "created_at", null: false
    t.string "from_value", null: false
    t.string "kind", null: false
    t.integer "reversible_change_id", null: false
    t.string "to_value", null: false
    t.datetime "updated_at", null: false
    t.index ["admin_user_id"], name: "index_reversible_change_events_on_admin_user_id"
    t.index ["reversible_change_id", "kind"], name: "idx_on_reversible_change_id_kind_df7e600650", unique: true
    t.index ["reversible_change_id"], name: "index_reversible_change_events_on_reversible_change_id"
  end

  create_table "reversible_changes", force: :cascade do |t|
    t.integer "account_id", null: false
    t.integer "admin_user_id", null: false
    t.string "after_value", null: false
    t.integer "applied_lock_version", null: false
    t.string "before_value", null: false
    t.datetime "created_at", null: false
    t.datetime "expires_at", null: false
    t.string "request_key", null: false
    t.datetime "undone_at"
    t.datetime "updated_at", null: false
    t.index ["account_id"], name: "index_reversible_changes_on_account_id"
    t.index ["admin_user_id", "request_key"], name: "index_reversible_changes_on_admin_user_id_and_request_key", unique: true
    t.index ["admin_user_id"], name: "index_reversible_changes_on_admin_user_id"
  end

  create_table "saved_messages", force: :cascade do |t|
    t.integer "chat_room_id", null: false
    t.datetime "created_at", null: false
    t.integer "membership_id", null: false
    t.integer "message_id", null: false
    t.datetime "updated_at", null: false
    t.index ["chat_room_id"], name: "index_saved_messages_on_chat_room_id"
    t.index ["membership_id", "created_at", "id"], name: "index_saved_messages_on_membership_created_at_and_id"
    t.index ["membership_id", "message_id"], name: "index_saved_messages_on_membership_and_message", unique: true
    t.index ["membership_id"], name: "index_saved_messages_on_membership_id"
    t.index ["message_id"], name: "index_saved_messages_on_message_id"
  end

  create_table "saved_views", force: :cascade do |t|
    t.integer "admin_user_id", null: false
    t.datetime "created_at", null: false
    t.boolean "default_view", default: false, null: false
    t.json "definition", default: {}, null: false
    t.boolean "favorite", default: false, null: false
    t.integer "lock_version", default: 0, null: false
    t.string "name", null: false
    t.datetime "updated_at", null: false
    t.index ["admin_user_id", "name"], name: "index_saved_views_on_admin_user_id_and_name", unique: true
    t.index ["admin_user_id"], name: "index_saved_views_on_admin_user_id"
    t.index ["admin_user_id"], name: "index_saved_views_one_default_per_owner", unique: true, where: "default_view = 1"
  end

  create_table "schedule_events", force: :cascade do |t|
    t.integer "admin_user_id", null: false
    t.datetime "created_at", null: false
    t.datetime "ends_at", null: false
    t.string "location"
    t.integer "lock_version", default: 0, null: false
    t.text "notes"
    t.datetime "starts_at", null: false
    t.string "time_zone", null: false
    t.string "title", null: false
    t.datetime "updated_at", null: false
    t.index ["admin_user_id", "starts_at", "ends_at"], name: "idx_on_admin_user_id_starts_at_ends_at_e1be735638"
    t.index ["admin_user_id"], name: "index_schedule_events_on_admin_user_id"
    t.check_constraint "ends_at > starts_at", name: "schedule_events_positive_duration"
  end

  create_table "scheduled_messages", force: :cascade do |t|
    t.integer "admin_user_id", null: false
    t.integer "attempt_count", default: 0, null: false
    t.text "body", null: false
    t.datetime "cancelled_at"
    t.integer "chat_room_id", null: false
    t.datetime "created_at", null: false
    t.datetime "delivered_at"
    t.integer "delivered_message_id"
    t.string "delivery_public_id", null: false
    t.datetime "failed_at"
    t.string "failure_code"
    t.string "failure_detail"
    t.datetime "last_attempted_at"
    t.string "public_id", null: false
    t.integer "schedule_revision", default: 0, null: false
    t.datetime "scheduled_for", null: false
    t.string "state", default: "pending", null: false
    t.datetime "updated_at", null: false
    t.index ["admin_user_id", "state", "scheduled_for"], name: "index_scheduled_messages_on_author_state_and_time"
    t.index ["admin_user_id"], name: "index_scheduled_messages_on_admin_user_id"
    t.index ["chat_room_id"], name: "index_scheduled_messages_on_chat_room_id"
    t.index ["delivered_message_id"], name: "index_scheduled_messages_on_delivered_message_id", unique: true
    t.index ["delivery_public_id"], name: "index_scheduled_messages_on_delivery_public_id", unique: true
    t.index ["public_id"], name: "index_scheduled_messages_on_public_id", unique: true
    t.check_constraint "(state = 'pending' AND delivered_message_id IS NULL AND delivered_at IS NULL AND cancelled_at IS NULL AND failed_at IS NULL AND failure_code IS NULL AND failure_detail IS NULL) OR (state = 'delivered' AND delivered_message_id IS NOT NULL AND delivered_at IS NOT NULL AND cancelled_at IS NULL AND failed_at IS NULL AND failure_code IS NULL AND failure_detail IS NULL) OR (state = 'cancelled' AND delivered_message_id IS NULL AND delivered_at IS NULL AND cancelled_at IS NOT NULL AND failed_at IS NULL AND failure_code IS NULL AND failure_detail IS NULL) OR (state = 'failed' AND delivered_message_id IS NULL AND delivered_at IS NULL AND cancelled_at IS NULL AND failed_at IS NOT NULL AND failure_code IS NOT NULL)", name: "scheduled_messages_terminal_evidence"
    t.check_constraint "attempt_count >= 0", name: "scheduled_messages_attempt_count"
    t.check_constraint "length(body) BETWEEN 1 AND 500", name: "scheduled_messages_body_length"
    t.check_constraint "schedule_revision >= 0", name: "scheduled_messages_schedule_revision"
    t.check_constraint "state != 'cancelled' OR cancelled_at IS NOT NULL", name: "scheduled_messages_cancelled_state"
    t.check_constraint "state != 'delivered' OR (delivered_message_id IS NOT NULL AND delivered_at IS NOT NULL)", name: "scheduled_messages_delivered_state"
    t.check_constraint "state != 'failed' OR (failed_at IS NOT NULL AND failure_code IS NOT NULL)", name: "scheduled_messages_failed_state"
    t.check_constraint "state IN ('pending', 'delivered', 'cancelled', 'failed')", name: "scheduled_messages_state"
  end

  create_table "showcase_article_documents", force: :cascade do |t|
    t.string "showcase_article_id", null: false
    t.index ["showcase_article_id"], name: "index_showcase_article_documents_on_showcase_article_id", unique: true
  end

  create_table "showcase_articles", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "editor_state", null: false
    t.integer "lock_version", default: 0, null: false
    t.text "rendered_html", null: false
    t.string "summary"
    t.string "title", null: false
    t.datetime "updated_at", null: false
    t.index ["title"], name: "index_showcase_articles_on_title"
  end

  create_table "showcase_assets", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "title", null: false
    t.datetime "updated_at", null: false
    t.index ["title"], name: "index_showcase_assets_on_title"
  end

  create_table "showcase_locations", force: :cascade do |t|
    t.string "category", null: false
    t.datetime "created_at", null: false
    t.decimal "latitude", precision: 9, scale: 6, null: false
    t.decimal "longitude", precision: 9, scale: 6, null: false
    t.string "name", null: false
    t.string "summary", null: false
    t.datetime "updated_at", null: false
    t.index ["latitude", "longitude"], name: "index_showcase_locations_on_latitude_and_longitude"
    t.check_constraint "latitude BETWEEN -90 AND 90", name: "showcase_locations_latitude_range"
    t.check_constraint "longitude BETWEEN -180 AND 180", name: "showcase_locations_longitude_range"
  end

  create_table "social_connections", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "label", null: false
    t.integer "person_a_id", null: false
    t.integer "person_b_id", null: false
    t.datetime "updated_at", null: false
    t.index ["person_a_id", "person_b_id"], name: "index_social_connections_on_person_a_id_and_person_b_id", unique: true
    t.index ["person_a_id"], name: "index_social_connections_on_person_a_id"
    t.index ["person_b_id"], name: "index_social_connections_on_person_b_id"
    t.check_constraint "person_a_id < person_b_id", name: "social_connections_canonical_order"
  end

  create_table "social_people", force: :cascade do |t|
    t.integer "admin_user_id", null: false
    t.datetime "created_at", null: false
    t.string "headline", null: false
    t.string "name", null: false
    t.datetime "updated_at", null: false
    t.index ["admin_user_id", "name"], name: "index_social_people_on_admin_user_id_and_name", unique: true
    t.index ["admin_user_id"], name: "index_social_people_on_admin_user_id"
  end

  create_table "telemetry_request_samples", force: :cascade do |t|
    t.float "duration_ms", null: false
    t.datetime "occurred_at", null: false
    t.integer "status", null: false
    t.index ["occurred_at"], name: "index_telemetry_request_samples_on_occurred_at"
    t.check_constraint "duration_ms >= 0", name: "telemetry_duration_nonnegative"
    t.check_constraint "status BETWEEN 100 AND 599", name: "telemetry_valid_status"
  end

  create_table "terminal_executions", force: :cascade do |t|
    t.integer "admin_user_id", null: false
    t.datetime "cancel_requested_at"
    t.string "command_key", null: false
    t.datetime "created_at", null: false
    t.string "display_command", null: false
    t.datetime "finished_at"
    t.string "idempotency_key", null: false
    t.integer "lock_version", default: 0, null: false
    t.string "public_id", null: false
    t.datetime "started_at"
    t.string "state", default: "queued", null: false
    t.datetime "updated_at", null: false
    t.index ["admin_user_id", "created_at"], name: "index_terminal_executions_on_admin_user_id_and_created_at"
    t.index ["admin_user_id", "idempotency_key"], name: "index_terminal_executions_on_admin_user_id_and_idempotency_key", unique: true
    t.index ["admin_user_id"], name: "index_terminal_executions_on_admin_user_id"
    t.index ["public_id"], name: "index_terminal_executions_on_public_id", unique: true
    t.check_constraint "state IN ('queued', 'running', 'completed', 'failed', 'cancelled')", name: "terminal_executions_valid_state"
  end

  create_table "terminal_outputs", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "occurred_at", null: false
    t.integer "sequence", null: false
    t.string "stream", null: false
    t.integer "terminal_execution_id", null: false
    t.string "text", null: false
    t.datetime "updated_at", null: false
    t.index ["terminal_execution_id", "sequence"], name: "index_terminal_outputs_on_terminal_execution_id_and_sequence", unique: true
    t.index ["terminal_execution_id"], name: "index_terminal_outputs_on_terminal_execution_id"
    t.check_constraint "length(text) BETWEEN 1 AND 500", name: "terminal_outputs_text_length"
    t.check_constraint "stream IN ('stdout', 'stderr', 'system')", name: "terminal_outputs_valid_stream"
  end

  create_table "tiny_mce_articles", force: :cascade do |t|
    t.integer "admin_user_id", null: false
    t.text "body_html", null: false
    t.datetime "created_at", null: false
    t.integer "lock_version", default: 0, null: false
    t.string "summary"
    t.string "title", null: false
    t.datetime "updated_at", null: false
    t.index ["admin_user_id", "title"], name: "index_tiny_mce_articles_on_admin_user_id_and_title"
    t.index ["admin_user_id"], name: "index_tiny_mce_articles_on_admin_user_id"
  end

  create_table "versions", force: :cascade do |t|
    t.datetime "created_at"
    t.string "event", null: false
    t.integer "item_id", null: false
    t.string "item_type", null: false
    t.text "object"
    t.text "object_changes"
    t.string "whodunnit"
    t.index ["item_type", "item_id"], name: "index_versions_on_item_type_and_item_id"
  end

  create_table "workflow_items", force: :cascade do |t|
    t.text "context"
    t.datetime "created_at", null: false
    t.integer "position", null: false
    t.string "state", null: false
    t.string "title", null: false
    t.datetime "updated_at", null: false
    t.index ["state", "position"], name: "index_workflow_items_on_state_and_position"
    t.check_constraint "position >= 0", name: "workflow_items_nonnegative_position"
    t.check_constraint "state IN ('backlog', 'ready', 'in_progress', 'review', 'done')", name: "workflow_items_valid_state"
  end

  add_foreign_key "account_reports", "admin_users"
  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "agent_events", "agent_runs"
  add_foreign_key "agent_runs", "admin_users"
  add_foreign_key "architecture_decisions", "admin_users"
  add_foreign_key "architecture_decisions", "architecture_decisions", column: "dependency_id"
  add_foreign_key "architecture_decisions", "architecture_decisions", column: "predecessor_id"
  add_foreign_key "audit_profiles", "admin_users"
  add_foreign_key "bulk_region_batches", "admin_users"
  add_foreign_key "chat_messages", "chat_messages", column: ["reply_to_message_id", "chat_room_id"], primary_key: ["id", "chat_room_id"]
  add_foreign_key "chat_messages", "chat_participants", column: ["author_id", "chat_room_id"], primary_key: ["id", "chat_room_id"]
  add_foreign_key "chat_messages", "chat_rooms"
  add_foreign_key "chat_participants", "admin_users"
  add_foreign_key "chat_participants", "chat_messages", column: ["last_read_message_id", "chat_room_id"], primary_key: ["id", "chat_room_id"]
  add_foreign_key "chat_participants", "chat_rooms"
  add_foreign_key "ckeditor_articles", "admin_users"
  add_foreign_key "contacts", "accounts"
  add_foreign_key "content_blocks", "content_documents", on_delete: :cascade
  add_foreign_key "content_documents", "admin_users"
  add_foreign_key "csv_import_rows", "contacts"
  add_foreign_key "csv_import_rows", "csv_imports"
  add_foreign_key "csv_imports", "admin_users"
  add_foreign_key "daily_metrics", "accounts"
  add_foreign_key "handoff_events", "handoff_items"
  add_foreign_key "handoff_items", "admin_users"
  add_foreign_key "hierarchy_nodes", "admin_users"
  add_foreign_key "image_annotations", "admin_users"
  add_foreign_key "image_annotations", "showcase_assets"
  add_foreign_key "integration_receipts", "admin_users", on_delete: :cascade
  add_foreign_key "material_spheres", "admin_users"
  add_foreign_key "message_attachments", "chat_messages", column: ["message_id", "chat_room_id"], primary_key: ["id", "chat_room_id"]
  add_foreign_key "message_dispositions", "chat_messages", column: ["message_id", "chat_room_id"], primary_key: ["id", "chat_room_id"]
  add_foreign_key "message_dispositions", "chat_participants", column: ["membership_id", "chat_room_id"], primary_key: ["id", "chat_room_id"]
  add_foreign_key "message_mentions", "chat_messages", column: ["message_id", "chat_room_id"], primary_key: ["id", "chat_room_id"]
  add_foreign_key "message_mentions", "chat_participants", column: ["mentioned_membership_id", "chat_room_id"], primary_key: ["id", "chat_room_id"]
  add_foreign_key "noticed_notifications", "noticed_events", column: "event_id"
  add_foreign_key "onboarding_drafts", "admin_users"
  add_foreign_key "operation_events", "operations"
  add_foreign_key "operations", "admin_users"
  add_foreign_key "operations", "operations", column: "retry_of_id"
  add_foreign_key "reversible_change_events", "admin_users"
  add_foreign_key "reversible_change_events", "reversible_changes"
  add_foreign_key "reversible_changes", "accounts"
  add_foreign_key "reversible_changes", "admin_users"
  add_foreign_key "saved_messages", "chat_messages", column: ["message_id", "chat_room_id"], primary_key: ["id", "chat_room_id"], on_delete: :cascade
  add_foreign_key "saved_messages", "chat_participants", column: ["membership_id", "chat_room_id"], primary_key: ["id", "chat_room_id"], on_delete: :cascade
  add_foreign_key "saved_views", "admin_users"
  add_foreign_key "schedule_events", "admin_users"
  add_foreign_key "scheduled_messages", "admin_users"
  add_foreign_key "scheduled_messages", "chat_messages", column: ["delivered_message_id", "chat_room_id"], primary_key: ["id", "chat_room_id"]
  add_foreign_key "scheduled_messages", "chat_rooms"
  add_foreign_key "social_connections", "social_people", column: "person_a_id", on_delete: :cascade
  add_foreign_key "social_connections", "social_people", column: "person_b_id", on_delete: :cascade
  add_foreign_key "social_people", "admin_users"
  add_foreign_key "terminal_executions", "admin_users"
  add_foreign_key "terminal_outputs", "terminal_executions"
  add_foreign_key "tiny_mce_articles", "admin_users"

  # Virtual tables defined in this database.
  # Note that virtual tables may not work with other database engines. Be careful if changing database.
  create_virtual_table "account_documents_fts", "fts5", ["name", "tokenize='trigram'"]
  create_virtual_table "showcase_article_documents_fts", "fts5", ["title", "summary", "tokenize='trigram'"]
end
