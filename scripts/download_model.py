"""
Download Qwen 2.5 32B Instruct Q5_K_M GGUF model with resume support.

Usage:
    python download_model.py                    # Downloads Q5_K_M (default)
    python download_model.py --quant q4_k_m     # Downloads Q4_K_M
    python download_model.py --quant q6_k       # Downloads Q6_K
"""

import argparse
import os
import time

from huggingface_hub import hf_hub_download

REPO = "Qwen/Qwen2.5-32B-Instruct-GGUF"
LOCAL_DIR = r"C:\llm\models"

# Available quantizations and their part counts
QUANT_PARTS = {
    "q3_k_m": 5,
    "q4_0": 5,
    "q4_k_m": 5,
    "q5_0": 6,
    "q5_k_m": 6,
    "q6_k": 7,
    "q8_0": 9,
}


def main():
    parser = argparse.ArgumentParser(description="Download Qwen 32B GGUF model")
    parser.add_argument(
        "--quant",
        default="q5_k_m",
        choices=QUANT_PARTS.keys(),
        help="Quantization to download (default: q5_k_m)",
    )
    parser.add_argument(
        "--output-dir",
        default=LOCAL_DIR,
        help=f"Output directory (default: {LOCAL_DIR})",
    )
    args = parser.parse_args()

    quant = args.quant
    parts = QUANT_PARTS[quant]
    output_dir = args.output_dir

    os.makedirs(output_dir, exist_ok=True)

    print(f"{'='*60}")
    print(f"  Downloading Qwen 2.5 32B Instruct - {quant.upper()}")
    print(f"  Parts: {parts}")
    print(f"  Output: {output_dir}")
    print(f"{'='*60}")
    print()

    start = time.time()

    for i in range(1, parts + 1):
        fname = f"qwen2.5-32b-instruct-{quant}-{i:05d}-of-{parts:05d}.gguf"
        dest = os.path.join(output_dir, fname)

        if os.path.exists(dest):
            size_gb = os.path.getsize(dest) / (1024**3)
            print(f"[{i}/{parts}] Already exists: {fname} ({size_gb:.2f} GB) - skipping")
            continue

        print(f"[{i}/{parts}] Downloading: {fname}")
        path = hf_hub_download(repo_id=REPO, filename=fname, local_dir=output_dir)
        size_gb = os.path.getsize(path) / (1024**3)
        print(f"[{i}/{parts}] Complete: {size_gb:.2f} GB")

    elapsed = time.time() - start

    total = sum(
        os.path.getsize(os.path.join(output_dir, f))
        for f in os.listdir(output_dir)
        if f.endswith(".gguf") and quant in f
    )

    print()
    print(f"{'='*60}")
    print(f"  Download complete!")
    print(f"  Total size: {total / (1024**3):.2f} GB")
    print(f"  Time: {elapsed/60:.1f} minutes")
    print(f"  Location: {output_dir}")
    print(f"{'='*60}")


if __name__ == "__main__":
    main()
