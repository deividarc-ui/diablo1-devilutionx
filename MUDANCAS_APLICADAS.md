# Mudanças Aplicadas - Valores Padrão de Gameplay

As seguintes configurações de Gameplay foram alteradas para corresponder aos seus valores preferidos.

## Mudanças Aplicadas em `Source/options.cpp`

### Configurações alteradas de `false` para `true`:

1. **Run in Town** (linha 835)
   - Antes: `false`
   - Depois: `true`

2. **Friendly Fire** (linha 840)
   - Antes: `true`
   - Depois: `false`

3. **MultiplayerFullQuests** (linha 841)
   - Antes: `false`
   - Depois: `true`

4. **Experience Bar** (linha 844)
   - Antes: `false`
   - Depois: `true`

5. **Show Item Graphics in Stores** (linha 845)
   - Antes: `false`
   - Depois: `true`

6. **Show health values** (linha 846)
   - Antes: `false`
   - Depois: `true`

7. **Show mana values** (linha 847)
   - Antes: `false`
   - Depois: `true`

8. **Show Multiplayer Party Information** (linha 848)
   - Antes: `false`
   - Depois: `true`

9. **Enemy Health Bar** (linha 849)
   - Antes: `false`
   - Depois: `true`

10. **Auto Gold Pickup** (linha 851)
    - Antes: `false`
    - Depois: `true`

11. **Adria Refills Mana** (linha 855)
    - Antes: `false`
    - Depois: `true`

12. **Auto Equip Jewelry** (linha 860)
    - Antes: `false`
    - Depois: `true`

13. **Show Monster Type** (linha 862)
    - Antes: `false`
    - Depois: `true`

14. **Show Item Labels** (linha 863)
    - Antes: `false`
    - Depois: `true`

15. **Auto Refill Belt** (linha 864)
    - Antes: `false`
    - Depois: `true`

16. **Disable Crippling Shrines** (linha 865)
    - Antes: `false`
    - Depois: `true`

## Configurações que permaneceram iguais (já estavam corretas):

- Speed: 20 ✓
- Randomize Quests: true ✓
- Theo Quest: false ✓
- Cow Quest: false ✓
- Quick Cast: false ✓
- Test Bard: false ✓
- Test Barbarian: false ✓
- Floating Item Info Box: false ✓
- Auto Equip Weapons: true ✓
- Auto Equip Armor: false ✓
- Auto Equip Helms: false ✓
- Auto Equip Shields: false ✓
- Auto Elixir Pickup: false ✓
- Auto Oil Pickup: false ✓
- Auto Pickup in Town: false ✓
- Grab Input: false ✓
- Pause Game When Window Loses Focus: true ✓
- Todas as configurações de potion pickup: 0 ✓
- Enable floating numbers: Off ✓

## Próximos Passos

1. **Recompilar o projeto:**
   ```bash
   CLEAN_BUILD=1 ./build-linux.sh
   ```

2. **Testar as configurações:**
   - Execute o jogo
   - As novas configurações padrão serão aplicadas automaticamente
   - O usuário ainda pode alterar qualquer configuração no menu do jogo

3. **Verificar o arquivo de configuração:**
   ```bash
   cat ~/.local/share/diasurgical/devilution/diablo.ini
   ```

## Nota Importante

Estas mudanças definem apenas os **valores padrão** quando o jogo é executado pela primeira vez ou quando o arquivo `diablo.ini` não existe. Os usuários ainda podem alterar qualquer configuração através do menu do jogo, e suas preferências serão salvas normalmente.

