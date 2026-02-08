@echo off
REM ============================================================
REM  Qwen 32B - OpenAI-Compatible API Server
REM  Config: 16K context, 2 parallel slots, full GPU offload
REM  Access: http://localhost:8080 (Web UI + API)
REM ============================================================

set LLAMA_DIR=C:\llm\llama-cpp
set MODEL=C:\llm\models\qwen2.5-32b-instruct-q5_k_m-00001-of-00006.gguf
set PORT=8080

echo ============================================================
echo  Starting Qwen 2.5 32B Instruct (Q5_K_M)
echo  Mode: API Server - Full GPU Offload
echo  Context: 16K tokens ^| Parallel Slots: 2
echo.
echo  Web UI:  http://localhost:%PORT%
echo  API:     http://localhost:%PORT%/v1/chat/completions
echo  Metrics: http://localhost:%PORT%/metrics
echo ============================================================
echo.

"%LLAMA_DIR%\llama-server.exe" ^
    --model "%MODEL%" ^
    -ngl 99 ^
    -c 16384 ^
    -fa ^
    --cache-type-k q8_0 ^
    --cache-type-v q4_0 ^
    -t 8 ^
    --host 0.0.0.0 ^
    --port %PORT% ^
    --metrics ^
    -np 2

REM FLAGS:
REM  -ngl 99              All layers on GPU (full offload)
REM  -c 16384             16K context window
REM  -fa                  Flash Attention (Blackwell native)
REM  --cache-type-k q8_0  Quantize K cache (saves VRAM)
REM  --cache-type-v q4_0  Quantize V cache (saves more VRAM)
REM  -t 8                 CPU threads for pre/post processing
REM  -np 2                Handle 2 concurrent requests
REM  --metrics            Prometheus metrics endpoint
pause
