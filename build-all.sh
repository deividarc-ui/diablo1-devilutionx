#!/usr/bin/env bash
# Script master para build de todas as plataformas
# Permite escolher qual plataforma buildar

set -euo pipefail

# Cores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

show_help() {
    cat << EOF
${GREEN}DevilutionX - Script de Build${NC}

Uso: $0 [opções] [plataforma]

Plataformas:
  linux      - Build para Linux (padrão)
  android    - Build para Android
  ios        - Build para iOS/iPhone (requer macOS)
  all        - Build para todas as plataformas disponíveis

Opções:
  -h, --help     Mostra esta ajuda
  -c, --clean    Limpa build anterior antes de compilar
  -d, --debug    Build em modo Debug (padrão: Release)
  --no-package   Não gera pacote (apenas para Linux)

Exemplos:
  $0                    # Build Linux
  $0 linux              # Build Linux
  $0 android            # Build Android
  $0 ios                # Build iOS (macOS apenas)
  $0 -c linux           # Limpa e builda Linux
  $0 -d android         # Build Android em modo Debug
  $0 all                # Build todas as plataformas

Variáveis de ambiente:
  BUILD_DIR      - Diretório de build (padrão: build-<plataforma>)
  BUILD_TYPE     - Tipo de build: Release ou Debug
  CLEAN_BUILD    - 1 para limpar build anterior
  PACKAGE        - 1 para gerar pacote (Linux)
  GENERATE_IPA   - 1 para gerar IPA (iOS)
  PLATFORM       - Plataforma iOS: OS64, SIMULATOR64, OS64COMBINED
EOF
}

# Parse argumentos
PLATFORM=""
CLEAN_BUILD=0
BUILD_TYPE="Release"
PACKAGE=1
GENERATE_IPA=1

while [[ $# -gt 0 ]]; do
    case $1 in
        -h|--help)
            show_help
            exit 0
            ;;
        -c|--clean)
            CLEAN_BUILD=1
            shift
            ;;
        -d|--debug)
            BUILD_TYPE="Debug"
            shift
            ;;
        --no-package)
            PACKAGE=0
            shift
            ;;
        linux|android|ios|all)
            PLATFORM="$1"
            shift
            ;;
        *)
            echo -e "${RED}Erro: Opção desconhecida: $1${NC}" >&2
            show_help
            exit 1
            ;;
    esac
done

# Se nenhuma plataforma foi especificada, usar Linux como padrão
if [ -z "$PLATFORM" ]; then
    PLATFORM="linux"
fi

# Exportar variáveis de ambiente
export CLEAN_BUILD
export BUILD_TYPE
export PACKAGE
export GENERATE_IPA

build_linux() {
    echo -e "\n${BLUE}═══════════════════════════════════════${NC}"
    echo -e "${BLUE}  Build Linux${NC}"
    echo -e "${BLUE}═══════════════════════════════════════${NC}\n"
    "${SCRIPT_DIR}/build-linux.sh"
}

build_android() {
    echo -e "\n${BLUE}═══════════════════════════════════════${NC}"
    echo -e "${BLUE}  Build Android${NC}"
    echo -e "${BLUE}═══════════════════════════════════════${NC}\n"
    "${SCRIPT_DIR}/build-android.sh"
}

build_ios() {
    echo -e "\n${BLUE}═══════════════════════════════════════${NC}"
    echo -e "${BLUE}  Build iOS${NC}"
    echo -e "${BLUE}═══════════════════════════════════════${NC}\n"
    
    # Verificar se estamos no macOS
    if [[ "$(uname)" != "Darwin" ]]; then
        echo -e "${YELLOW}Aviso: Build iOS requer macOS. Pulando...${NC}"
        return 0
    fi
    
    "${SCRIPT_DIR}/build-ios.sh"
}

# Executar build(s)
case "$PLATFORM" in
    linux)
        build_linux
        ;;
    android)
        build_android
        ;;
    ios)
        build_ios
        ;;
    all)
        build_linux
        build_android
        build_ios
        ;;
    *)
        echo -e "${RED}Erro: Plataforma desconhecida: $PLATFORM${NC}" >&2
        show_help
        exit 1
        ;;
esac

echo -e "\n${GREEN}═══════════════════════════════════════${NC}"
echo -e "${GREEN}  Todos os builds concluídos!${NC}"
echo -e "${GREEN}═══════════════════════════════════════${NC}\n"

