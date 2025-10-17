# Open-webui

pull latest version and run open-webui
```bash
$ podman pull ghcr.io/open-webui/open-webui:main 
$ podman run -d --network host --replace  -e OLLAMA_API_URL=http://192.168.11.167:11434  -v /home/tedsluis/open-webui:/app/backend/data:z --name open-webui --restart always ghcr.io/open-webui/open-webui:main
$ podman logs -f open-webui
```
 
 # open-webui Deployment on Fedora (Podman)
 
 ## Overview
 open-webui is a web-based UI for local and remote LLMs, deployable as a Podman container managed by systemd. This guide covers installation, configuration, troubleshooting, and backup for Fedora workstations.
 
 ## Prerequisites
 - Fedora workstation
 - Podman installed (`sudo dnf install -y podman`)
 - systemd (default on Fedora)
 
 ## Automated Installation
 Run the installer script to set up everything:
 ```bash
 bash install-openwebui.sh
 ```
 Options:
 - `--user` : Install as a systemd user unit (no sudo required)
 - `--update` : Only update service and image, do not recreate directories
 
 ## Manual Steps (if needed)
 1. Create persistent directories:
   ```bash
   sudo mkdir -p /opt/open-webui/config /opt/open-webui/models /opt/open-webui/logs
   sudo chown $USER:$USER /opt/open-webui -R
   ```
 2. Copy example config:
   ```bash
   cp examples/open-webui.env /opt/open-webui/config/open-webui.env
   ```
   Edit `/opt/open-webui/config/open-webui.env` to configure API endpoints and websearch keys.
 
 ## Configuration
 - **API endpoints**: Set `OPENWEBUI_OPENAI_API_URL` and/or `OPENWEBUI_OLLAMA_API_URL` in the env file.
 - **Websearch**: Set `OPENWEBUI_WEBSEARCH_ENABLED=true` and provide `OPENWEBUI_WEBSEARCH_API_KEY`.
 - **Port**: Default is 8080. Change `OPENWEBUI_PORT` in the env file if needed.
 
 Example `open-webui.env`:
 ```env
 OPENWEBUI_PORT=8080
 OPENWEBUI_HOST=0.0.0.0
 OPENWEBUI_MODEL_DIR=/data/models
 OPENWEBUI_CONFIG_DIR=/config
 OPENWEBUI_OPENAI_API_URL=http://localhost:8111/v1
 OPENWEBUI_OLLAMA_API_URL=http://localhost:11434
 OPENWEBUI_WEBSEARCH_ENABLED=true
 OPENWEBUI_WEBSEARCH_API_KEY=your-key-here
 ```
 
 ## Service Management
 - System unit: `/etc/systemd/system/open-webui.service`
 - User unit: `~/.config/systemd/user/open-webui.service`
 
 Reload and start service:
 ```bash
 sudo systemctl daemon-reload
 sudo systemctl enable --now open-webui.service
 # or for user unit:
 systemctl --user daemon-reload
 systemctl --user enable --now open-webui.service
 ```
 
 ## Healthcheck
 Run the healthcheck script:
 ```bash
 bash scripts/healthcheck.sh
 ```
 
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
 Or for user units:
 ```bash
 journalctl --user -u open-webui.service -e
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

## Model list
```bash
export OPENAI_API_KEY=sk-5c8c4a4d20aa49febc5f12f8c7e5cccd
$ curl -H "Authorization: Bearer OPENAI_API_KEY" http://192.168.11.167:8080/api/models |  jq '.data[] | select(.name == "deepseek-r1:14b")'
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

## Stream test
```bash
$ export OPENAI_API_KEY=sk-5c8c4a4d20aa49febc5f12f8c7e5cccd
$ curl -v -N -H "Authorization: Bearer $OPENAI_API_KEY" \
  -H "Content-Type: application/json" \
  -X POST "http://192.168.11.167:8080/api/chat/completions" \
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
> Authorization: Bearer sk-5c8c4a4d20aa49febc5f12f8c7e5cccd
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

## Connection test
```bash
$ curl -s -X POST "http://192.168.11.167:8080/api/chat/completions"  -H "Authorization: Bearer $OPENAI_API_KEY"  -H "Content-Type: application/json"  -d '{ "model": "gpt-oss:32k-20b", "messages": [{"role":"user","content":"Hello, this is a quick connectivity test."}], "stream": false }' | jq .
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
