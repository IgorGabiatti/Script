# Configuração de rede

Scripts para os computadores.

Eles fazem duas coisas:

1. **Abrem os navegadores na página de login da rede.** Chrome, Edge e Firefox abrem direto na URL definida, tanto por política quanto pelos atalhos.
2. **Desconectam a máquina do portal a cada boot.** Uma tarefa agendada devolve o IP ao DHCP (`ipconfig /release` e `/renew`) sempre que o Windows inicia.

## Arquivos

| Arquivo | Função |
|---|---|
| `configurar_rede.bat` | Aplica as políticas dos navegadores, ajusta os atalhos e instala a tarefa `desautentica-rede`. |
| `remover_rede.bat` | Desfaz tudo o que o script de configuração aplicou. |

## Requisitos

- Windows 10 ou 11 com PowerShell 5.1 ou mais recente
- Conta de administrador
- Máquina **descongelada** no Deep Freeze durante a execução. Se ela estiver congelada, tudo volta ao estado anterior no próximo reinício.

## Como usar

### Instalar

1. Abra o `configurar_rede.bat` em um editor de texto e troque a URL na linha:
   ```bat
   set URL=https://suaURL.com.br
   ```
2. Clique com o botão direito no arquivo e escolha **Executar como administrador**.
3. Confira se a tela mostra `Tudo aplicado.` e reinicie a máquina para testar.

### Remover

1. No `remover_rede_.bat`, coloque **a mesma URL** usada na instalação. Ela serve para encontrar e retirar o texto certo dos atalhos.
2. Descongele a máquina, execute o arquivo **como administrador** e congele de novo.

O script de remoção pode ser executado mais de uma vez sem problema.

## O que é alterado

### Políticas dos navegadores (registro, `HKLM`)

| Navegador | Chave | Valores |
|---|---|---|
| Chrome | `SOFTWARE\Policies\Google\Chrome` | `RestoreOnStartup = 4` e `RestoreOnStartupURLs\1 = <URL>` |
| Edge | `SOFTWARE\Policies\Microsoft\Edge` | `RestoreOnStartup = 4` e `RestoreOnStartupURLs\1 = <URL>` |
| Firefox | `SOFTWARE\Policies\Mozilla\Firefox\Homepage` | `URL = <URL>`, `StartPage = homepage` e `Locked = 1` |

### Atalhos

A URL é acrescentada aos argumentos dos atalhos (`.lnk`) do Chrome, do Edge e do Firefox nestes lugares:

- Área de Trabalho do usuário e Área de Trabalho pública
- Menu Iniciar do usuário e Menu Iniciar comum
- Barra de Tarefas (itens fixados)

Os argumentos que já existem, como `--profile-directory`, são mantidos, e a URL não é adicionada duas vezes.

### Tarefa agendada

- **Nome:** `desautentica-rede`
- **Gatilho:** ao iniciar o sistema
- **Executa como:** `SYSTEM`, com privilégios elevados
- **Script:** `C:\ProgramData\UFN\desautentica-rede.ps1`

## Verificação

- **Políticas:** abra `chrome://policy`, `edge://policy` ou `about:policies` no Firefox.
- **Tarefa:** rode `schtasks /Query /TN "desautentica-rede"` ou abra o Agendador de Tarefas.
- **Execução no boot:** no Visualizador de Eventos, vá em **Logs do Windows > Aplicativo** e filtre pela origem `rede`.

## Observações

- **Atalhos de outros usuários:** os atalhos da Área de Trabalho e da Barra de Tarefas do usuário são os do perfil de quem executa o script. Os atalhos públicos valem para todos. Se outros usuários tiverem atalhos próprios, rode o script também no perfil deles.
- **Não edite o fim do `configurar_rede_UFN.bat`.** O trecho em PowerShell depois da linha `#PS_INICIO#` é lido pelo próprio arquivo, então essa linha precisa continuar existindo e o trecho precisa ficar no fim.