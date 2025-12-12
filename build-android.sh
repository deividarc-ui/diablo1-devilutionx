#!/usr/bin/env bash
# Script de build para Android
# Gera APK do DevilutionX para Android
#
# Uso:
#   ./build-android.sh                    # Build debug (padrão)
#   BUILD_TYPE=release ./build-android.sh # Build release
#   CLEAN_BUILD=1 ./build-android.sh      # Limpa build anterior
#
# O script verifica e instala automaticamente o CMake 3.31.0+ no Android SDK
# se necessário.

set -euo pipefail

# Cores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

BUILD_TYPE="${BUILD_TYPE:-debug}"
ANDROID_PROJECT_DIR="android-project"

echo -e "${GREEN}=== Build DevilutionX para Android ===${NC}"

# Verificar se estamos no diretório correto
if [ ! -d "${ANDROID_PROJECT_DIR}" ]; then
    echo -e "${RED}Erro: Execute este script a partir do diretório raiz do projeto DevilutionX${NC}" >&2
    exit 1
fi

# Verificar dependências
echo -e "${YELLOW}Verificando dependências...${NC}"

# Verificar Java
if ! command -v java >/dev/null 2>&1; then
    echo -e "${RED}Erro: Java não encontrado. Instale o JDK 17 ou superior${NC}" >&2
    exit 1
fi

# Verificar se Android SDK está configurado
if [ -z "${ANDROID_HOME:-}" ] && [ -z "${ANDROID_SDK_ROOT:-}" ]; then
    echo -e "${YELLOW}Aviso: ANDROID_HOME ou ANDROID_SDK_ROOT não está configurado${NC}"
    echo -e "${YELLOW}Configure a variável de ambiente ANDROID_HOME apontando para o Android SDK${NC}"
    echo -e "${YELLOW}Exemplo: export ANDROID_HOME=\$HOME/Android/Sdk${NC}"
    
    # Tentar encontrar automaticamente
    if [ -d "$HOME/Android/Sdk" ]; then
        export ANDROID_HOME="$HOME/Android/Sdk"
        echo -e "${GREEN}Usando ANDROID_HOME=$ANDROID_HOME${NC}"
    else
        echo -e "${RED}Erro: Não foi possível encontrar o Android SDK${NC}" >&2
        exit 1
    fi
else
    # Usar ANDROID_HOME ou ANDROID_SDK_ROOT
    if [ -n "${ANDROID_HOME:-}" ]; then
        export ANDROID_HOME
    else
        export ANDROID_HOME="${ANDROID_SDK_ROOT}"
    fi
fi

# Verificar e instalar CMake no Android SDK
echo -e "${YELLOW}Verificando CMake no Android SDK...${NC}"
CMAKE_REQUIRED_VERSION="3.31.0"
CMAKE_SDK_PATH="${ANDROID_HOME}/cmake"

# Verificar se CMake está instalado no SDK (verificar se existe qualquer versão >= 3.31.0)
CMAKE_FOUND=0
if [ -d "${CMAKE_SDK_PATH}" ]; then
    # Verificar se existe a versão exata
    if [ -d "${CMAKE_SDK_PATH}/${CMAKE_REQUIRED_VERSION}" ]; then
        CMAKE_FOUND=1
    else
        # Verificar se existe alguma versão >= 3.31.0
        for cmake_dir in "${CMAKE_SDK_PATH}"/*; do
            if [ -d "${cmake_dir}" ]; then
                cmake_ver=$(basename "${cmake_dir}")
                # Comparar versões (formato simples: 3.31.0)
                if [ "$(printf '%s\n' "${CMAKE_REQUIRED_VERSION}" "${cmake_ver}" | sort -V | head -n1)" = "${CMAKE_REQUIRED_VERSION}" ]; then
                    CMAKE_FOUND=1
                    break
                fi
            fi
        done
    fi
fi

if [ "${CMAKE_FOUND}" = "0" ]; then
    echo -e "${YELLOW}CMake ${CMAKE_REQUIRED_VERSION} não encontrado no Android SDK${NC}"
    
    # Tentar instalar usando sdkmanager
    SDKMANAGER=""
    
    # Tentar encontrar sdkmanager em diferentes locais
    if [ -f "${ANDROID_HOME}/cmdline-tools/latest/bin/sdkmanager" ]; then
        SDKMANAGER="${ANDROID_HOME}/cmdline-tools/latest/bin/sdkmanager"
    elif [ -d "${ANDROID_HOME}/cmdline-tools" ]; then
        # Procurar em subdiretórios do cmdline-tools
        SDKMANAGER=$(find "${ANDROID_HOME}/cmdline-tools" -name "sdkmanager" -type f 2>/dev/null | head -n 1)
    fi
    
    # Se ainda não encontrou, verificar se está no PATH
    if [ -z "${SDKMANAGER}" ] && command -v sdkmanager >/dev/null 2>&1; then
        SDKMANAGER="sdkmanager"
    fi
    
    if [ -n "${SDKMANAGER}" ] && [ -f "${SDKMANAGER}" ]; then
        echo -e "${GREEN}Instalando CMake ${CMAKE_REQUIRED_VERSION} via sdkmanager...${NC}"
        if "${SDKMANAGER}" "cmake;${CMAKE_REQUIRED_VERSION}"; then
            echo -e "${GREEN}CMake instalado com sucesso!${NC}"
        else
            echo -e "${RED}Erro ao instalar CMake via sdkmanager${NC}" >&2
            echo -e "${YELLOW}Tente instalar manualmente:${NC}"
            echo -e "  ${GREEN}${SDKMANAGER} \"cmake;${CMAKE_REQUIRED_VERSION}\"${NC}"
            exit 1
        fi
    else
        echo -e "${RED}Erro: sdkmanager não encontrado em ${ANDROID_HOME}${NC}" >&2
        echo -e "${YELLOW}Instale o CMake manualmente:${NC}"
        echo -e "  1. Abra o Android Studio"
        echo -e "  2. Vá em Configure -> SDK Manager -> SDK Tools"
        echo -e "  3. Marque 'CMake' e clique em OK"
        echo -e ""
        echo -e "${YELLOW}Ou via linha de comando:${NC}"
        echo -e "  ${GREEN}${ANDROID_HOME}/cmdline-tools/latest/bin/sdkmanager \"cmake;${CMAKE_REQUIRED_VERSION}\"${NC}"
        exit 1
    fi
else
    CMAKE_VERSION=$(find "${CMAKE_SDK_PATH}" -maxdepth 1 -type d -name "3.*" | sort -V | tail -n1 | xargs basename 2>/dev/null || echo "desconhecida")
    echo -e "${GREEN}CMake encontrado no Android SDK (versão: ${CMAKE_VERSION})${NC}"
fi

# Verificar se Gradle wrapper existe
if [ ! -f "${ANDROID_PROJECT_DIR}/gradlew" ]; then
    echo -e "${RED}Erro: gradlew não encontrado em ${ANDROID_PROJECT_DIR}${NC}" >&2
    exit 1
fi

# Tornar gradlew executável
chmod +x "${ANDROID_PROJECT_DIR}/gradlew"

# Limpar build anterior se solicitado
if [ "${CLEAN_BUILD:-0}" = "1" ]; then
    echo -e "${YELLOW}Limpando build anterior...${NC}"
    cd "${ANDROID_PROJECT_DIR}"
    ./gradlew clean
    cd ..
fi

# Build
echo -e "${GREEN}Compilando APK (${BUILD_TYPE})...${NC}"
cd "${ANDROID_PROJECT_DIR}"

if [ "${BUILD_TYPE}" = "release" ]; then
    ./gradlew assembleRelease
    APK_PATH="app/build/outputs/apk/release/app-release.apk"
else
    ./gradlew assembleDebug
    APK_PATH="app/build/outputs/apk/debug/app-debug.apk"
fi

cd ..

# Verificar se APK foi gerado
if [ -f "${ANDROID_PROJECT_DIR}/${APK_PATH}" ]; then
    APK_SIZE=$(du -h "${ANDROID_PROJECT_DIR}/${APK_PATH}" | cut -f1)
    echo -e "${GREEN}=== Build concluído com sucesso! ===${NC}"
    echo -e "APK: ${ANDROID_PROJECT_DIR}/${APK_PATH}"
    echo -e "Tamanho: ${APK_SIZE}"
    
    # Copiar APK para diretório de build se especificado
    if [ -n "${OUTPUT_DIR:-}" ]; then
        mkdir -p "${OUTPUT_DIR}"
        cp "${ANDROID_PROJECT_DIR}/${APK_PATH}" "${OUTPUT_DIR}/"
        echo -e "APK copiado para: ${OUTPUT_DIR}/"
    fi
else
    echo -e "${RED}Erro: APK não foi gerado${NC}" >&2
    exit 1
fi

