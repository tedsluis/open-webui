# Open-webui

pull latest version and run open-webui
```bash
$ podman pull ghcr.io/open-webui/open-webui:main 
$ podman run -d --network host --replace  -e OLLAMA_API_URL=http://192.168.11.167:11434  -v /home/tedsluis/open-webui:/app/backend/data:z --name open-webui --restart always ghcr.io/open-webui/open-webui:main
$ podman logs -f open-webui
```

Model list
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

Stream test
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

Connection test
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
