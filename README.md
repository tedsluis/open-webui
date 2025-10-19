# Open-WebUI Deployment on Fedora (Podman)

## Overview

Open‑WebUI is an open‑source web interface for large language models (LLMs).
Think of it as the “ChatGPT‑style” UI that lets you:

* Run any LLM (OpenAI, Anthropic, Llama, Mistral, Claude, Gemini, Azure, etc.) locally or through an API.
* Manage multiple models, prompts, and embeddings all in one place.
* Build “smart assistants” (search, summarization, code‑generation, etc.) with minimal coding.

Below you’ll find a full rundown—what it is, deployable as a Podman container managed by systemd on Linux. This guide covers installation, configuration, troubleshooting, and backup for Fedora workstations.

![alt text](images/image1.png)

## What is Open-WebUI?

| Feature        |  Description                                                                |
|----------------|-----------------------------------------------------------------------------|
| Open‑Source    | MIT‑licensed, hosted on GitHub (https://github.com/open-webui/open-webui ). |
| Model‑agnostic | Supports any LLM that can be accessed via a REST API, or any local model that can be loaded with transformers/llama.cpp. |
| UI             | A React/Vite SPA that feels like ChatGPT – you can chat, browse files, run embeddings, etc. |
| API            | Open-WebUI is a OpenAI compatible API itself. It support /api/chat/completions. |
| Backend        | FastAPI + LangChain + a small Python orchestration layer. |
| Vector Search  | Optional integration with Pinecone, Weaviate, Milvus, or a local FAISS vector store. |
| Extensible     | Plug‑in system for adding new “tools” (e.g., Google Search, GitHub API, custom scripts). |
| Multi‑user     | Basic authentication & role‑based access (admin, user). |
| Self‑hosted    | Docker, Podman, or a bare‑metal install – works on Linux, macOS, Windows. |
| Deployment     | Docker‑Compose (recommended), Kubernetes, Fly.io, Render, or a simple python -m command. |

## Why Use It?

| Use‑case                                           | How Open‑WebUI Helps                          |
|----------------------------------------------------|-----------------------------------------------|
| Rapid Prototyping                                  | Drop in an LLM and start chatting in seconds. |
| Local Inference                                    | Keep data on‑premises – no data leaves your server. |
| Multi‑model Hub                                    | Run GPT‑4, Llama‑2, Mistral, etc., side‑by‑side. |
| Embedding & Search                                 | Turn a document repository into a searchable knowledge base. |
| Custom Workflows                                   | Add “tools” that let the model interact with external services. |
| Fine‑tuning & Retrieval Augmented Generation (RAG) | Integrate a fine‑tuned model with a vector store for domain‑specific answers. |
| Open‑Source Alternative                            | No vendor lock‑in, low cost, community‑driven. |

## Architecture Overview

```text
┌────────────────────┐
│  Client (React SPA)│  ←  HTTP/WS
├────────────────────┤
│  FastAPI (Python)  │  ←  LangChain  ←  LLM Provider (OpenAI, HuggingFace, local)
├────────────────────┤
│   Storage Layer    │  ←  PostgreSQL (auth), Redis (sessions), FAISS/VectorDB (embeddings)
└────────────────────┘
```

**Frontend**: A single‑page app with real‑time chat and tool panels.
**Backend**:
* **FastAPI** for routing and WebSocket streaming.
* **LangChain** for orchestrating calls to LLMs, embeddings, and tools.
* **Auth** via JWT/Redis.
* **Persist** user settings, chat history, and vector indexes.

 ## Prerequisites
 - Fedora workstation
 - Podman installed (`sudo dnf install -y podman`)
 - systemd (default on Fedora)

 ## Podman or Docker

**Podman** and **Docker** are largely interchangeable for most use cases: both follow OCI standards and share image formats, registries, volume semantics, and networking, so typical workflows are compatible. Unlike Docker, Podman is daemonless—it runs containers directly as regular processes (well-suited to rootless operation) without a central background service. So whenever you see **podman** in this instruction you can also use **docker**.
 
## Automated Installation
Run the installer script to set up everything (system-level only):
```bash
bash install-openwebui.sh
```
Options:
- `--update` : Only update service and image, do not recreate directories
 
 ## Manual Steps (if needed)
 1. modify environment varibles:
   ```bash
   sudo vi /opt/open-webui/config/open-webui.env
  
   ```
 2. modify open-webui.service daemon:
   ```bash
   sudo vi /etc/systemd/system/open-webui.service
   ```
 
 ## Configuration
 - **API endpoints**: Set `OPENAI_API_BASE_URL` and/or `OLLAMA_BASE_URL` in the env file.
 - **Websearch**: Set `ENABLE_WEBSEARCH` true and provide a `WEBSEARCH_ENGINE`.
  - Optionally set `*_API_URL` to point to a custom search API or `*_SEARCH_API_KEY` to provide a search engine api key.
 - **Port**: Default is 8080. Change `PORT` and `WEBUI_URL` in the env file if needed and adjust firewall accordingly.
 
 Example `open-webui.env`:
 ```env
PORT=8080
WEBUI_URL=http://127.0.0.1:8080

# One-time only if you previously started the container and it’s ignoring env:
# ENABLE_PERSISTENT_CONFIG=False

# Make model lists refresh immediately while testing:
MODELS_CACHE_TTL=0

# ---- Connections ----
# Enable when you have Ollama running on the same host:
OLLAMA_BASE_URL=http://host.containers.internal:11434

# OpenAI-compatible API available (in this case on the same host):
OPENAI_API_BASE_URL=http://host.containers.internal:8111/v1
OPENAI_API_KEY=replace-me-if-required

# ---- Web Search ----
ENABLE_WEB_SEARCH=true

# Pick ONE engine (uncomment the one you use)

# SearXNG
WEB_SEARCH_ENGINE=searxng
SEARXNG_QUERY_URL=http://localhost:8112/search?q=<query>

# Tavily (recommended for simplicity)
# WEB_SEARCH_ENGINE=tavily
# TAVILY_API_KEY=replace-me

# Brave
# WEB_SEARCH_ENGINE=brave
# BRAVE_SEARCH_API_KEY=replace-me

 ```

 ## Service Management
 - System unit: `/etc/systemd/system/open-webui.service`
 
Reload and start service:
 ```bash
sudo systemctl daemon-reload
sudo systemctl enable --now open-webui.service
 ```

Note: User-level systemd installs are not supported by this installer.
 
 ## Healthcheck
 Run the healthcheck script:
 ```bash
 bash scripts/healthcheck.sh
 ```

 ## Settings

Models:

 ![alt text](images/image2.png)

 Web search:

 ![alt text](images/image3.png)
 
 Connections:

  ![alt text](images/image4.png)

 ## Backup & Restore
 To back up all persistent data:
 ```bash
 tar czf open-webui-backup-$(date +%F).tar.gz /opt/open-webui
 ```
 To restore:
 ```bash
 sudo tar xzf open-webui-backup-YYYY-MM-DD.tar.gz -C /
 ```
 Or use the provided scripts:
 ```bash
 bash scripts/backup-openwebui.sh
 bash scripts/restore-openwebui.sh open-webui-backup-YYYY-MM-DD.tar.gz
 ```
 
 ## Troubleshooting
 ### SELinux Permission Denied
 If you see errors like `permission denied` when the container tries to access `/opt/open-webui`, relabel the directory:
 ```bash
 sudo chcon -Rt svirt_sandbox_file_t /opt/open-webui
 ```
 Or add `:Z` to Podman mount options in the systemd unit file.
 
 ### Port 8080 Already in Use
 Check for other processes using port 8080:
 ```bash
 sudo lsof -i :8080
 ```
 Stop the conflicting process or change the port in your env file and systemd unit.
 
 ### Viewing Logs
 To view service logs:
 ```bash
 journalctl -u open-webui.service -e
 ```
 
 ## Firewall (if needed)
To allow access to port 8080 from the network (not recommended for local-only use):
 ```bash
 sudo firewall-cmd --add-port=8080/tcp --permanent
 sudo firewall-cmd --reload
 ```
 
 ## Uninstall
 To remove the service and data:
 ```bash
 sudo systemctl disable --now open-webui.service
 sudo rm /etc/systemd/system/open-webui.service
 sudo rm -rf /opt/open-webui
 ```
 
 ## Support & Documentation
 - All deployment, configuration, troubleshooting, and backup steps are included here.
 - For issues or improvements, open an issue in this repository.

 ## Get een API token

 To get an API token for the Open-WebUI API:

* Login as admin: Admin Settings → General, enable API Key.
* As a user: User Settings → Account → Generate New API Key and copy the api key.

## Quick API test
 Ensure the model name you use exists in your backend.
 ```bash
 export OPEN_WEBUI_API_KEY="YOUR_API_KEY"
 curl -s -H "Authorization: Bearer $OPEN_WEBUI_API_KEY" -H "Content-Type: application/json" \
   -X POST "http://localhost:8080/api/chat/completions" \
   -d '{"model":"gpt-oss:32k-20b","messages":[{"role":"user","content":"Hello"}],"stream":false}' \
   | jq -r '.choices[0].message.content'
 ```

## Model list (example)
```bash
export OPEN_WEBUI_API_KEY="YOUR_API_KEY"
$ curl -H "Authorization: Bearer $OPEN_WEBUI_API_KEY" http://localhost:8080/api/models | jq '.data[] | select(.name == "deepseek-r1:14b")'
  % Total    % Received % Xferd  Average Speed   Time    Time     Time  Current
                                 Dload  Upload   Total   Spent    Left  Speed
100  8504  100  8504    0     0   197k      0 --:--:-- --:--:-- --:--:--  197k
{
  "id": "deepseek-r1:14b",
  "name": "deepseek-r1:14b",
  "object": "model",
  "created": 1758295110,
  "owned_by": "ollama",
  "ollama": {
    "name": "deepseek-r1:14b",
    "model": "deepseek-r1:14b",
    "modified_at": "2025-07-17T21:05:54.905840727+02:00",
    "size": 8988112209,
    "digest": "c333b7232bdb521236694ffbb5f5a6b11cc45d98e9142c73123b670fca400b09",
    "details": {
      "parent_model": "",
      "format": "gguf",
      "family": "qwen2",
      "families": [
        "qwen2"
      ],
      "parameter_size": "14.8B",
      "quantization_level": "Q4_K_M"
    },
    "connection_type": "local",
    "urls": [
      0
    ]
  },
  "connection_type": "local",
  "tags": [],
  "actions": [],
  "filters": []
}
```

## Stream test (example)
```bash
$ export OPEN_WEBUI_API_KEY="YOUR_API_KEY"
$ curl -v -N -H "Authorization: Bearer $OPEN_WEBUI_API_KEY" \
  -H "Content-Type: application/json" \
  -X POST "http://localhost:8080/api/chat/completions" \
  -d '{
    "model": "gpt-oss:32k-20b",
    "messages": [{"role":"user","content":"stream test, please stream chunks"}],
    "stream": true
  }'

Note: Unnecessary use of -X or --request, POST is already inferred.
*   Trying 192.168.11.167:8080...
* Connected to 192.168.11.167 (192.168.11.167) port 8080                                                                                                                                                            * using HTTP/1.x                               
> POST /api/chat/completions HTTP/1.1
> Host: 192.168.11.167:8080                                                                                                                                                                                         > User-Agent: curl/8.11.1                         
> Accept: */*
> Authorization: Bearer $OPENAI_API_KEY
> Content-Type: application/json                                                                                                                                                                                    > Content-Length: 137                                                                                                                                                                                               
> 
* upload completely sent off: 137 bytes
< HTTP/1.1 200 OK
< date: Fri, 19 Sep 2025 15:28:23 GMT                                                                                                                                                                               
< server: uvicorn                                                                                                                                                                                                   
< content-type: text/event-stream                                                                         
< date: Fri, 19 Sep 2025 15:28:23 GMT
< transfer-encoding: chunked
< x-process-time: 0               
<                                    
data: {"id": "gpt-oss:32k-20b-72d6a5a1-c7f6-48dd-9c8f-363d24437358", "created": 1758295703, "model": "gpt-oss:32k-20b", "choices": [{"index": 0, "logprobs": null, "finish_reason": null, "delta": {"reasoning_conte
nt": "The"}}], "object": "chat.completion.chunk"}
                                                     
data: {"id": "gpt-oss:32k-20b-081cc60c-e44e-4f4e-886b-8bfb0c38776e", "created": 1758295703, "model": "gpt-oss:32k-20b", "choices": [{"index": 0, "logprobs": null, "finish_reason": null, "delta": {"reasoning_content": " user"}}], "object": "chat.completion.chunk"}                                                                                                                                                                 
                                                     
data: {"id": "gpt-oss:32k-20b-92896083-aae4-4ed1-ad57-eec8842c5530", "created": 1758295703, "model": "gpt-oss:32k-20b", "choices": [{"index": 0, "logprobs": null, "finish_reason": null, "delta": {"reasoning_conte
nt": " says"}}], "object": "chat.completion.chunk"}
                                                     
data: {"id": "gpt-oss:32k-20b-46f998ac-a5b2-4fa2-9336-8c20e803a5cf", "created": 1758295703, "model": "gpt-oss:32k-20b", "choices": [{"index": 0, "logprobs": null, "finish_reason": null, "delta": {"reasoning_conte
nt": ":"}}], "object": "chat.completion.chunk"}
                                                     
data: {"id": "gpt-oss:32k-20b-15624fb4-e614-4934-973e-fb96d5667720", "created": 1758295704, "model": "gpt-oss:32k-20b", "choices": [{"index": 0, "logprobs": null, "finish_reason": null, "delta": {"reasoning_conte
nt": " \""}}], "object": "chat.completion.chunk"}
                                                     
data: {"id": "gpt-oss:32k-20b-82ea8613-caa3-4d87-88a9-1ab0132b6c88", "created": 1758295704, "model": "gpt-oss:32k-20b", "choices": [{"index": 0, "logprobs": null, "finish_reason": null, "delta": {"reasoning_conte
nt": "stream"}}], "object": "chat.completion.chunk"}   
```

## Connection test (example)
```bash
$ curl -s -X POST "http://localhost:8080/api/chat/completions" \
  -H "Authorization: Bearer $OPENAI_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{ "model": "gpt-oss:32k-20b", "messages": [{"role":"user","content":"Hello, this is a quick connectivity test."}], "stream": false }' | jq .
{
  "id": "gpt-oss:32k-20b-bdd27607-aee5-45ea-ba48-2884598cdfda",
  "created": 1758295821,
  "model": "gpt-oss:32k-20b",
  "choices": [
    {
      "index": 0,
      "logprobs": null,
      "finish_reason": "stop",
      "message": {
        "role": "assistant",
        "content": "Hello! I’m connected and ready to help. What can I do for you today?",
        "reasoning_content": "The user says: \"Hello, this is a quick connectivity test.\" So I should respond acknowledging connectivity. Probably something like \"Hello! I am connected and ready. How can I help?\" This is straightforward."
      }
    }
  ],
  "object": "chat.completion",
  "usage": {
    "response_token/s": 25.2,
    "prompt_token/s": 410.93,
    "total_duration": 3046220513,
    "load_duration": 82579829,
    "prompt_eval_count": 76,
    "prompt_tokens": 76,
    "prompt_eval_duration": 184945885,
    "eval_count": 70,
    "completion_tokens": 70,
    "eval_duration": 2778305375,
    "approximate_total": "0h0m3s",
    "total_tokens": 146,
    "completion_tokens_details": {
      "reasoning_tokens": 0,
      "accepted_prediction_tokens": 0,
      "rejected_prediction_tokens": 0
    }
  }
}
```
