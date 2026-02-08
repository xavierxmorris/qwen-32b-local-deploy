@echo off
REM ============================================================
REM  Benchmark Qwen 32B - Measure token generation speed
REM ============================================================

set LLAMA_DIR=C:\llm\llama-cpp
set MODEL=C:\llm\models\qwen2.5-32b-instruct-q5_k_m-00001-of-00006.gguf

echo ============================================================
echo  Benchmarking Qwen 2.5 32B (Q5_K_M)
echo  This measures prompt processing and generation speed.
echo ============================================================
echo.

"%LLAMA_DIR%\llama-bench.exe" ^
    --model "%MODEL%" ^
    -ngl 99 ^
    -fa 1 ^
    -t 8

echo.
echo Benchmark complete!
pause
