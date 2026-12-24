FROM rocm/pytorch:rocm10.2.0_ubuntu24.04_py3.12_pytorch_release_2.15.0

ARG IRODORI_COMMIT=7f0f5ff6230574677b7cdfe6152fce781a02e3f4

ENV DEBIAN_FRONTEND=noninteractive \
    PYTHONUNBUFFERED=1 \
    UV_SYSTEM_PYTHON=1 \
    HF_HOME=/cache/huggingface

RUN apt-get update && apt-get install -y --no-install-recommends \
    git \
    ffmpeg \
    curl \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

COPY --from=ghcr.io/astral-sh/uv:0.14.0 /uv /uvx /bin/

WORKDIR /app

RUN git clone https://github.com/Aratako/Irodori-TTS.git . && \
    git checkout "${IRODORI_COMMIT}"

RUN uv export --no-hashes --no-emit-project \
    --no-emit-package torch \
    --no-emit-package torchaudio \
    --no-emit-package torchvision \
    --no-emit-package triton \
    --no-emit-package pytorch-triton-rocm \
    -o requirements.txt && \
    uv pip install --system --no-cache -r requirements.txt && \
    uv pip install --system --no-cache --no-deps . && \
    uv pip install --system --no-cache --force-reinstall --no-deps --index-url https://download.pytorch.org/whl/cpu torchcodec==0.17.0

RUN ln -sf /usr/local/lib/python3.12/dist-packages/_rocm_sdk_devel/lib/librocdxg.so.1 /usr/local/lib/librocdxg.so && ldconfig

CMD ["python3", "gradio_app.py", "--server-name", "0.0.0.0", "--server-port", "7860"]
