# Guia: Criar Novo Repositório no GitHub

Este guia explica como criar um novo repositório no GitHub com suas modificações do DevilutionX.

## ⚠️ Considerações Importantes sobre Licença

O DevilutionX usa a **Sustainable Use License**, que permite:
- ✅ Criar forks e modificações
- ✅ Distribuir gratuitamente para fins não-comerciais
- ✅ Usar para fins pessoais ou internos

**Requisitos:**
- ⚠️ Você **deve manter** o arquivo LICENSE.md original
- ⚠️ Você **deve incluir** um aviso de que modificou o software
- ⚠️ Você **não pode** cobrar por acesso ao código ou trabalhos derivados
- ⚠️ Você **deve** incluir os termos da licença

## Passo a Passo

### 1. Preparar o Repositório Local

```bash
# Certifique-se de que está no diretório do projeto
cd /home/deivid/Documentos/DevilutionX

# Verificar status do git
git status

# Adicionar suas modificações (se ainda não foram commitadas)
git add Source/options.cpp
git add build-linux.sh build-android.sh build-ios.sh build-all.sh
git add *.md

# Fazer commit das suas mudanças
git commit -m "Customização: Valores padrão de gameplay e scripts de build"
```

### 2. Criar Aviso de Modificações

Crie um arquivo `MODIFICATIONS.md` na raiz do projeto:

```markdown
# Modificações Aplicadas

Este é um fork modificado do DevilutionX com as seguintes alterações:

## Mudanças Implementadas

1. **Valores Padrão de Gameplay Customizados**
   - Configurações de gameplay ajustadas para valores mais convenientes
   - Usuários ainda podem alterar todas as configurações no menu do jogo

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
```

### 3. Criar Novo Repositório no GitHub

1. **Acesse GitHub.com** e faça login
2. **Clique no botão "+"** no canto superior direito
3. **Selecione "New repository"**
4. **Preencha os dados:**
   - **Repository name**: Ex: `devilutionx-custom` ou `devilutionx-brasil`
   - **Description**: "Fork customizado do DevilutionX com configurações otimizadas"
   - **Visibility**: Escolha Public ou Private
   - **NÃO marque** "Initialize with README" (já temos arquivos)
   - **NÃO adicione** .gitignore ou license (já existem)

5. **Clique em "Create repository"**

### 4. Conectar e Fazer Push

```bash
# Adicionar o novo repositório como remote
# Substitua SEU_USUARIO e NOME_DO_REPO pelos seus valores
git remote add myrepo https://github.com/SEU_USUARIO/NOME_DO_REPO.git

# Ou se preferir usar SSH:
# git remote add myrepo git@github.com:SEU_USUARIO/NOME_DO_REPO.git

# Verificar remotes
git remote -v

# Fazer push para seu novo repositório
git push -u myrepo master

# Se der erro de branch, tente:
git push -u myrepo main
```

### 5. Atualizar README (Opcional)

Você pode adicionar uma seção no README.md explicando suas modificações:

```markdown
## Modificações Personalizadas

Este fork inclui:
- Valores padrão otimizados para gameplay
- Scripts de build melhorados para Linux, Android e iOS

Veja [MODIFICATIONS.md](MODIFICATIONS.md) para mais detalhes.
```

## Manter Sincronizado com o Original (Opcional)

Se quiser manter seu fork atualizado com o projeto original:

```bash
# Adicionar o repositório original como upstream (se ainda não tiver)
git remote add upstream https://github.com/diasurgical/devilutionX.git

# Buscar atualizações do original
git fetch upstream

# Fazer merge das atualizações
git merge upstream/master

# Resolver conflitos se houver
# Depois fazer push para seu repositório
git push myrepo master
```

## Estrutura Recomendada do README

Atualize o README.md para incluir informações sobre suas modificações:

```markdown
# DevilutionX - Versão Customizada

> **Nota**: Esta é uma versão modificada do [DevilutionX original](https://github.com/diasurgical/devilutionX)

## O que há de diferente?

- ✅ Valores padrão de gameplay otimizados
- ✅ Scripts de build melhorados e automatizados
- ✅ Verificação automática de dependências

## Como Buildar

Veja os scripts de build na raiz do projeto:
- `./build-linux.sh` - Build para Linux
- `./build-android.sh` - Build para Android  
- `./build-ios.sh` - Build para iOS

## Licença

Este projeto mantém a mesma licença do DevilutionX original.
Veja [LICENSE.md](LICENSE.md) para mais informações.
```

## Comandos Úteis

```bash
# Ver todos os remotes configurados
git remote -v

# Remover um remote (se necessário)
git remote remove myrepo

# Ver histórico de commits
git log --oneline

# Criar uma branch para suas modificações
git checkout -b custom-defaults
git push -u myrepo custom-defaults
```

## Checklist Antes de Fazer Push

- [ ] LICENSE.md está presente e inalterado
- [ ] Arquivo MODIFICATIONS.md criado explicando as mudanças
- [ ] README.md atualizado (opcional mas recomendado)
- [ ] Todas as modificações foram commitadas
- [ ] Repositório no GitHub foi criado
- [ ] Remote configurado corretamente

## Exemplo Completo de Comandos

```bash
# 1. Criar arquivo de modificações
cat > MODIFICATIONS.md << 'EOF'
# Modificações Aplicadas
[conteúdo do arquivo]
EOF

# 2. Adicionar e commitar
git add MODIFICATIONS.md Source/options.cpp build-*.sh *.md
git commit -m "Adiciona modificações customizadas e scripts de build"

# 3. Adicionar remote (substitua pelos seus dados)
git remote add myrepo https://github.com/SEU_USUARIO/SEU_REPO.git

# 4. Fazer push
git push -u myrepo master
```

## Dicas

1. **Nome do Repositório**: Escolha um nome descritivo como:
   - `devilutionx-custom`
   - `devilutionx-brasil`
   - `devilutionx-personalizado`

2. **Descrição**: Seja claro sobre o que foi modificado

3. **Tags/Releases**: Considere criar tags para versões:
   ```bash
   git tag -a v1.0-custom -m "Versão customizada com defaults otimizados"
   git push myrepo v1.0-custom
   ```

4. **Issues e Pull Requests**: Se quiser contribuir de volta para o original, você pode abrir issues ou PRs no repositório original do DevilutionX

## Resolução de Problemas

**Erro: "remote origin already exists"**
```bash
git remote remove myrepo
git remote add myrepo [URL_DO_SEU_REPO]
```

**Erro: "failed to push some refs"**
```bash
# Se o GitHub criou um README, você precisa fazer pull primeiro
git pull myrepo master --allow-unrelated-histories
git push -u myrepo master
```

**Erro: "branch 'master' não encontrada"**
```bash
# GitHub agora usa 'main' por padrão
git push -u myrepo main
# Ou renomeie sua branch local
git branch -M main
git push -u myrepo main
```

