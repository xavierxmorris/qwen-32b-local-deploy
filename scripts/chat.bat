@echo off
REM ============================================================
REM  Qwen 32B - Interactive Chat (no server needed)
REM  Type your message and press Enter. Type /bye to quit.
REM ============================================================

set LLAMA_DIR=C:\llm\llama-cpp
set MODEL=C:\llm\models\qwen2.5-32b-instruct-q5_k_m-00001-of-00006.gguf

echo ============================================================
echo  Qwen 2.5 32B Interactive Chat
echo  Type your message and press Enter.
echo  Type /bye to quit.
echo ============================================================
echo.

"%LLAMA_DIR%\llama-cli.exe" ^
    --model "%MODEL%" ^
    -ngl 99 ^
    -c 8192 ^
    -fa ^
    --cache-type-k q8_0 ^
    --cache-type-v q4_0 ^
    -t 8 ^
    -cnv ^
    --temp 0.7 ^
    --top-p 0.9 ^
    --repeat-penalty 1.1

pause
