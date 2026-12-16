# flutter_smart_application

A new Flutter project.

## Local AI with Ollama

The document-chat backend uses Ollama locally for chat, PDF image analysis, and
embeddings. It does not require an external AI API key. The default models are
`qwen3-vl:2b` for chat and vision and `embeddinggemma` for embeddings; the 2B
model and 4096-token context are intended to keep memory use manageable on an
8 GB machine.

Install Ollama, keep its local server running, then download the models:

```sh
ollama pull qwen3-vl:2b
ollama pull embeddinggemma
```

Backend settings can be overridden in `ollama_backend/.env`; see
`ollama_backend/.env.example`. The backend defaults to `127.0.0.1:11434`.
Documents previously indexed with Ollama remain in the existing local index.
Re-upload documents that were indexed with OpenRouter so they use the local
embedding model. The app's Supabase authentication is separate from AI
inference and is unchanged.
