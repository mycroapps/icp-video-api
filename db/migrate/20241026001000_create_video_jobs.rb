# frozen_string_literal: true

class CreateVideoJobs < ActiveRecord::Migration[7.1]
  def change
    create_table :video_jobs, id: :uuid do |t|
      t.string :input_url, null: false
      t.string :video_identifier, null: false
      t.string :status, null: false, default: 'pending'
      t.string :duration
      t.datetime :queued_at
      t.datetime :started_at
      t.datetime :finished_at
      t.jsonb :result_payload
      t.text :error_message
      t.string :input_json_path
      t.string :output_json_path
      t.string :log_path

      t.timestamps
    end

    add_index :video_jobs, :status
    add_index :video_jobs, :video_identifier, unique: true
  end
end
