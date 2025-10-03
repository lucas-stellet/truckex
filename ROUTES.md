# 🗺️ Rotas Disponíveis

O sistema possui 10 rotas diferentes através de Baton Rouge, Louisiana, que seguem ruas e rodovias reais. Cada simulador escolhe uma rota aleatoriamente ao iniciar.

## Visão Geral das Rotas

### 1. Downtown Loop 🏛️
**Descrição**: Círculo completo pelo centro de Baton Rouge
**Vias**: 3rd Street → North Boulevard → 19th Street → Government Street → Riverside
**Pontos de Interesse**:
- State Capitol
- Downtown Business District
- Old State Capitol
- Mississippi Riverfront

**Características**:
- Tráfego urbano denso
- Velocidades moderadas (30-50 km/h)
- Muitas interseções

---

### 2. LSU Campus 🎓
**Descrição**: Tour completo pelo campus da Louisiana State University
**Vias**: Highland Road → Nicholson Drive → Stadium Drive → Dalrymple Drive
**Pontos de Interesse**:
- LSU Tiger Stadium
- Campus principais buildings
- Nicholson Gateway
- Highland Road entrance

**Características**:
- Área universitária
- Velocidades reduzidas (20-40 km/h)
- Muito movimento durante horário de aulas

---

### 3. Government Street Corridor 🛣️
**Descrição**: Importante corredor leste-oeste conectando downtown à LSU
**Vias**: Government Street (completo)
**Pontos de Interesse**:
- State Capitol
- Mid-City District
- Highland Road intersection
- LSU North Gates

**Características**:
- Via principal comercial
- Velocidades médias (40-60 km/h)
- Tráfego constante

---

### 4. Florida Boulevard 🌴
**Descrição**: Principal corredor comercial no norte de Baton Rouge
**Vias**: Florida Boulevard (east-west)
**Pontos de Interesse**:
- North Baton Rouge Shopping
- Multiple shopping centers
- Residential areas

**Características**:
- Alta densidade comercial
- Velocidades variadas (30-60 km/h)
- Muitos semáforos

---

### 5. Airline Highway ✈️
**Descrição**: Corredor norte-sul, importante via comercial
**Vias**: Airline Highway (US 61)
**Pontos de Interesse**:
- Baton Rouge Metropolitan Airport
- Commercial strip
- Hotels e restaurantes

**Características**:
- Via rápida
- Velocidades altas (50-80 km/h)
- Menos interseções

---

### 6. I-10 to Mall 🏢
**Descrição**: Interstate 10 até Mall of Louisiana
**Vias**: I-10 East/West
**Pontos de Interesse**:
- Interstate 10
- Mall of Louisiana
- Siegen Lane exit
- Bluebonnet area

**Características**:
- Rodovia interestadual
- Velocidades máximas (80-110 km/h)
- Fluxo contínuo

---

### 7. Highland Road 🌳
**Descrição**: Conecta LSU ao sul de Baton Rouge
**Vias**: Highland Road
**Pontos de Interesse**:
- LSU South Campus
- Perkins Road intersection
- Residential neighborhoods
- Bluebonnet area

**Características**:
- Via arborizada
- Velocidades médias (40-60 km/h)
- Zona residencial premium

---

### 8. Perkins Road 🛍️
**Descrição**: Principal corredor comercial sul de Baton Rouge
**Vias**: Perkins Road
**Pontos de Interesse**:
- Perkins Rowe shopping center
- Multiple retail strips
- Restaurants
- Office buildings

**Características**:
- Altíssima densidade comercial
- Velocidades baixas-médias (30-50 km/h)
- Tráfego intenso

---

### 9. Nicholson Drive 🏫
**Descrição**: Atravessa o campus LSU de norte a sul
**Vias**: Nicholson Drive
**Pontos de Interesse**:
- LSU Campus (completo)
- Athletic facilities
- Academic buildings
- Student unions

**Características**:
- Campus universitário
- Velocidades muito baixas (20-35 km/h)
- Pedestres e ciclistas

---

### 10. Acadian Thruway 🚗
**Descrição**: Importante artéria norte-sul no lado leste
**Vias**: Acadian Thruway
**Pontos de Interesse**:
- East Baton Rouge
- Medical district
- Commercial areas
- Residential zones

**Características**:
- Via de médio porte
- Velocidades médias (45-65 km/h)
- Tráfego consistente

---

## Características Técnicas

### Geração de Rotas com OSRM
As rotas são geradas dinamicamente usando **OSRM (Open Source Routing Machine)**, que garante:
- ✅ **Rotas reais** que seguem ruas e rodovias de verdade
- ✅ **Respeita regras de trânsito** (mão única, proibições, etc)
- ✅ **Curvas suaves** e realistas
- ✅ **100% gratuito e open-source** (sem API keys necessárias)

Cada rota é definida por **waypoints** (pontos de passagem) e o OSRM calcula o melhor caminho entre eles:
- **4-6 waypoints** por rota definem o trajeto
- **OSRM retorna 100-300 pontos** GPS detalhados
- **Fallback routes** simples caso OSRM esteja indisponível

### Cálculo de Velocidade
A velocidade é calculada usando a **fórmula de Haversine** que considera:
- Distância real entre dois pontos GPS
- Tempo decorrido entre medições
- Resulta em velocidades realistas para cada tipo de via

### Duração
Com intervalo padrão de 5 segundos:
- **Rotas geradas por OSRM**: variável (10-20 minutos dependendo do trajeto)
- **Fallback routes**: ~5-8 minutos
- **Duração determinada** pelo número de pontos retornados pelo OSRM

## Como as Rotas São Escolhidas

```elixir
# Automaticamente escolhe uma rota aleatória
Truckex.start_simulator("travel-123", "truck-456", "driver-789")

# Ou especifique uma rota customizada
custom_route = [{30.4515, -91.1871}, {30.4520, -91.1870}, ...]
Truckex.start_simulator("travel-123", "truck-456", "driver-789", route: custom_route)
```

## Visualização no Mapa

No mapa em tempo real (`http://localhost:4000/map`), você verá:
- **Marcadores** na posição atual do veículo
- **Polylines coloridas** mostrando o trajeto percorrido
- **Popups** com informações ao clicar nos marcadores
- **Sidebar** com lista de veículos e suas velocidades

## Adicionando Novas Rotas

Para adicionar uma nova rota, edite `lib/truckex/simulator/routes.ex`:

**1. Defina os waypoints (pontos de passagem):**

```elixir
defp get_waypoints(11), do: [
  # Waypoint inicial
  {30.4515, -91.1871}, # Downtown
  # Pontos intermediários (opcional)
  {30.4200, -91.1600}, # Mid-point
  # Waypoint final (pode ser igual ao inicial para loops)
  {30.4515, -91.1871}  # Volta ao início
]
```

**2. Adicione fallback route (caso OSRM falhe):**

```elixir
defp fallback_route(11) do
  [
    {30.4515, -91.1871},
    {30.4350, -91.1735},
    {30.4200, -91.1600},
    {30.4515, -91.1871}
  ]
end
```

**3. Atualize a guard clause em `get_route/1`:**

```elixir
def get_route(index) when index in 1..11 do  # Era 1..10
  # ...
end
```

Pronto! O OSRM irá gerar automaticamente a rota completa seguindo as vias reais.

## Debugging de Rotas

Para visualizar uma rota específica:

```elixir
# No IEx - obter rota aleatória (usa OSRM)
iex> route = Truckex.Simulator.Routes.random_route()
iex> length(route)
247  # Número varia - gerado pelo OSRM

iex> route |> Enum.take(5)
[{30.4515, -91.1871}, {30.4516, -91.1869}, ...]

# Obter rota específica
iex> route = Truckex.Simulator.Routes.get_route(1)
[info] Route 1 loaded from OSRM with 247 points
[{30.4515, -91.1871}, ...]

# Testar apenas fallback (sem OSRM)
iex> Truckex.Simulator.Routes.fallback_route(1)
[{30.4515, -91.1871}, {30.4530, -91.1871}, ...]
```

### Visualizando Waypoints

```elixir
# Ver waypoints de uma rota
iex> waypoints = Truckex.Simulator.Routes.get_waypoints(1)
[{30.4515, -91.1871}, {30.4540, -91.1840}, {30.4510, -91.1834}, {30.4515, -91.1871}]
```

---

**Dica**: Inicie múltiplos simuladores para ver diferentes rotas ao mesmo tempo no mapa! 🚚📍

**Nota sobre OSRM**: Se estiver offline ou o serviço OSRM estiver indisponível, o sistema automaticamente usará as rotas fallback (mais simples, mas funcionais).
