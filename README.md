# Kiro Animated Wallpapers 👻

Papéis de parede **vivos** onde o Kiro (o fantasminha do [Kirinho](https://github.com/marcelolimax/kirinho))
desenha sozinho **arquiteturas de referência da AWS** na sua tela — narrando cada
passo e traçando os serviços, grupos e fluxos com efeito de caneta, no estilo dos
wallpapers *"Build On AWS"*.

![referência de estilo](assets/reference/aws9.jpeg)

## A ideia

O Kiro decide o que construir, anuncia (*"vou montar uma API serverless…"*) e vai
desenhando a arquitetura peça por peça: caixas de contêiner (VPC, região),
ícones de serviço nas cores da marca, setas de fluxo e fluxos de dados pulsando —
tudo com o traço trêmulo de desenho à mão. Ao terminar, pensa na próxima e recomeça.

## Como funciona

| Camada | O quê | Stack |
|--------|-------|-------|
| **Cena animada** | SVG que "se desenha" (`stroke-dashoffset`) + wobble sketch (`feTurbulence`) + narrador typewriter | HTML/SVG/JS puro, sem dependências |
| **Motor** | Sequenciador declarativo: `node()`, `group()`, `arrow()`, `say()`. Uma arquitetura = um roteiro de passos | `index.html` (embutido) |
| **Autonomia** | Fila embaralhada de cenas → sensação de "Kiro decidindo". Futuro: gerar arquiteturas via `/api/chat` do KiroCrew | `SCENES[]` |
| **Wallpaper (macOS)** | MVP: [Plash](https://github.com/sindresorhus/Plash) ou Chrome kiosk apontando pro arquivo. Nativo: wrapper Swift/AppKit com `WKWebView` em `desktopWindow` level (igual Kirinho) | — |

## Rodar / preview

```bash
cd kiro-animated-wallpapers
python3 -m http.server 8137 --bind 127.0.0.1
# abra http://127.0.0.1:8137
```

## Usar como wallpaper vivo no macOS

**Opção A — Plash (zero código):**
```bash
brew install --cask plash
# Plash → Open URL → file:///.../kiro-animated-wallpapers/index.html
```

**Opção B — wrapper nativo macOS (`native/`):** app AppKit (Swift puro, sem Xcode)
que hospeda um `WKWebView` numa `NSWindow` em nível `.desktopWindow` — atrás dos
ícones, em todos os Spaces, ignorando o mouse. Mesma técnica do Kirinho.

```bash
cd native
python3 gen_icon.py         # opcional: gera o icon.png (precisa de Pillow)
./build.sh                  # swiftc -O -> KiroWallpaper.app (web embutida + icns + ad-hoc sign)
open KiroWallpaper.app       # roda como wallpaper vivo
# instalar: cp -R KiroWallpaper.app /Applications/
```

Controle pela **barra de menu (👻)**: *Recarregar cena* / *Sair*. O app é um agente
(`LSUIElement`) — sem ícone no Dock. Reconstrói as janelas ao trocar/reconfigurar
monitores.

## Adicionar uma arquitetura

Cada cena é uma função `async` que usa as primitivas do motor:

```js
async function minhaArquitetura() {
  await setTitle('Minha Arquitetura');
  await say('Vou começar pela borda...');
  await node('cf', { x: 300, y: 400, cat:'network', label:'CloudFront', glyph:'🌐' });
  await node('s3', { x: 560, y: 400, cat:'storage',  label:'S3', glyph:'🪣' });
  await arrow('cf', 's3', { label:'origin' });
}
// registrar em SCENES[]
```

Coordenadas no espaço `viewBox` 1600×1000. `cat` mapeia a cor do serviço
(compute/storage/database/network/security/integration/analytics/ml/mgmt).

## Roadmap

- [x] MVP: motor self-drawing + narração + rotação autônoma
- [x] Ícones AWS oficiais (SVG do CDN IcePanel) no lugar dos monogramas/emoji
- [x] 5 arquiteturas: API Serverless, Web 3 Camadas, Data Lake de Auditoria, Plataforma EKS, Orientada a Eventos
- [x] Pulso de dados fluindo pelas setas + power-on ao final de cada cena
- [ ] Mais cenas: ML/SageMaker, Multi-região, Landing Zone
- [x] Wrapper nativo macOS (WKWebView em desktop level)
- [ ] Geração autônoma de arquiteturas via `/api/chat` do KiroCrew
- [ ] Textura de papel real + variações de tema (claro/escuro)

---
construído ao vivo por Kiro 👻
