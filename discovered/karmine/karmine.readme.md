<div align="center">

# ✨ Karmine

### Barra flutuante *frosted-glass* de telemetria e utilitários para Windows 11

**Escrita 100% em [Blood](https://github.com/anomalyco/blood) puro (`0.0.25`) · Zero C / C++ · Nativa Win32 + GDI+ Layered Glass**

<p>
  <a href="https://github.com/joaojsrbr/karmine/actions/workflows/ci.yml"><img src="https://img.shields.io/github/actions/workflow/status/joaojsrbr/karmine/ci.yml?branch=main&style=for-the-badge&label=CI%20Windows" alt="CI Windows" /></a>
  <a href="https://github.com/joaojsrbr/karmine/releases/latest"><img src="https://img.shields.io/github/v/release/joaojsrbr/karmine?style=for-the-badge&color=f59e0b&label=Release" alt="Latest Release" /></a>
  <img src="https://img.shields.io/badge/Blood-0.0.25-crimson?style=for-the-badge" alt="Blood 0.0.25" />
  <img src="https://img.shields.io/badge/100%25_Pure_Blood-Zero_C%2FC%2B%2B-1e293b?style=for-the-badge" alt="100% Pure Blood" />
  <img src="https://img.shields.io/badge/Platform-Windows_11_x64-0ea5e9?style=for-the-badge&logo=windows11&logoColor=white" alt="Windows 11 x64" />
  <img src="https://img.shields.io/badge/PawnIO-Official_Signed_v2.2.0-10b981?style=for-the-badge" alt="PawnIO Official Signed" />
  <img src="https://img.shields.io/badge/License-MIT-a855f7?style=for-the-badge" alt="MIT License" />
</p>

[📦 Baixar Última Release](https://github.com/joaojsrbr/karmine/releases/latest) · [⚙️ Recursos](#-o-que-vem-na-barra) · [🛡️ PawnIO & Argus](#️-pawnio-assinado--argus-opcional) · [📚 Documentação](#-documentação)

</div>

---

## 🎯 Por que Karmine?

O **Karmine** traz uma barra minimalista de **pílulas flutuantes translúcidas** que permanece nítida e semitransparente **mesmo quando sem foco**, com espaços totalmente *click-through* entre as pílulas e sem nunca roubar foco dos seus jogos ou aplicativos.

- 🩸 **100% Blood puro (Zero C/C++)**: bindings Win64 ABI diretos via `@target(os: "windows") extern service`, `@indirect` (NVML, XInput e COM/WASAPI) e callbacks `@c_fn` — **zero arquivos `.c`, `.cpp` ou `.h`**.
- 🪟 **Frosted-Glass real (`UpdateLayeredWindow`)**: superfície premultiplicada 32bpp PBGRA renderizada em GDI+ com bordas especulares, sombras suaves e suporte total a monitores HiDPI / Per-Monitor DPI v2.
- ⚙️ **Painel de Configurações Completo (4 Abas)**: interface nativa em tema escuro do Windows 11 para personalizar layout, pílulas, limiares de temperatura, atalhos, cota, PawnIO e Argus com aplicação em tempo real.
- 🛡️ **Anti-Cheat Safe**: integração direta com o driver **PawnIO oficial WHQL/EV assinado** (com prompt opcional na primeira execução e validação SHA-256).
- 👁️ **Argus Task Manager Opcional**: detectado automaticamente; se não estiver instalado no PC, vem **desabilitado por padrão** e pode ser ativado quando quiser nas Configurações.

---

## 🧩 O que vem na barra

| # | Pílula | Exemplo visual | Fonte nativa (100% Blood) |
| :-: | :--- | :--- | :--- |
| **1** | **Cota / Status** | `🔵 Codex 7d 79%` | Arquivo JSON local configurável (ou valor padrão) |
| **2** | **Dock de Atalhos** | Ícones reais `.exe` / `.lnk` | Extração nativa via `SHGetFileInfoW` + clique único para abrir |
| **3** | **Controles** | 🎮 Indicador conexão + bateria | `xinput1_4.dll` via `@indirect` (até 4 controles) |
| **4** | **CPU + PCH** | `CPU 5%  62 °C  PCH 66 °C` | `GetSystemTimes` + IOCTL direto **PawnIO** (`IntelMSR`, `IntelPCHThermal`, `AMDFamily17`) |
| **5** | **GPU + HotSpot** | `GPU 4%  44 °C  HS 55 °C` | `nvml.dll` dinâmico via `@indirect` (+ HotSpot via Argus MCP opcional) |
| **6** | **RAM** | `🟡 43%  13,8 GB` | `GlobalMemoryStatusEx` com anel circular e vírgula PT-BR |
| **7** | **Disco / NVMe** | `🔵 C: 55 °C  L 1,3 MB/s  G 0,6 MB/s` | `IOCTL_STORAGE_QUERY_PROPERTY` (SMART NVMe) + PDH English Counters |
| **8** | **Rede** | `↓ 0,23 Mb/s  ↑ 0,17 Mb/s` | PDH English Counters (funciona em Windows PT-BR e qualquer idioma) |
| **9** | **Mídia / Spotify** | `Spotify — Drive - 2017...  ⏮ ⏯ ⏭` | `EnumWindows` (`@c_fn`) + teclas multimídia nativas |
| **10** | **Áudio + Config** | `🔊 67%  👁️  ⚙️` | COM **WASAPI** (`IAudioEndpointVolume` via vtable `@indirect`) + badge Argus opcional + engrenagem |

---

## 📦 Download e Instalação

Acesse a página de [**Releases**](https://github.com/joaojsrbr/karmine/releases/latest) e escolha o formato ideal para você:

| Formato | Arquivo | Detalhes |
| :--- | :--- | :--- |
| **🪟 Instalador Windows** | `Karmine-x.y.z-windows-x64-setup.exe` | Assistente Inno Setup em PT-BR com atalho no Menu Iniciar, opção de iniciar com o Windows e opção integrada para instalar o **PawnIO oficial assinado** |
| **🎒 Versão Portátil** | `Karmine-x.y.z-windows-x64-portable.zip` | Basta extrair e executar `karmine.exe` — já inclui `karmine.json` e `pawnio_modules/` |
| **🔐 Integridade** | `SHA256SUMS.txt` | Hashes SHA-256 oficiais de cada release |

---

## 🖱️ Interações Rápidas

| Ação | Onde | Resultado |
| :--- | :--- | :--- |
| **Passar o mouse** | Pílulas de sistema / atalhos | Exibe card *frosted-glass* flutuante (com Top 4 processos quando Argus MCP estiver ativo) |
| **Rolar (Scroll)** | Pílula de Volume | Ajusta o volume master do Windows em **±2%** |
| **Clique esquerdo** | Ícone de áudio | Alterna mudo / som |
| **Clique esquerdo** | `⏮` / `⏯` / `⏭` | Controla mídia anterior, play/pause e próxima faixa |
| **Clique esquerdo** | Ícone ⚙️ | Abre a janela **Configurações do Karmine (4 Abas)** |
| **Clique esquerdo** | Ícones do Dock | Lança o jogo ou aplicativo correspondente |
| **Clique direito** | Qualquer pílula | Abre o menu rápido (Configurações, Mover Topo/Baixo, AppBar, PawnIO, `karmine.json`, Sair) |

---

## ⚙️ Configurações em 4 Abas

Clique no ícone de engrenagem **⚙️** (ou clique direito → *Configurações do Karmine...*) para abrir o painel nativo em modo escuro:

1. **Geral & Aparência** — posição (Topo/Baixo), margem, altura/espaçamento das pílulas, intervalo de atualização, monitor, reserva AppBar, vírgula decimal PT-BR e *Iniciar com o Windows*.
2. **Módulos & Limiares** — liga/desliga individualmente cada uma das 10 pílulas, unidade monitorada (`C:`) e limiares de cor de alerta/crítico (°C).
3. **Atalhos & Cota** — adiciona `.exe`/`.lnk` via seletor nativo do Windows, reordena ou remove atalhos e configura a pílula de cota JSON.
4. **PawnIO & Argus** — status em tempo real do driver PawnIO, botão de instalação da versão oficial assinada v2.2.0, toggle opcional do Argus Task Manager, detecção automática e caminho customizado.

---

## 🛡️ PawnIO Assinado & Argus (Opcional)

- **PawnIO (Temperaturas de CPU & PCH)**: se o driver não estiver instalado, o Karmine pergunta na primeira execução se você deseja instalar a **versão oficial WHQL/EV assinada (`PawnIO_setup.exe` v2.2.0)**, validada por **SHA-256** antes da execução — compatível com jogos e sistemas anti-cheat.
- **Argus Task Manager**: se o [Argus](https://github.com/Ray-lea/Argus) não estiver instalado, o recurso inicia **desabilitado por padrão**. Caso instale o Argus depois, basta abrir **Configurações → PawnIO & Argus**, clicar em **Detectar Argus** e salvar.

---

## 🛠️ Compilar do Código-Fonte (Windows 11)

```powershell
# 1. Instalar Blood 0.0.25 (requer LLVM/Clang + VS Build Tools / Windows 11 SDK)
curl.exe -fsSLO https://raw.githubusercontent.com/anomalyco/blood/v0.0.25/tools/install/install.ps1
.\install.ps1 -Version 0.0.25

# 2. Compilar karmine.exe + Portable ZIP + Instalador Inno Setup + SHA256SUMS.txt
.\scripts\build-windows.ps1 -Version "0.1.0" -FetchPawnIO
```

---

## 📚 Documentação

Toda a documentação técnica do projeto fica organizada em [`/docs`](docs/) (e agentes de código devem começar pelo [`AGENTS.md`](AGENTS.md)):

- [`AGENTS.md`](AGENTS.md) — Guia e regras obrigatórias para agentes de código
- [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) — Arquitetura 100% Blood puro, GDI+ Layered Glass e janela de Configurações
- [`docs/PAWNIO_AND_ARGUS.md`](docs/PAWNIO_AND_ARGUS.md) — Segurança do PawnIO oficial assinado e cliente Argus MCP
- [`docs/BUILD_WINDOWS.md`](docs/BUILD_WINDOWS.md) — Build local, instalador, portátil e pipeline automático de Releases

---

<div align="center">
  Feito 100% em <strong>Blood</strong> · Licenciado sob <a href="LICENSE">MIT</a>
</div>
