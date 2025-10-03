# 🗺️ Live Map Guide

## Visão Geral

O Truckex agora possui um mapa em tempo real que exibe a localização de todos os caminhões ativos usando **Leaflet.js + OpenStreetMap** - 100% gratuito, sem necessidade de API keys!

## Como usar

### 1. Iniciar o servidor Phoenix

```bash
mix phx.server
```

### 2. Acessar o mapa

Abra seu navegador em:

```
http://localhost:4000/map
```

### 3. Iniciar simuladores

Em outro terminal, abra IEx:

```bash
iex -S mix
```

E rode um dos comandos:

```elixir
# Simulador padrão (5s de intervalo, ~14 minutos)
Truckex.Simulator.Demo.run()

# Simulador rápido (2s de intervalo, ~6 minutos)
Truckex.Simulator.Demo.run_fast()

# Múltiplos veículos
Truckex.Simulator.Demo.run_multiple(3)
```

### 4. Observar o mapa

Você verá:
- 🚚 **Markers de caminhões** aparecendo no mapa em tempo real
- 🎨 **Trilhas coloridas** mostrando o trajeto de cada veículo
- 📊 **Sidebar** com lista de veículos ativos e suas estatísticas
- 📍 **Popups** ao clicar nos markers com informações detalhadas

## Features

### Mapa Interativo

- **Zoom e Pan**: Use mouse/touch para navegar
- **Markers**: Ícone 🚚 para cada veículo
- **Polylines**: Trilha do caminho percorrido
- **Popups**: Clique no marker para ver detalhes

### Sidebar de Veículos

Mostra para cada veículo:
- Vehicle ID
- Driver ID
- Travel ID
- Velocidade atual (km/h)
- Última atualização (timestamp)
- Coordenadas GPS

### Header com Estatísticas

- **Active Vehicles**: Número de veículos sendo rastreados
- **Total Events**: Total de posições registradas

## Arquitetura Técnica

### Stack

```
LiveView (Elixir)
    ↓
Phoenix PubSub
    ↓
JavaScript Hook (MapHook)
    ↓
Leaflet.js
    ↓
OpenStreetMap Tiles
```

### Fluxo de Dados

1. **Simulador** envia posição via HTTP POST
2. **Controller** valida input
3. **Producer** recebe evento
4. **Consumer** processa e armazena
5. **PubSub** faz broadcast
6. **LiveView** recebe atualização
7. **Hook** atualiza mapa via JavaScript

### Componentes

| Componente | Arquivo | Função |
|------------|---------|---------|
| LiveView | `map_live.ex` | Gerencia state e PubSub |
| Template | `map_live.html.heex` | UI do mapa |
| Hook | `map_hook.js` | Integração Leaflet |
| CSS | `app.css` | Estilos do mapa |

## Customização

### Mudar centro inicial do mapa

Edite `assets/js/map_hook.js`:

```javascript
this.map = L.map(this.el, {
  center: [30.4515, -91.1871], // Mude aqui
  zoom: 12
});
```

### Mudar cores das trilhas

Edite `getVehicleColor()` em `map_hook.js`:

```javascript
const colors = [
  '#3b82f6', // adicione ou modifique cores
  // ...
];
```

### Adicionar mais informações no popup

Edite `createPopupContent()` em `map_hook.js`:

```javascript
return `
  <div class="truck-popup">
    <h3>${vehicle_id}</h3>
    <!-- Adicione mais campos aqui -->
  </div>
`;
```

## Troubleshooting

### Mapa não carrega

1. Verifique se você tem internet (para baixar tiles do OpenStreetMap)
2. Abra o console do navegador (F12) e veja se há erros
3. Confirme que o Leaflet foi carregado: `window.L` deve existir

### Markers não aparecem

1. Verifique se o simulador está rodando
2. No console do navegador, digite: `liveSocket.enableDebug()`
3. Veja se os eventos `update-position` estão chegando

### Performance lenta

1. Reduza o número de simuladores simultâneos
2. Limpe posições antigas: `Truckex.Delivery.TravelStore.clear()`
3. Aumente o intervalo do simulador: `interval: 10_000`

## Próximos Passos

### Features sugeridas

- [ ] Filtro por veículo específico
- [ ] Clustering de markers quando há muitos veículos
- [ ] Heatmap de densidade de tráfego
- [ ] Replay de trajetos anteriores
- [ ] Exportar trajeto para GPX/KML
- [ ] Alertas para desvios de rota
- [ ] Modo escuro para o mapa

### Melhorias técnicas

- [ ] Cache de tiles para uso offline
- [ ] Compressão de polylines (algoritmo Douglas-Peucker)
- [ ] Debounce de atualizações muito frequentes
- [ ] Testes E2E com Wallaby
- [ ] Metrics com Telemetry

## Recursos

- [Leaflet Documentation](https://leafletjs.com/reference.html)
- [OpenStreetMap](https://www.openstreetmap.org/)
- [Phoenix LiveView Hooks](https://hexdocs.pm/phoenix_live_view/js-interop.html#client-hooks)

---

**Dica**: Para uma experiência completa, abra o mapa em uma tela e o IEx em outra. Você verá as posições atualizando em tempo real! 🚀
