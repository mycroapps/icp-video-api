# frozen_string_literal: true

ActiveRecord::Schema[7.1].define(version: 20241026001000) do
  enable_extension "plpgsql"
  enable_extension "pgcrypto"

  create_table "video_jobs", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "input_url", null: false
    t.string "video_identifier", null: false
    t.string "status", default: "pending", null: false
    t.string "duration"
    t.datetime "queued_at"
    t.datetime "started_at"
    t.datetime "finished_at"
    t.jsonb "result_payload"
    t.text "error_message"
    t.string "input_json_path"
    t.string "output_json_path"
    t.string "log_path"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  add_index "video_jobs", "status"
  add_index "video_jobs", "video_identifier", unique: true
end
