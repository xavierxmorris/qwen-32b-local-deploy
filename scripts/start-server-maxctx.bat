@echo off
REM ============================================================
REM  Qwen 32B - MAX CONTEXT Server (32K tokens)
REM  For long documents, code analysis, etc.
REM  WARNING: Uses ~29-31GB VRAM. Close other GPU apps first!
REM ============================================================

set LLAMA_DIR=C:\llm\llama-cpp
set MODEL=C:\llm\models\qwen2.5-32b-instruct-q5_k_m-00001-of-00006.gguf
set PORT=8080

echo ============================================================
echo  Starting Qwen 2.5 32B Instruct (Q5_K_M)
echo  Mode: MAX CONTEXT - 32K tokens
echo  WARNING: Uses ~30GB VRAM. Close Chrome/Edge first!
echo.
echo  Web UI:  http://localhost:%PORT%
echo  API:     http://localhost:%PORT%/v1/chat/completions
echo ============================================================
echo.

"%LLAMA_DIR%\llama-server.exe" ^
    --model "%MODEL%" ^
    -ngl 99 ^
    -c 32768 ^
    -fa ^
    --cache-type-k q4_0 ^
    --cache-type-v q4_0 ^
    -t 8 ^
    --host 0.0.0.0 ^
    --port %PORT% ^
    --metrics ^
    -np 1

pause
