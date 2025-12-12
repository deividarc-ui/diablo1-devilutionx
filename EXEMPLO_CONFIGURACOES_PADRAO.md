# Exemplos Práticos: Definir Configurações Padrão

Este arquivo mostra exemplos práticos de como modificar valores padrão das configurações.

## Exemplo 1: Habilitar Show FPS por padrão

**Arquivo**: `Source/options.cpp`  
**Linha**: ~797

**Antes:**
```cpp
, showFPS("Show FPS", OptionEntryFlags::None, N_("Show FPS"), N_("Displays the FPS in the upper left corner of the screen."), false)
```

**Depois:**
```cpp
, showFPS("Show FPS", OptionEntryFlags::None, N_("Show FPS"), N_("Displays the FPS in the upper left corner of the screen."), true)
```

## Exemplo 2: Definir resolução padrão como 1280x720

**Opção A - Via CMake (recomendado):**

```bash
DEFAULT_WIDTH=1280 DEFAULT_HEIGHT=720 ./build-linux.sh
```

**Opção B - Modificar código:**

**Arquivo**: `Source/options.h`  
**Linhas**: 39-44

**Antes:**
```cpp
#ifndef DEFAULT_WIDTH
#define DEFAULT_WIDTH 640
#endif
#ifndef DEFAULT_HEIGHT
#define DEFAULT_HEIGHT 480
#endif
```

**Depois:**
```cpp
#ifndef DEFAULT_WIDTH
#define DEFAULT_WIDTH 1280
#endif
#ifndef DEFAULT_HEIGHT
#define DEFAULT_HEIGHT 720
#endif
```

## Exemplo 3: Desabilitar Fullscreen por padrão

**Arquivo**: `Source/options.cpp`  
**Linha**: ~740

**Antes:**
```cpp
, fullscreen("Fullscreen", OnlyIfSupportsWindowed | OptionEntryFlags::CantChangeInGame | OptionEntryFlags::RecreateUI, N_("Fullscreen"), N_("Display the game in windowed or fullscreen mode."), true)
```

**Depois:**
```cpp
, fullscreen("Fullscreen", OnlyIfSupportsWindowed | OptionEntryFlags::CantChangeInGame | OptionEntryFlags::RecreateUI, N_("Fullscreen"), N_("Display the game in windowed or fullscreen mode."), false)
```

## Exemplo 4: Desabilitar Splash Screen por padrão

**Arquivo**: `Source/options.cpp`  
**Linha**: ~466

**Antes:**
```cpp
, splash("Splash", OptionEntryFlags::None, N_("Splash"), N_("Shown splash screen."), StartUpSplash::LogoAndTitleDialog,
```

**Depois:**
```cpp
, splash("Splash", OptionEntryFlags::None, N_("Splash"), N_("Shown splash screen."), StartUpSplash::None,
```

## Exemplo 5: Configurações combinadas via script

Crie um arquivo `build-custom.sh`:

```bash
#!/usr/bin/env bash
# Build com configurações personalizadas

export DEFAULT_WIDTH=1280
export DEFAULT_HEIGHT=720
export DEFAULT_PER_PIXEL_LIGHTING=ON

./build-linux.sh
```

## Exemplo 6: Modificar múltiplas configurações de uma vez

**Arquivo**: `Source/options.cpp`

### Gráficos (linha ~738):
- Show FPS: `false` → `true` (linha 797)
- Fullscreen: `true` → `false` (linha 740) - se quiser windowed por padrão
- Integer Scaling: `false` → `true` (linha 764) - se quiser scaling inteiro

### Inicialização (linha ~452):
- Splash: `LogoAndTitleDialog` → `None` (linha 466) - pular splash

## Após modificar

Sempre recompile com clean build:

```bash
CLEAN_BUILD=1 ./build-linux.sh
```

## Verificar mudanças

Após compilar e executar, verifique o arquivo de configuração:

```bash
cat ~/.local/share/diasurgical/devilution/diablo.ini
```

Os valores padrão serão aplicados na primeira execução ou quando o arquivo não existir.

