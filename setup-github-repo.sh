#!/usr/bin/env bash
# Script para configurar um novo repositório no GitHub
# Este script ajuda a preparar e fazer push para um novo repositório

set -euo pipefail

# Cores
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${GREEN}=== Configuração de Repositório GitHub ===${NC}"
echo ""

# Verificar se estamos no diretório correto
if [ ! -f "CMakeLists.txt" ] || [ ! -f "LICENSE.md" ]; then
    echo -e "${RED}Erro: Execute este script a partir do diretório raiz do DevilutionX${NC}" >&2
    exit 1
fi

# Verificar se é um repositório git
if ! git rev-parse --git-dir > /dev/null 2>&1; then
    echo -e "${YELLOW}Inicializando repositório git...${NC}"
    git init
    git add .
    git commit -m "Initial commit - DevilutionX customizado"
fi

# Criar arquivo de modificações se não existir
if [ ! -f "MODIFICATIONS.md" ]; then
    echo -e "${YELLOW}Criando arquivo MODIFICATIONS.md...${NC}"
    cat > MODIFICATIONS.md << 'EOF'
# Modificações Aplicadas

Este é um fork modificado do DevilutionX com as seguintes alterações:

## Mudanças Implementadas

1. **Valores Padrão de Gameplay Customizados**
   - Configurações de gameplay ajustadas para valores mais convenientes
   - Usuários ainda podem alterar todas as configurações no menu do jogo
   - Veja [MUDANCAS_APLICADAS.md](MUDANCAS_APLICADAS.md) para detalhes

2. **Scripts de Build Melhorados**
   - `build-linux.sh` - Build otimizado para Linux com verificação de dependências
   - `build-android.sh` - Build para Android com instalação automática de CMake
   - `build-ios.sh` - Build para iOS/iPhone
   - `build-all.sh` - Script master para todas as plataformas

## Arquivos Modificados

- `Source/options.cpp` - Valores padrão de gameplay
- Scripts de build adicionados na raiz do projeto

## Baseado em

Este projeto é baseado em [DevilutionX](https://github.com/diasurgical/devilutionX)

## Licença

Este projeto mantém a mesma licença do DevilutionX original (Sustainable Use License).
Veja [LICENSE.md](LICENSE.md) para mais informações.
EOF
    git add MODIFICATIONS.md
    git commit -m "Adiciona arquivo de modificações" || true
fi

echo ""
echo -e "${GREEN}Próximos passos:${NC}"
echo ""
echo "1. Crie um novo repositório no GitHub:"
echo "   - Acesse: https://github.com/new"
echo "   - Escolha um nome (ex: devilutionx-custom)"
echo "   - NÃO inicialize com README, .gitignore ou license"
echo ""
echo "2. Depois de criar, execute:"
echo ""
echo -e "${YELLOW}   git remote add myrepo https://github.com/SEU_USUARIO/SEU_REPO.git${NC}"
echo -e "${YELLOW}   git push -u myrepo $(git branch --show-current)${NC}"
echo ""
echo "Ou use SSH:"
echo -e "${YELLOW}   git remote add myrepo git@github.com:SEU_USUARIO/SEU_REPO.git${NC}"
echo -e "${YELLOW}   git push -u myrepo $(git branch --show-current)${NC}"
echo ""
echo "3. Se quiser manter sincronizado com o original:"
echo -e "${YELLOW}   git remote add upstream https://github.com/diasurgical/devilutionX.git${NC}"
echo ""

# Verificar se já tem remotes configurados
if git remote | grep -q "myrepo"; then
    echo -e "${GREEN}Remote 'myrepo' já está configurado:${NC}"
    git remote -v | grep myrepo
    echo ""
    read -p "Deseja fazer push agora? (s/N): " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Ss]$ ]]; then
        BRANCH=$(git branch --show-current)
        echo -e "${GREEN}Fazendo push para myrepo/$BRANCH...${NC}"
        git push -u myrepo "$BRANCH"
    fi
fi

echo ""
echo -e "${GREEN}✓ Preparação concluída!${NC}"
echo ""
echo "Veja GUIA_GITHUB.md para instruções detalhadas."

