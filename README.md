# ICP Video API

This project wraps the VideoAI inference pipeline in a Ruby on Rails 8 API. The service exposes a minimal interface for submitting remote video assets, executing the `inference.py` workflow asynchronously with GoodJob, and retrieving the processed highlights once the background job has finished.

## Requirements

- Ruby 3.4
- PostgreSQL 13+
- Python environment that can run the provided `inference.py`
- [GoodJob](https://github.com/bensheldon/good_job) tables installed in the application database

## Setup

1. Configure the environment variables that describe your VideoAI installation. Defaults are provided for the official model/lora checkpoints and `/VideoLLaMA2` project directory.

   ```bash
   export VIDEO_AI_PROJECT_ROOT=/VideoLLaMA2
   export VIDEO_AI_MODEL_PATH=DAMO-NLP-SG/VideoLLaMA2.1-7B-AV
   export VIDEO_AI_LORA_PATH=ella0106/icp-video
   export VIDEO_AI_PYTHON=python
   ```

2. Install gems and prepare the database:

   ```bash
   bundle install
   bin/rails db:prepare
   bin/rails g good_job:install # creates GoodJob tables
   bin/rails db:migrate
   ```

3. Start the application and the GoodJob execution threads (Puma runs GoodJob in-process by default):

   ```bash
   bin/rails server
   ```

## API Endpoints

All endpoints return JSON responses.

### `POST /set_input_file`

Creates a new job and stores the source video URL.

**Request body:**

```json
{
  "url": "https://example.com/video.mp4",
  "duration": "01:00",        // optional override of detected duration
  "video_id": "custom-id"      // optional video identifier used inside test.json
}
```

**Response:**

```json
{
  "job_id": "f6c6c0ce-e0aa-4f53-9b25-8ecf7fa1a847"
}
```

### `GET /run?job_id=UUID`

Enqueues the background job (if it has not run yet) and returns the persisted job payload, including timestamps and file paths used during execution.

### `GET /get_result?job_id=UUID`

Returns the latest status and results for the requested job. Possible statuses: `pending`, `queued`, `running`, `finished`, `error`.

Sample response after completion:

```json
{
  "job_id": "f6c6c0ce-e0aa-4f53-9b25-8ecf7fa1a847",
  "status": "finished",
  "duration": "01:00",
  "result": {
    "UIXqknDOUio": "01:34 -> 02:30 - description"
  },
  "log_path": "storage/jobs/f6c6c0ce-e0aa-4f53-9b25-8ecf7fa1a847/run.log",
  "input_json_path": "storage/jobs/f6c6c0ce-e0aa-4f53-9b25-8ecf7fa1a847/input.json",
  "output_json_path": "storage/jobs/f6c6c0ce-e0aa-4f53-9b25-8ecf7fa1a847/output.json"
}
```

## Background Execution Flow

1. Download the source video into `storage/jobs/<job-id>/`.
2. Detect the runtime via `ffprobe` (or use the supplied `duration` parameter).
3. Build the `test.json` file consumed by `inference.py`.
4. Run `inference.py` within the configured VideoAI project directory.
5. Persist the parsed JSON output and job metadata back into PostgreSQL.

Failures during download or inference are captured, logged, and reflected in the job record with `status = error` and an `error_message`.

## Development Notes

- Logs, temporary files, and inference artifacts live under `storage/jobs/<job-id>`.
- GoodJob runs inline with Puma via the `:async_server` execution mode. For production systems you may prefer a dedicated GoodJob process.
- The repository ships with Rails-style configuration files but does not include generated secrets. Use `bin/rails credentials:edit` to configure encrypted credentials as needed.
