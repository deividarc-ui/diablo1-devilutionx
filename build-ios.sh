#!/usr/bin/env bash
# Script de build para iOS/iPhone
# Gera um app bundle e IPA do DevilutionX para iOS
# Nota: Este script requer macOS e Xcode

set -euo pipefail

# Cores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

BUILD_DIR="${BUILD_DIR:-build-ios}"
PLATFORM="${PLATFORM:-OS64}"  # OS64, SIMULATOR64, OS64COMBINED
BUILD_TYPE="${BUILD_TYPE:-Release}"
GENERATE_IPA="${GENERATE_IPA:-1}"

echo -e "${GREEN}=== Build DevilutionX para iOS ===${NC}"

# Verificar se estamos no macOS
if [[ "$(uname)" != "Darwin" ]]; then
    echo -e "${RED}Erro: Este script requer macOS e Xcode${NC}" >&2
    exit 1
fi

# Verificar se estamos no diretório correto
if [ ! -f "CMakeLists.txt" ]; then
    echo -e "${RED}Erro: Execute este script a partir do diretório raiz do projeto DevilutionX${NC}" >&2
    exit 1
fi

# Verificar dependências
echo -e "${YELLOW}Verificando dependências...${NC}"

command -v cmake >/dev/null 2>&1 || { 
    echo -e "${YELLOW}cmake não encontrado. Tentando instalar via Homebrew...${NC}"
    if command -v brew >/dev/null 2>&1; then
        brew install cmake
    else
        echo -e "${RED}Erro: cmake não encontrado. Instale com: brew install cmake${NC}" >&2
        exit 1
    fi
}

# Verificar se o toolchain do iOS existe
IOS_TOOLCHAIN="CMake/platforms/ios.toolchain.cmake"
if [ ! -f "${IOS_TOOLCHAIN}" ]; then
    echo -e "${RED}Erro: Toolchain iOS não encontrado: ${IOS_TOOLCHAIN}${NC}" >&2
    exit 1
fi

# Verificar Xcode
if ! command -v xcodebuild >/dev/null 2>&1; then
    echo -e "${RED}Erro: Xcode não encontrado. Instale o Xcode da App Store${NC}" >&2
    exit 1
fi

# Limpar build anterior se solicitado
if [ "${CLEAN_BUILD:-0}" = "1" ]; then
    echo -e "${YELLOW}Limpando build anterior...${NC}"
    rm -rf "${BUILD_DIR}"
fi

# Criar diretório de build
mkdir -p "${BUILD_DIR}"

# Configurar CMake
echo -e "${GREEN}Configurando CMake para iOS (${PLATFORM})...${NC}"
cmake -S. -B"${BUILD_DIR}" \
    -DCMAKE_TOOLCHAIN_FILE="${IOS_TOOLCHAIN}" \
    -DENABLE_BITCODE=0 \
    -DPLATFORM="${PLATFORM}" \
    -DCMAKE_BUILD_TYPE="${BUILD_TYPE}" \
    "${@}"

# Build
echo -e "${GREEN}Compilando...${NC}"
NPROC=$(sysctl -n hw.physicalcpu 2>/dev/null || echo "4")
cmake --build "${BUILD_DIR}" -j "${NPROC}" --config "${BUILD_TYPE}"

# Verificar se o app foi gerado
APP_PATH="${BUILD_DIR}/devilutionx.app"
if [ ! -d "${APP_PATH}" ]; then
    echo -e "${RED}Erro: App bundle não foi gerado em ${APP_PATH}${NC}" >&2
    exit 1
fi

echo -e "${GREEN}=== Build concluído com sucesso! ===${NC}"
echo -e "App bundle: ${APP_PATH}"

# Gerar IPA se solicitado
if [ "${GENERATE_IPA}" = "1" ] && [ "${PLATFORM}" != "SIMULATOR64" ]; then
    echo -e "${GREEN}Gerando IPA...${NC}"
    
    IPA_DIR="${BUILD_DIR}/ipa"
    rm -rf "${IPA_DIR}"
    mkdir -p "${IPA_DIR}/Payload"
    
    cp -R "${APP_PATH}" "${IPA_DIR}/Payload/"
    
    cd "${IPA_DIR}"
    zip -r "../devilutionx.ipa" Payload
    cd ../..
    
    IPA_PATH="${BUILD_DIR}/devilutionx.ipa"
    if [ -f "${IPA_PATH}" ]; then
        IPA_SIZE=$(du -h "${IPA_PATH}" | cut -f1)
        echo -e "${GREEN}IPA gerado: ${IPA_PATH}${NC}"
        echo -e "Tamanho: ${IPA_SIZE}"
    fi
fi

# Informações adicionais
echo -e "\n${YELLOW}Notas:${NC}"
echo -e "- Para testar no simulador, use: ${YELLOW}PLATFORM=SIMULATOR64 ./build-ios.sh${NC}"
echo -e "- Para gerar apenas o app bundle sem IPA, use: ${YELLOW}GENERATE_IPA=0 ./build-ios.sh${NC}"
echo -e "- Para limpar e rebuildar, use: ${YELLOW}CLEAN_BUILD=1 ./build-ios.sh${NC}"

