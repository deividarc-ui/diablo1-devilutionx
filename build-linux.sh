#!/usr/bin/env bash
# Script de build para Linux
# Gera uma versão Release do DevilutionX para Linux
#
# Uso:
#   ./build-linux.sh                    # Build normal (sem testes)
#   ./build-linux.sh --install-deps     # Instala dependências automaticamente
#   BUILD_TESTING=ON ./build-linux.sh   # Build com testes habilitados
#   CLEAN_BUILD=1 ./build-linux.sh      # Limpa build anterior
#
# Configurações padrão personalizadas:
#   DEFAULT_WIDTH=1280 DEFAULT_HEIGHT=720 ./build-linux.sh
#   DEFAULT_PER_PIXEL_LIGHTING=ON ./build-linux.sh

set -euo pipefail

# Cores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Diretório de build
BUILD_DIR="${BUILD_DIR:-build-linux}"
BUILD_TYPE="${BUILD_TYPE:-Release}"

echo -e "${GREEN}=== Build DevilutionX para Linux ===${NC}"

# Verificar dependências básicas
echo -e "${YELLOW}Verificando dependências...${NC}"

# Verificar dependências de build
MISSING_DEPS=()
command -v cmake >/dev/null 2>&1 || MISSING_DEPS+=("cmake")
command -v g++ >/dev/null 2>&1 || MISSING_DEPS+=("g++")
command -v pkg-config >/dev/null 2>&1 || MISSING_DEPS+=("pkg-config")

# Verificar bibliotecas via pkg-config
pkg-config --exists sdl2 2>/dev/null || MISSING_DEPS+=("libsdl2-dev")
pkg-config --exists SDL2_image 2>/dev/null || MISSING_DEPS+=("libsdl2-image-dev")
pkg-config --exists libsodium 2>/dev/null || MISSING_DEPS+=("libsodium-dev")
pkg-config --exists libpng 2>/dev/null || MISSING_DEPS+=("libpng-dev")

# Verificar bzip2 (não tem pkg-config, verificar via cabeçalhos)
if [ ! -f "/usr/include/bzlib.h" ] && [ ! -f "/usr/local/include/bzlib.h" ]; then
    MISSING_DEPS+=("libbz2-dev")
fi

# Verificar fmt (pode não ter pkg-config em versões antigas)
if ! pkg-config --exists fmt 2>/dev/null && [ ! -f "/usr/include/fmt/format.h" ] && [ ! -f "/usr/local/include/fmt/format.h" ]; then
    MISSING_DEPS+=("libfmt-dev")
fi

# Verificar GTest apenas se BUILD_TESTING estiver habilitado
if [ "${BUILD_TESTING:-OFF}" = "ON" ]; then
    if ! pkg-config --exists gtest 2>/dev/null && [ ! -f "/usr/include/gtest/gtest.h" ] && [ ! -f "/usr/local/include/gtest/gtest.h" ]; then
        MISSING_DEPS+=("libgtest-dev")
    fi
    if ! pkg-config --exists gmock 2>/dev/null && [ ! -f "/usr/include/gmock/gmock.h" ] && [ ! -f "/usr/local/include/gmock/gmock.h" ]; then
        MISSING_DEPS+=("libgmock-dev")
    fi
fi

# Se houver dependências faltando
if [ ${#MISSING_DEPS[@]} -gt 0 ]; then
    # Verificar se o usuário quer instalar automaticamente
    if [[ "${1:-}" == "--install-deps" ]] || [[ "${1:-}" == "-i" ]]; then
        echo -e "${YELLOW}Instalando dependências faltando...${NC}"
        if command -v sudo >/dev/null 2>&1; then
            sudo apt-get update
            sudo apt-get install -y "${MISSING_DEPS[@]}"
            echo -e "${GREEN}Dependências instaladas com sucesso!${NC}"
        else
            echo -e "${RED}Erro: sudo não encontrado. Instale as dependências manualmente.${NC}" >&2
            exit 1
        fi
    else
        echo -e "${RED}Erro: As seguintes dependências estão faltando:${NC}"
        for dep in "${MISSING_DEPS[@]}"; do
            echo -e "  - ${RED}${dep}${NC}"
        done
        echo ""
        echo -e "${YELLOW}Opções:${NC}"
        echo -e "  1. Instalar automaticamente: ${GREEN}./build-linux.sh --install-deps${NC}"
        echo -e "  2. Instalar manualmente:"
        echo -e "     ${GREEN}sudo apt-get update${NC}"
        echo -e "     ${GREEN}sudo apt-get install -y ${MISSING_DEPS[*]}${NC}"
        echo ""
        echo -e "${YELLOW}Ou instale todas as dependências de uma vez:${NC}"
        echo -e "${GREEN}sudo apt-get install -y cmake g++ pkg-config libsdl2-dev libsdl2-image-dev libsodium-dev libpng-dev libbz2-dev libfmt-dev${NC}"
        exit 1
    fi
fi

echo -e "${GREEN}Todas as dependências básicas encontradas!${NC}"

# Verificar se estamos no diretório correto
if [ ! -f "CMakeLists.txt" ]; then
    echo -e "${RED}Erro: Execute este script a partir do diretório raiz do projeto DevilutionX${NC}" >&2
    exit 1
fi

# Verificar se smpq está disponível (opcional, necessário apenas para gerar devilutionx.mpq)
BUILD_MPQ="${BUILD_ASSETS_MPQ:-}"
if [ -z "${BUILD_MPQ}" ]; then
    if command -v smpq >/dev/null 2>&1; then
        BUILD_MPQ="ON"
        echo -e "${GREEN}smpq encontrado. Será gerado devilutionx.mpq${NC}"
    else
        BUILD_MPQ="OFF"
        echo -e "${YELLOW}smpq não encontrado. devilutionx.mpq não será gerado.${NC}"
        echo -e "${YELLOW}Para instalar: sudo apt-get install smpq${NC}"
    fi
fi

# Limpar build anterior se solicitado
if [ "${CLEAN_BUILD:-0}" = "1" ]; then
    echo -e "${YELLOW}Limpando build anterior...${NC}"
    rm -rf "${BUILD_DIR}"
fi

# Criar diretório de build
mkdir -p "${BUILD_DIR}"

# Configurar CMake
echo -e "${GREEN}Configurando CMake...${NC}"

# BUILD_TESTING padrão é OFF (desabilita testes para build mais rápido)
# Use BUILD_TESTING=ON para habilitar testes
BUILD_TESTING="${BUILD_TESTING:-OFF}"

if [ "${BUILD_TESTING}" = "OFF" ]; then
    echo -e "${YELLOW}Testes desabilitados (padrão). Use BUILD_TESTING=ON para habilitar.${NC}"
fi

CMAKE_ARGS=(
    -DCMAKE_BUILD_TYPE="${BUILD_TYPE}"
    -DCPACK=ON
    -DBUILD_ASSETS_MPQ="${BUILD_MPQ}"
    -DBUILD_TESTING="${BUILD_TESTING}"
)

# Valores padrão personalizados (definidos via variáveis de ambiente)
# Exemplo: DEFAULT_WIDTH=1280 DEFAULT_HEIGHT=720 ./build-linux.sh
if [ -n "${DEFAULT_WIDTH:-}" ]; then
    CMAKE_ARGS+=(-DDEFAULT_WIDTH="${DEFAULT_WIDTH}")
fi
if [ -n "${DEFAULT_HEIGHT:-}" ]; then
    CMAKE_ARGS+=(-DDEFAULT_HEIGHT="${DEFAULT_HEIGHT}")
fi
if [ -n "${DEFAULT_PER_PIXEL_LIGHTING:-}" ]; then
    CMAKE_ARGS+=(-DDEFAULT_PER_PIXEL_LIGHTING="${DEFAULT_PER_PIXEL_LIGHTING}")
fi

# Adicionar argumentos extras passados via linha de comando (ignorar --install-deps)
for arg in "${@}"; do
    if [[ "$arg" != "--install-deps" ]] && [[ "$arg" != "-i" ]]; then
        CMAKE_ARGS+=("$arg")
    fi
done

cmake -S. -B"${BUILD_DIR}" "${CMAKE_ARGS[@]}"

# Build
echo -e "${GREEN}Compilando...${NC}"
NPROC=$(getconf _NPROCESSORS_ONLN 2>/dev/null || echo "4")
cmake --build "${BUILD_DIR}" -j "${NPROC}"

# Gerar pacote
if [ "${PACKAGE:-1}" = "1" ]; then
    echo -e "${GREEN}Gerando pacote...${NC}"
    cmake --build "${BUILD_DIR}" --target package
fi

echo -e "${GREEN}=== Build concluído com sucesso! ===${NC}"
echo -e "Binário: ${BUILD_DIR}/devilutionx"
if [ -f "${BUILD_DIR}/devilutionx" ]; then
    echo -e "Tamanho: $(du -h "${BUILD_DIR}/devilutionx" | cut -f1)"
fi

if [ "${PACKAGE:-1}" = "1" ]; then
    echo -e "Pacotes gerados em: ${BUILD_DIR}/"
    ls -lh "${BUILD_DIR}"/devilutionx*.{deb,rpm,7z,tar.xz} 2>/dev/null || true
fi

