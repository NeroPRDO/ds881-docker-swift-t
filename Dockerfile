# ---------- Stage 1: Build ----------
FROM swift:5.9-jammy AS builder

# Diretório de trabalho
WORKDIR /app

# Copia apenas arquivos necessários primeiro (cache melhor)
COPY Package.swift .
COPY Package.resolved ./

# Resolve dependências
RUN swift package resolve

# Copia o resto do código
COPY . .

# Compila em modo release
RUN swift build -c release

FROM ubuntu:22.04

WORKDIR /app

# Dependências necessárias para runtime Swift
RUN apt-get update && apt-get install -y \
    libcurl4 \
    libxml2 \
    && rm -rf /var/lib/apt/lists/*

COPY --from=builder /App/.build/release/CalculatorApp /App/main

EXPOSE 8080

CMD ["./CalculatorApp"]