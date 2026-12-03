# API endpoint inventory

Verified 2026-12-02 against the bundled official OpenAPI specification.

| Method | Path | Description |
|---|---|---|
| POST | `/v3/videos` | Create Video |
| GET | `/v3/videos` | List Videos |
| GET | `/v3/videos/voice-capabilities` | Get Video Voice Capabilities |
| GET | `/v3/videos/{video_id}` | Get Video |
| POST | `/v3/videos/{video_id}` | Edit Video |
| DELETE | `/v3/videos/{video_id}` | Delete Video |
| GET | `/v3/videos/{video_id}/scenes` | Get Video Scenes |
| POST | `/v3/videos/{video_id}/deliveries` | Redeliver Video Files |
| POST | `/v3/models/videos` | Create HeyGen Video |
| GET | `/v3/models/videos/{video_id}` | Get HeyGen Video |
| POST | `/v3/avatars` | Create Avatar |
| GET | `/v3/avatars` | List Avatar Groups |
| GET | `/v3/avatars/{group_id}` | Get Avatar Group |
| PATCH | `/v3/avatars/{group_id}` | Update Avatar Group |
| DELETE | `/v3/avatars/{group_id}` | Delete Avatar Group |
| POST | `/v3/avatars/{group_id}/consent` | Create Avatar Consent |
| GET | `/v3/avatars/looks` | List Avatar Looks |
| POST | `/v3/avatars/looks` | Create Avatar Looks |
| GET | `/v3/avatars/look-templates` | List Look Templates |
| GET | `/v3/avatars/looks/{look_id}` | Get Avatar Look |
| PATCH | `/v3/avatars/looks/{look_id}` | Update Avatar Look |
| DELETE | `/v3/avatars/looks/{look_id}` | Delete Avatar Look |
| POST | `/v3/models/avatars` | Create Avatar 6 Video |
| POST | `/v3/models/audio/voices` | Create or Retrain an Audio Voice |
| GET | `/v3/models/audio/voices` | List Audio Voices |
| POST | `/v3/models/audio/sts` | Convert Speech |
| POST | `/v3/models/audio/tts` | Generate Speech |
| POST | `/v3/models/audio/tts/stream` | Stream Speech |
| POST | `/v3/models/audio/tts/stream-input/tokens` | Create Speech Input Token |
| GET | `/v3/models/audio/voices/languages` | List Audio Voice Languages |
| GET | `/v3/models/audio/voices/{voice_id}` | Get an Audio Voice |
| DELETE | `/v3/models/audio/voices/{voice_id}` | Delete an Audio Voice |
| GET | `/v3/audio/sounds` | Search audio (music or sound effects) |
| POST | `/v3/models/audio/transcriptions` | Create Model Transcription |
| POST | `/v3/audio/transcriptions` | Create Transcription |
| GET | `/v3/audio/transcriptions/{transcription_id}` | Get Transcription |
| POST | `/v3/audio/music` | Create Music |
| GET | `/v3/audio/music/{music_id}` | Get Music |
| POST | `/v3/audio/analysis` | Analyze Audio |
| POST | `/v3/audio/stems` | Separate Audio Stems |
| GET | `/v3/audio/stems/{stems_id}` | Get Audio Stems |
| POST | `/v3/models/images` | Create HeyGen Image |
| GET | `/v3/models/images/{generation_id}` | Get HeyGen Image |
| POST | `/v3/images` | Create Image |
| GET | `/v3/images/{generation_id}` | Get Image |
| POST | `/v3/background-removals` | Create Background Removal |
| GET | `/v3/background-removals` | List Background Removals |
| GET | `/v3/background-removals/{job_id}` | Get Background Removal |
| DELETE | `/v3/background-removals/{job_id}` | Delete Background Removal |
| POST | `/v3/video-analyses` | Analyze Video |
| GET | `/v3/video-analyses/{analysis_id}` | Get Video Analysis |
| POST | `/v3/video-translations` | Create Video Translation |
| GET | `/v3/video-translations` | List Video Translations |
| GET | `/v3/video-translations/{video_translation_id}` | Get Video Translation |
| PATCH | `/v3/video-translations/{video_translation_id}` | Update Video Translation |
| DELETE | `/v3/video-translations/{video_translation_id}` | Delete Video Translation |
| GET | `/v3/video-translations/languages` | List Supported Translation Languages |
| POST | `/v3/video-translations/proofreads` | Create Proofread Session |
| GET | `/v3/video-translations/proofreads` | List Proofread Sessions |
| GET | `/v3/video-translations/proofreads/{proofread_id}` | Get Proofread Session |
| DELETE | `/v3/video-translations/proofreads/{proofread_id}` | Delete Proofread Session |
| GET | `/v3/video-translations/proofreads/{proofread_id}/srt` | Download Proofread SRT |
| PUT | `/v3/video-translations/proofreads/{proofread_id}/srt` | Upload Proofread SRT |
| POST | `/v3/video-translations/proofreads/{proofread_id}/generate` | Generate Video from Proofread |
| POST | `/v3/lipsyncs` | Create Lipsync |
| GET | `/v3/lipsyncs` | List Lipsyncs |
| GET | `/v3/lipsyncs/{lipsync_id}` | Get Lipsync |
| PATCH | `/v3/lipsyncs/{lipsync_id}` | Update Lipsync |
| DELETE | `/v3/lipsyncs/{lipsync_id}` | Delete Lipsync |
| GET | `/v3/ai-clipping/{job_id}` | Get AI Clipping |
| DELETE | `/v3/ai-clipping/{job_id}` | Delete AI Clipping |
| GET | `/v3/ai-clipping` | List AI Clipping |
| POST | `/v3/ai-clipping` | Create AI Clipping |
| POST | `/v3/filler-word-removals` | Create Filler Word Removal |
| GET | `/v3/filler-word-removals/{filler_word_removal_id}` | Get Filler Word Removal |
| POST | `/v3/video-agents` | Create Video Agent Session |
| GET | `/v3/video-agents` | List Video Agent Sessions |
| GET | `/v3/video-agents/styles` | List Video Agent Styles |
| GET | `/v3/video-agents/{session_id}` | Get Video Agent Session |
| POST | `/v3/video-agents/{session_id}` | Send Video Agent Message |
| GET | `/v3/video-agents/{session_id}/resources/{resource_id}` | Get Session Resource |
| GET | `/v3/video-agents/{session_id}/videos` | List Session Videos |
| POST | `/v3/video-agents/{session_id}/stop` | Stop Video Agent Session |
| GET | `/v3/templates` | List Templates |
| POST | `/v3/templates` | Create Template from Video |
| PATCH | `/v3/templates/{template_id}` | Update Template |
| DELETE | `/v3/templates/{template_id}` | Delete Template |
| GET | `/v3/templates/{template_id}` | Get Template |
| POST | `/v3/templates/{template_id}` | Generate Video from Template |
| PUT | `/v3/templates/{template_id}/variables` | Set Template Variables |
| GET | `/v3/hyperframes/results/speech/{request_id}/file` | Download Speech Audio Again |
| POST | `/v3/hyperframes/renders` | Create HyperFrames Render |
| GET | `/v3/hyperframes/renders` | List HyperFrames Renders |
| GET | `/v3/hyperframes/renders/{render_id}` | Get HyperFrames Render |
| DELETE | `/v3/hyperframes/renders/{render_id}` | Delete HyperFrames Render |
| GET | `/v3/brand-glossaries` | List Brand Glossaries |
| POST | `/v3/brand-glossaries` | Create Brand Glossary |
| POST | `/v3/brand-kits` | Create Brand Kit |
| GET | `/v3/brand-kits` | List Brand Kits |
| GET | `/v3/brand-kits/{brand_kit_id}` | Get Brand Kit |
| PATCH | `/v3/brand-kits/{brand_kit_id}` | Update Brand Kit |
| DELETE | `/v3/brand-kits/{brand_kit_id}` | Delete Brand Kit |
| GET | `/v3/brand-glossaries/{brand_glossary_id}` | Get Brand Glossary |
| PATCH | `/v3/brand-glossaries/{brand_glossary_id}` | Update Brand Glossary |
| DELETE | `/v3/brand-glossaries/{brand_glossary_id}` | Delete Brand Glossary |
| POST | `/v3/folders` | Create Folder |
| GET | `/v3/folders/{folder_id}` | Get Folder |
| GET | `/v3/assets/search` | Search assets (images and icons) |
| POST | `/v3/assets` | Upload Asset |
| GET | `/v3/assets` | List Assets |
| GET | `/v3/assets/{asset_id}` | Get Asset |
| DELETE | `/v3/assets/{asset_id}` | Delete Asset |
| POST | `/v3/assets/direct-uploads` | Create Asset Upload |
| POST | `/v3/assets/{asset_id}/complete` | Complete Asset Upload |
| POST | `/v3/assets/{asset_id}/parts` | Get Asset Upload Part URLs |
| GET | `/v3/assets/{asset_id}/parts` | List Uploaded Asset Parts |
| DELETE | `/v3/assets/{asset_id}/parts` | Abort Asset Upload Parts |
| POST | `/v3/videos/batches` | Create Video Batch |
| GET | `/v3/videos/batches/{batch_id}` | Get Video Batch |
| GET | `/v3/videos/statuses` | Bulk Video Statuses |
| POST | `/v3/video-translations/batches` | Create Video Translation Batch |
| GET | `/v3/video-translations/batches/{batch_id}` | Get Video Translation Batch |
| GET | `/v3/video-translations/statuses` | Bulk Video Translation Statuses |
| POST | `/v3/lipsyncs/batches` | Create Lipsync Batch |
| GET | `/v3/lipsyncs/batches/{batch_id}` | Get Lipsync Batch |
| GET | `/v3/lipsyncs/statuses` | Bulk Lipsync Statuses |
| POST | `/v3/assets/direct-uploads/batches` | Create Asset Upload Batch |
| POST | `/v3/assets/complete/batches` | Complete Asset Upload Batch |
| GET | `/v3/assets/batches/{batch_id}` | Get Asset Batch |
| GET | `/v3/assets/statuses` | Bulk Asset Statuses |
| GET | `/v3/webhooks/event-types` | List Webhook Event Types |
| GET | `/v3/webhooks/endpoints` | List Webhook Endpoints |
| POST | `/v3/webhooks/endpoints` | Create Webhook Endpoint |
| PATCH | `/v3/webhooks/endpoints/{endpoint_id}` | Update Webhook Endpoint |
| DELETE | `/v3/webhooks/endpoints/{endpoint_id}` | Delete Webhook Endpoint |
| POST | `/v3/webhooks/endpoints/{endpoint_id}/rotate-secret` | Rotate Webhook Signing Secret |
| GET | `/v3/webhooks/events` | List Webhook Events |
| GET | `/v3/webhooks/deliveries` | List Webhook Deliveries |
| POST | `/v3/webhooks/events/{event_id}/redeliver` | Send Webhook Event Again |
| POST | `/v3/workflows` | Create Workflow |
| GET | `/v3/workflows` | List Workflows |
| GET | `/v3/workflows/{workflow_id}` | Get Workflow |
| PATCH | `/v3/workflows/{workflow_id}` | Update Workflow Draft |
| POST | `/v3/workflows/{workflow_id}/versions` | Publish Workflow Version |
| GET | `/v3/workflows/{workflow_id}/versions` | List Workflow Versions |
| GET | `/v3/workflows/{workflow_id}/versions/{version_number}` | Get Workflow Version |
| GET | `/v3/workflows/node-types` | List Workflow Node Types |
| POST | `/v3/workflow-runs` | Start a workflow run |
| GET | `/v3/workflow-runs` | List Workflow Runs |
| GET | `/v3/workflow-runs/{run_id}` | Get Workflow Run |
| POST | `/v3/workflow-runs/{run_id}/cancel` | Cancel Workflow Run |
| GET | `/v3/workflow-runs/{run_id}/nodes` | List Workflow Run Nodes |
| POST | `/v3/video-quality/comparisons` | Create Video Quality Comparison |
| GET | `/v3/video-quality/comparisons/{comparison_id}` | Get Video Quality Comparison |
| POST | `/v3/video-quality/comparisons/batches` | Create Video Quality Comparison Batch |
| GET | `/v3/video-quality/comparisons/batches/{batch_id}` | Get Video Quality Comparison Batch |
| POST | `/v3/feedback` | Send Feedback |
| GET | `/v3/users/me` | Get Current User |
| GET | `/v3/api_keys/self` | Get Current API Key |
| GET | `/v3/requests` | List API Requests |
| GET | `/v3/usage` | Get API Key Usage |
| GET | `/v3/usage/errors` | Get API Error Rates |
| GET | `/v3/usage/jobs` | Get API Job Outcomes |
| POST | `/v3/voices/speech` | Generate Speech |
| POST | `/v3/voices` | Design a Voice |
| GET | `/v3/voices` | List Voices |
| POST | `/v3/voices/clone` | Clone a Voice |
| GET | `/v3/voices/{voice_id}` | Get Voice |
| DELETE | `/v3/voices/{voice_id}` | Delete a Voice |
| GET | `/v3/custom-agents` | List Custom Agents |
| GET | `/v3/custom-agents/{agent_id}` | Get Custom Agent |
| POST | `/v3/custom-agents/{agent_id}/videos` | Create Custom Agent Video |
| GET | `/v3/custom-agents/videos/{video_id}` | Get Custom Agent Video Status |
| POST | `/v3/custom-agents/videos/{video_id}/edits` | Edit Custom Agent Video |
| GET | `/v3/audit-logs` | List Audit Log Entries |
| POST | `/v3/video-upscales` | Create Video Upscale |
| GET | `/v3/video-upscales/{video_upscale_id}` | Get Video Upscale |
| POST | `/v3/image-upscales` | Create Image Upscale |
| GET | `/v3/image-upscales/{image_upscale_id}` | Get Image Upscale |
| POST | `/v3/podcasts` | Create Podcast |
| GET | `/v3/podcasts` | List Podcasts |
| GET | `/v3/podcasts/{podcast_id}` | Get Podcast |
| DELETE | `/v3/podcasts/{podcast_id}` | Delete Podcast |
| POST | `/v3/video-remix` | Create Video Remix |
| POST | `/v3/models/conversations` | Create Conversation Video |
| POST | `/v3/video-generations` | Create Video Generation |
| GET | `/v3/video-generations/{generation_id}` | Get Video Generation |