# Deploy Qwen 2.5 32B Locally on Windows with NVIDIA Blackwell GPU

A complete step-by-step guide to deploy **Qwen 2.5 32B Instruct** locally on Windows 11 using **llama.cpp** with full NVIDIA GPU acceleration. Optimized for Blackwell architecture GPUs (RTX 4500/4600/4700/5000 series).

![License](https://img.shields.io/badge/license-MIT-blue.svg)
![Platform](https://img.shields.io/badge/platform-Windows%2011-0078D6.svg)
![GPU](https://img.shields.io/badge/GPU-NVIDIA%20Blackwell-76B900.svg)

## Table of Contents

- [Overview](#overview)
- [Hardware Requirements](#hardware-requirements)
- [Quantization Guide](#quantization-guide)
- [Step 1: Verify GPU & Drivers](#step-1-verify-gpu--drivers)
- [Step 2: Install Prerequisites](#step-2-install-prerequisites)
- [Step 3: Download llama.cpp](#step-3-download-llamacpp-with-cuda)
- [Step 4: Download the Model](#step-4-download-the-model)
- [Step 5: Launch the Server](#step-5-launch-the-server)
- [Step 6: Interactive Chat](#step-6-interactive-chat)
- [Step 7: Benchmark](#step-7-benchmark-your-setup)
- [GPU Optimization Guide](#gpu-optimization-guide)
- [API Usage Examples](#api-usage-examples)
- [Troubleshooting](#troubleshooting)
- [Scripts Reference](#scripts-reference)

---

## Overview

This guide uses **llama.cpp** (not Ollama/LM Studio) for **maximum control** over:
- GPU layer offloading
- KV cache quantization
- Context window sizing
- Flash Attention
- Parallel request handling
- OpenAI-compatible API serving

The server exposes an **OpenAI-compatible API** at `http://localhost:8080/v1`, letting you use it with any tool that supports the OpenAI API format.

---

## Hardware Requirements

### Minimum
| Component | Requirement |
|-----------|------------|
| **GPU** | NVIDIA GPU with 16GB+ VRAM (RTX 3090, 4090, A4000+) |
| **RAM** | 16GB system RAM |
| **Disk** | 30GB free space |
| **OS** | Windows 10/11 64-bit |
| **Driver** | NVIDIA 535+ (CUDA 12.x) or 570+ (CUDA 13.x for Blackwell) |

### Recommended (What this guide is optimized for)
| Component | Specs |
|-----------|-------|
| **GPU** | NVIDIA RTX PRO 4500 Blackwell — 32GB VRAM |
| **RAM** | 64GB DDR5 |
| **Disk** | NVMe SSD with 50GB+ free |
| **OS** | Windows 11 |
| **Driver** | 580+ with CUDA 13.0 |

---

## Quantization Guide

Choose your quantization based on available VRAM:

| Quantization | Model Size | VRAM (model only) | VRAM (+ 8K ctx) | Quality | Recommended For |
|-------------|-----------|-------------------|-----------------|---------|-----------------|
| **Q3_K_M** | ~15 GB | ~15 GB | ~17 GB | Acceptable | 16GB VRAM GPUs |
| **Q4_K_M** | ~19 GB | ~19 GB | ~21 GB | Good | 24GB VRAM GPUs |
| **Q5_K_M** | ~23 GB | ~23 GB | ~25 GB | Very Good | **32GB VRAM GPUs** ★ |
| **Q6_K** | ~27 GB | ~27 GB | ~29 GB | Excellent | 32GB+ with small context |
| **Q8_0** | ~34 GB | ~34 GB | ~36 GB | Near-lossless | 48GB+ VRAM GPUs |

> **This guide uses Q5_K_M** — the optimal balance of quality and performance for 32GB VRAM.

---

## Step 1: Verify GPU & Drivers

Open PowerShell and verify your NVIDIA setup:

```powershell
# Check GPU model, driver version, CUDA version, and VRAM
nvidia-smi
```

You should see:
- Your GPU model and VRAM
- Driver version (need 535+ for CUDA 12, 570+ for CUDA 13/Blackwell)
- CUDA version

If `nvidia-smi` is not found, [install NVIDIA drivers](https://www.nvidia.com/drivers).

Check power configuration:
```powershell
# Verify power limit is at maximum
nvidia-smi -q -d POWER | Select-String "Power Limit"
```

---

## Step 2: Install Prerequisites

### Python 3.10+
Download from [python.org](https://www.python.org/downloads/) if not installed.

```powershell
python --version  # Verify: should be 3.10+
```

### Hugging Face Hub (for model downloads)
```powershell
pip install --upgrade huggingface-hub
```

### Create working directory
```powershell
New-Item -ItemType Directory -Force -Path "C:\llm\models"
New-Item -ItemType Directory -Force -Path "C:\llm\llama-cpp"
```

---

## Step 3: Download llama.cpp with CUDA

### Option A: Automated (recommended)

```powershell
cd C:\llm

# Fetch latest release info
$releases = Invoke-RestMethod -Uri "https://api.github.com/repos/ggml-org/llama.cpp/releases/latest"
$tag = $releases.tag_name
Write-Host "Latest release: $tag"

# List available CUDA builds
$releases.assets | Where-Object { $_.name -match "win.*cuda" } | Select-Object name
```

Download the appropriate CUDA version:
- **CUDA 13.x** — for Blackwell GPUs (RTX 4500/4600/5000 etc.)
- **CUDA 12.x** — for Ampere/Ada GPUs (RTX 3090/4090 etc.)

```powershell
# For Blackwell (CUDA 13.x):
$mainBin = $releases.assets | Where-Object { $_.name -match "llama-.*-bin-win-cuda-13.*-x64\.zip$" }
$cudart = $releases.assets | Where-Object { $_.name -match "cudart-.*-win-cuda-13.*-x64\.zip$" }

# For Ampere/Ada (CUDA 12.x):
# $mainBin = $releases.assets | Where-Object { $_.name -match "llama-.*-bin-win-cuda-12.*-x64\.zip$" }
# $cudart = $releases.assets | Where-Object { $_.name -match "cudart-.*-win-cuda-12.*-x64\.zip$" }

# Download
Invoke-WebRequest -Uri $mainBin.browser_download_url -OutFile "llama-bin.zip"
Invoke-WebRequest -Uri $cudart.browser_download_url -OutFile "cudart.zip"

# Extract (CUDA runtime overlays on top of main binary)
Expand-Archive -Path "llama-bin.zip" -DestinationPath "C:\llm\llama-cpp" -Force
Expand-Archive -Path "cudart.zip" -DestinationPath "C:\llm\llama-cpp" -Force

# Cleanup
Remove-Item "llama-bin.zip", "cudart.zip" -Force
```

### Option B: Manual download

1. Go to [llama.cpp releases](https://github.com/ggml-org/llama.cpp/releases/latest)
2. Download `llama-bXXXX-bin-win-cuda-13.1-x64.zip` (or 12.4 for older GPUs)
3. Download `cudart-llama-bin-win-cuda-13.1-x64.zip`
4. Extract both to `C:\llm\llama-cpp` (extract cudart second to overwrite)

### Verify installation
```powershell
# Should list llama-server.exe, llama-cli.exe, etc.
Get-ChildItem "C:\llm\llama-cpp" -Filter "llama-*.exe" | Select-Object Name
```

---

## Step 4: Download the Model

### Option A: Python script with resume support (recommended)

Save and run `scripts/download_model.py`:

```powershell
python C:\llm\scripts\download_model.py
```

This script:
- Downloads all 6 parts of Q5_K_M (~23GB total)
- Automatically resumes interrupted downloads
- Skips already-downloaded parts

### Option B: Manual download with huggingface-cli

```powershell
# List available quantizations
python -c "
from huggingface_hub import list_repo_files
files = list_repo_files('Qwen/Qwen2.5-32B-Instruct-GGUF')
for f in sorted(files):
    if f.endswith('.gguf'):
        print(f)
"
```

```powershell
# Download Q5_K_M (6 parts, ~3.7 GB each)
python -c "
from huggingface_hub import hf_hub_download
for i in range(1, 7):
    fname = f'qwen2.5-32b-instruct-q5_k_m-{i:05d}-of-00006.gguf'
    print(f'Downloading {i}/6: {fname}')
    hf_hub_download('Qwen/Qwen2.5-32B-Instruct-GGUF', fname, local_dir=r'C:\llm\models')
"
```

### Verify download
```powershell
Get-ChildItem "C:\llm\models\*.gguf" | Select-Object Name, @{N="GB";E={[math]::Round($_.Length/1GB,2)}}
# Should show 6 files, ~3.7 GB each, ~23 GB total
```

---

## Step 5: Launch the Server

### Standard server (16K context, 2 parallel slots)

```powershell
C:\llm\llama-cpp\llama-server.exe `
    --model "C:\llm\models\qwen2.5-32b-instruct-q5_k_m-00001-of-00006.gguf" `
    -ngl 99 `
    -c 16384 `
    -fa `
    --cache-type-k q8_0 `
    --cache-type-v q4_0 `
    -t 8 `
    --host 0.0.0.0 `
    --port 8080 `
    --metrics `
    -np 2
```

Or use the batch script:
```powershell
C:\llm\scripts\start-server.bat
```

### High-context server (32K tokens)

```powershell
C:\llm\llama-cpp\llama-server.exe `
    --model "C:\llm\models\qwen2.5-32b-instruct-q5_k_m-00001-of-00006.gguf" `
    -ngl 99 `
    -c 32768 `
    -fa `
    --cache-type-k q4_0 `
    --cache-type-v q4_0 `
    -t 8 `
    --host 0.0.0.0 `
    --port 8080 `
    -np 1
```

### Key flags explained

| Flag | Purpose |
|------|---------|
| `-ngl 99` | Offload ALL layers to GPU — zero CPU inference |
| `-c 16384` | Context window: 16K tokens (~4GB KV cache) |
| `-fa` | Flash Attention — 30-40% faster, uses less VRAM (native on Blackwell) |
| `--cache-type-k q8_0` | Quantize K cache — saves VRAM |
| `--cache-type-v q4_0` | Quantize V cache — saves even more VRAM |
| `-t 8` | CPU threads for pre/post processing |
| `-np 2` | Parallel slots (handle 2 concurrent requests) |
| `--metrics` | Enable Prometheus metrics at `/metrics` |

Once started, access:
- **Web UI**: http://localhost:8080
- **API**: http://localhost:8080/v1/chat/completions

---

## Step 6: Interactive Chat

For direct terminal chat (no server needed):

```powershell
C:\llm\llama-cpp\llama-cli.exe `
    --model "C:\llm\models\qwen2.5-32b-instruct-q5_k_m-00001-of-00006.gguf" `
    -ngl 99 `
    -c 8192 `
    -fa `
    --cache-type-k q8_0 `
    --cache-type-v q4_0 `
    -t 8 `
    -cnv `
    --temp 0.7 `
    --top-p 0.9 `
    --repeat-penalty 1.1
```

Or use the batch script:
```powershell
C:\llm\scripts\chat.bat
```

---

## Step 7: Benchmark Your Setup

Run the built-in benchmark:

```powershell
C:\llm\llama-cpp\llama-bench.exe `
    --model "C:\llm\models\qwen2.5-32b-instruct-q5_k_m-00001-of-00006.gguf" `
    -ngl 99 `
    -fa 1 `
    -t 8
```

### Expected performance (RTX PRO 4500 Blackwell, 32GB)

| Metric | Expected |
|--------|----------|
| Prompt processing | 800-1200 tok/s |
| Token generation | 20-35 tok/s |
| VRAM usage (16K ctx) | ~25 GB |
| VRAM usage (32K ctx) | ~29 GB |

---

## GPU Optimization Guide

### Blackwell-Specific Features

| Feature | Flag | Benefit |
|---------|------|---------|
| **Flash Attention** | `-fa` | Native Blackwell support, 30-40% faster |
| **FP4 Tensor Cores** | Use Q4 variants | Hardware-accelerated 4-bit compute |
| **KV Cache Quantization** | `--cache-type-k q8_0 --cache-type-v q4_0` | 2x effective context length |

### VRAM Budget Calculator

```
Base model (Q5_K_M):             ~23 GB
KV cache per 1K context:         ~0.25 GB (with q8_0/q4_0 cache)
Overhead:                        ~0.5 GB
─────────────────────────────────────────
Total = 23 + (context_K × 0.25) + 0.5

Examples for 32GB VRAM GPU:
  8K context:  23 + 2.0 + 0.5 = 25.5 GB  ✅ (6.5 GB headroom)
  16K context: 23 + 4.0 + 0.5 = 27.5 GB  ✅ (4.5 GB headroom)
  32K context: 23 + 8.0 + 0.5 = 31.5 GB  ✅ (tight but works)
```

### System-Level Optimizations

```powershell
# Monitor GPU utilization during inference
nvidia-smi -l 1

# Check what's using VRAM (close unnecessary GPU apps)
nvidia-smi --query-compute-apps=pid,name,used_memory --format=csv

# For maximum VRAM: close Chrome, Edge, Spotify before launching
```

### Windows Virtual Memory (if RAM < 32GB)

If you have limited system RAM, increase the pagefile:
1. Open **System → About → Advanced system settings**
2. **Performance → Settings → Advanced → Virtual Memory**
3. Set **Custom size**: Initial 32768 MB, Maximum 65536 MB

---

## API Usage Examples

The server is OpenAI-compatible. Use any OpenAI client:

### cURL
```bash
curl http://localhost:8080/v1/chat/completions \
  -H "Content-Type: application/json" \
  -d '{
    "model": "qwen2.5-32b",
    "messages": [{"role": "user", "content": "Explain quantum computing in simple terms"}],
    "max_tokens": 500,
    "temperature": 0.7
  }'
```

### Python (OpenAI SDK)
```python
from openai import OpenAI

client = OpenAI(
    base_url="http://localhost:8080/v1",
    api_key="not-needed"  # llama.cpp doesn't require a key
)

response = client.chat.completions.create(
    model="qwen2.5-32b",
    messages=[
        {"role": "system", "content": "You are a helpful assistant."},
        {"role": "user", "content": "Write a Python function to sort a list using quicksort"}
    ],
    temperature=0.7,
    max_tokens=1000
)

print(response.choices[0].message.content)
```

### JavaScript/TypeScript
```typescript
const response = await fetch("http://localhost:8080/v1/chat/completions", {
  method: "POST",
  headers: { "Content-Type": "application/json" },
  body: JSON.stringify({
    model: "qwen2.5-32b",
    messages: [{ role: "user", content: "Hello!" }],
    stream: true // supports streaming
  })
});
```

### Use with Open WebUI (ChatGPT-like interface)
```powershell
# Install Docker Desktop first, then:
docker run -d -p 3000:8080 \
  -e OPENAI_API_BASE_URL=http://host.docker.internal:8080/v1 \
  -e OPENAI_API_KEY=not-needed \
  --name open-webui \
  ghcr.io/open-webui/open-webui:main
```

Then open http://localhost:3000 for a full ChatGPT-like UI.

---

## Troubleshooting

### "CUDA error: out of memory"
- Reduce context: `-c 8192` instead of `-c 16384`
- Use smaller quantization: Q4_K_M instead of Q5_K_M
- Close Chrome/Edge/games that use VRAM
- Reduce parallel slots: `-np 1`

### Slow generation speed
- Verify GPU offload: check `nvidia-smi` shows high VRAM usage and GPU-Util
- Ensure `-ngl 99` is set (offload all layers)
- Enable Flash Attention: add `-fa` flag
- Check that the CUDA build is being used (not CPU-only)

### "Failed to load model"
- Verify all 6 GGUF parts are in the same directory
- Point `--model` to part 1 (`-00001-of-00006.gguf`) — llama.cpp finds the rest
- Check file integrity: each part should be ~3.7 GB

### llama-server crashes immediately
- Ensure CUDA runtime DLLs are present: `cublas64_*.dll`, `cudart64_*.dll` in llama-cpp folder
- Re-extract the `cudart-*.zip` over the llama-cpp directory
- Update NVIDIA drivers to latest

### Server starts but no GPU acceleration
- Run `nvidia-smi` during inference — GPU-Util should be >50%
- Check the server startup log for "CUDA" mentions
- Verify VRAM usage matches expected (~23 GB for Q5_K_M)

---

## Scripts Reference

| Script | Description |
|--------|-------------|
| [`scripts/start-server.bat`](scripts/start-server.bat) | Start OpenAI API server (16K ctx, 2 slots) |
| [`scripts/start-server-maxctx.bat`](scripts/start-server-maxctx.bat) | Start server with 32K context |
| [`scripts/chat.bat`](scripts/chat.bat) | Interactive terminal chat |
| [`scripts/benchmark.bat`](scripts/benchmark.bat) | Run performance benchmark |
| [`scripts/download_model.py`](scripts/download_model.py) | Download model with resume support |
| [`scripts/test-server.bat`](scripts/test-server.bat) | Send test request to running server |

---

## Directory Structure

```
C:\llm\
├── llama-cpp\              # llama.cpp binaries + CUDA runtime
│   ├── llama-server.exe    # API server
│   ├── llama-cli.exe       # Interactive chat
│   ├── llama-bench.exe     # Benchmark tool
│   ├── cublas64_13.dll     # CUDA libraries
│   └── ...
├── models\                 # Model files (not tracked in git)
│   ├── qwen2.5-32b-instruct-q5_k_m-00001-of-00006.gguf
│   ├── qwen2.5-32b-instruct-q5_k_m-00002-of-00006.gguf
│   ├── qwen2.5-32b-instruct-q5_k_m-00003-of-00006.gguf
│   ├── qwen2.5-32b-instruct-q5_k_m-00004-of-00006.gguf
│   ├── qwen2.5-32b-instruct-q5_k_m-00005-of-00006.gguf
│   └── qwen2.5-32b-instruct-q5_k_m-00006-of-00006.gguf
└── scripts\                # Launch & utility scripts
    ├── start-server.bat
    ├── start-server-maxctx.bat
    ├── chat.bat
    ├── benchmark.bat
    ├── download_model.py
    └── test-server.bat
```

---

## License

MIT — use this guide freely.

## Credits

- [Qwen 2.5](https://github.com/QwenLM/Qwen2.5) by Alibaba Cloud
- [llama.cpp](https://github.com/ggml-org/llama.cpp) by Georgi Gerganov
- GGUF quantizations from [Qwen/Qwen2.5-32B-Instruct-GGUF](https://huggingface.co/Qwen/Qwen2.5-32B-Instruct-GGUF)
