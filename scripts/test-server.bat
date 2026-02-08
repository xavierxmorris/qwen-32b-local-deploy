@echo off
REM ============================================================
REM  Test the running Qwen 32B server
REM  Make sure start-server.bat is running first!
REM ============================================================

echo Sending test request to http://localhost:8080 ...
echo.

curl -s http://localhost:8080/v1/chat/completions ^
  -H "Content-Type: application/json" ^
  -d "{\"model\": \"qwen2.5-32b\", \"messages\": [{\"role\": \"user\", \"content\": \"Write a haiku about GPU computing.\"}], \"max_tokens\": 100, \"temperature\": 0.7}"

echo.
echo.
echo ---
echo Server endpoints:
echo   Web UI:     http://localhost:8080
echo   Chat API:   http://localhost:8080/v1/chat/completions
echo   Completions: http://localhost:8080/v1/completions
echo   Models:     http://localhost:8080/v1/models
echo   Health:     http://localhost:8080/health
echo   Metrics:    http://localhost:8080/metrics
pause
