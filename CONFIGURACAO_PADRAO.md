# Configuração de Valores Padrão do DevilutionX

Este documento explica como definir valores padrão para as configurações do jogo antes de compilar.

## Método 1: Modificar o Código-Fonte (Recomendado para builds personalizados)

### Localização dos Valores Padrão

Os valores padrão são definidos em `Source/options.cpp` nos construtores das classes de opções.

### Principais Configurações e Seus Valores Padrão Atuais

#### Gráficos (`GraphicsOptions` - linha ~738)
- **Resolução**: `DEFAULT_WIDTH` x `DEFAULT_HEIGHT` (640x480 por padrão)
- **Fullscreen**: `true` (linha 740)
- **Fit to Screen**: `true` (linha 746)
- **Upscale**: `true` (linha 755)
- **Scaling Quality**: `AnisotropicFiltering` (linha 758)
- **Integer Scaling**: `false` (linha 764)
- **Frame Rate Control**: `VerticalSync` (linha 777)
- **Show FPS**: `false` (linha 797)
- **Per-pixel Lighting**: `DEFAULT_PER_PIXEL_LIGHTING` (true por padrão, linha 789)
- **Color Cycling**: `true` (linha 790)

#### Inicialização (`StartUpOptions` - linha ~452)
- **Diablo Intro**: `Once` (linha 454)
- **Hellfire Intro**: `Once` (linha 460)
- **Splash**: `LogoAndTitleDialog` (linha 466)

#### Áudio (`AudioOptions` - linha ~511)
- **Sound Volume**: `VOLUME_MAX` (linha 513)
- **Music Volume**: `VOLUME_MAX` (linha 514)
- **Walking Sound**: `true` (linha 515)
- **Sample Rate**: `DEFAULT_AUDIO_SAMPLE_RATE` (22050 por padrão, linha 518)
- **Channels**: `DEFAULT_AUDIO_CHANNELS` (2 por padrão, linha 519)

### Como Modificar

1. **Edite o arquivo `Source/options.cpp`**
2. **Localize o construtor da opção desejada**
3. **Altere o último parâmetro (valor padrão)**

**Exemplo: Para definir Show FPS como ON por padrão:**

```cpp
// Linha ~797, mudar de:
, showFPS("Show FPS", OptionEntryFlags::None, N_("Show FPS"), N_("Displays the FPS in the upper left corner of the screen."), false)

// Para:
, showFPS("Show FPS", OptionEntryFlags::None, N_("Show FPS"), N_("Displays the FPS in the upper left corner of the screen."), true)
```

**Exemplo: Para definir resolução padrão como 1280x720:**

Edite `Source/options.h` (linhas 39-44) ou defina via CMake:

```cmake
add_definitions(-DDEFAULT_WIDTH=1280 -DDEFAULT_HEIGHT=720)
```

## Método 2: Usar Macros de Compilação (Recomendado)

Você pode definir valores padrão via flags do CMake sem modificar o código-fonte.

### Adicionar ao script de build

Edite `build-linux.sh` e adicione as definições desejadas:

```bash
CMAKE_ARGS=(
    -DCMAKE_BUILD_TYPE="${BUILD_TYPE}"
    -DCPACK=ON
    -DBUILD_ASSETS_MPQ="${BUILD_MPQ}"
    -DBUILD_TESTING="${BUILD_TESTING}"
    # Adicione suas definições aqui:
    -DDEFAULT_WIDTH=1280
    -DDEFAULT_HEIGHT=720
    -DDEFAULT_PER_PIXEL_LIGHTING=ON
)
```

### Macros disponíveis

- `DEFAULT_WIDTH` - Largura padrão (padrão: 640)
- `DEFAULT_HEIGHT` - Altura padrão (padrão: 480)
- `DEFAULT_AUDIO_SAMPLE_RATE` - Taxa de amostragem de áudio (padrão: 22050)
- `DEFAULT_AUDIO_CHANNELS` - Canais de áudio (padrão: 2)
- `DEFAULT_AUDIO_BUFFER_SIZE` - Tamanho do buffer de áudio (padrão: 2048)
- `DEFAULT_AUDIO_RESAMPLING_QUALITY` - Qualidade de resampling (padrão: 3)
- `DEFAULT_PER_PIXEL_LIGHTING` - Iluminação por pixel (padrão: true)

## Método 3: Criar um arquivo diablo.ini padrão

Você pode criar um arquivo `diablo.ini` padrão que será usado na primeira execução.

1. Execute o jogo uma vez e configure como deseja
2. Copie o arquivo `~/.local/share/diasurgical/devilution/diablo.ini`
3. Coloque-o no diretório do executável ou distribua com o build

**Nota**: O jogo verifica se existe um `diablo.ini` gravável no diretório atual antes de usar o diretório de preferências.

## Exemplo Prático: Configurações Recomendadas

Para um build com configurações otimizadas para jogabilidade moderna:

```cpp
// Em Source/options.cpp, GraphicsOptions::GraphicsOptions()
, showFPS("Show FPS", ..., true)  // Mostrar FPS por padrão
, fullscreen("Fullscreen", ..., true)  // Fullscreen por padrão
, scaleQuality("Scaling Quality", ..., ScalingQuality::AnisotropicFiltering)  // Já é padrão
```

E via CMake:
```bash
-DDEFAULT_WIDTH=1280 -DDEFAULT_HEIGHT=720
```

## Recompilar após mudanças

Após modificar os valores padrão:

```bash
CLEAN_BUILD=1 ./build-linux.sh
```

Isso garantirá que as mudanças sejam aplicadas.

