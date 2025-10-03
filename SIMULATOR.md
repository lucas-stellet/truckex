# Vehicle Simulator

O simulador de veículos permite testar o sistema de rastreamento em tempo real sem precisar de dados reais.

## Como funciona

O `VehicleSimulator` é um GenServer que:
- Simula um caminhão percorrendo Baton Rouge, Louisiana
- Envia posições GPS a cada 5 segundos (configurável)
- Duração aproximada: 14 minutos
- Calcula velocidade automaticamente entre pontos usando fórmula Haversine
- Envia dados via HTTP POST para `/travel/events/:travel_id`

## Trajetos

O simulador escolhe **aleatoriamente** uma de **10 rotas diferentes** que seguem **vias reais** de Baton Rouge:

1. **Downtown Loop** - Círculo pelo centro seguindo 3rd St, North Blvd, 19th St, Government St
2. **LSU Campus** - Tour completo pelo campus via Highland Rd, Nicholson Dr, Stadium Dr, Dalrymple Dr
3. **Government Street Corridor** - Do centro até área da LSU via Government St
4. **Florida Boulevard** - Corredor leste-oeste no norte de Baton Rouge
5. **Airline Highway** - Importante corredor comercial norte-sul
6. **I-10 to Mall** - Interstate 10 até Mall of Louisiana
7. **Highland Road** - Conecta LSU ao sul de Baton Rouge
8. **Perkins Road** - Corredor comercial principal
9. **Nicholson Drive** - Através do campus LSU
10. **Acadian Thruway** - Importante corredor norte-sul

Cada rota tem **150-180 pontos** interpolados seguindo as vias, durando **12-15 minutos** com intervalo de 5 segundos.

## Como usar

### 1. Iniciar o servidor

```bash
mix phx.server
```

### 2. Em outro terminal, iniciar IEx

```bash
iex -S mix
```

### 3. Usar as funções demo

```elixir
# Demo padrão (5s entre posições, ~14 minutos, 173 pontos)
Truckex.Simulator.Demo.run()

# Demo rápido (2s entre posições, ~6 minutos)
Truckex.Simulator.Demo.run_fast()

# Múltiplos veículos simultâneos
Truckex.Simulator.Demo.run_multiple(3)

# Inscrever no PubSub e ver atualizações em tempo real
Truckex.Simulator.Demo.subscribe_and_watch()
```

### 4. Ou usar diretamente

```elixir
# Iniciar um simulador customizado
Truckex.start_simulator("travel-123", "truck-456", "driver-789")

# Com intervalo customizado (10 segundos)
Truckex.start_simulator("travel-123", "truck-456", "driver-789", interval: 10_000)
```

## Monitorando

### Via Logs

O simulador gera logs informativos:

```
[truck-456] Position 5/20: lat=30.412, lon=-91.178, speed=65.3 km/h
```

### Via PubSub

Inscreva-se no tópico `truck_positions`:

```elixir
Phoenix.PubSub.subscribe(Truckex.PubSub, "truck_positions")

# Agora você receberá mensagens:
# {:position_update, event}
```

### Via TravelStore

Consulte as posições armazenadas:

```elixir
# Todas as posições de uma viagem
Truckex.Delivery.TravelStore.get("travel-123")

# Todas as posições de todas as viagens
Truckex.Delivery.TravelStore.all()
```

## Exemplo completo

```elixir
# Terminal 1: Iniciar servidor
$ mix phx.server

# Terminal 2: IEx
$ iex -S mix

# No IEx:
iex> Phoenix.PubSub.subscribe(Truckex.PubSub, "truck_positions")
:ok

iex> Truckex.Simulator.Demo.run()
# Agora você verá as posições sendo enviadas a cada 5 segundos
# O trajeto completo levará ~14 minutos

# Conforme as posições chegam, você receberá:
# {:position_update, %{id: "...", travel_id: "...", latitude: ..., ...}}

# Consultar posições armazenadas em tempo real
iex> Truckex.Delivery.TravelStore.all() |> length()
# Verá o número crescendo: 1, 2, 3, ..., até 173

iex> Truckex.Delivery.TravelStore.get("travel-BR-123")
[%{id: "...", travel_id: "travel-BR-123", latitude: 30.4515, ...}, ...]
```

## Configuração avançada

### Trajeto customizado

```elixir
custom_route = [
  {30.4515, -91.1871},
  {30.4525, -91.1865},
  {30.4540, -91.1855}
]

Truckex.start_simulator(
  "travel-custom",
  "truck-999",
  "driver-custom",
  interval: 5_000,
  route: custom_route
)
```

### Múltiplos simuladores

```elixir
# Iniciar 5 veículos simultaneamente
pids = Truckex.Simulator.Demo.run_multiple(5)

# Parar um simulador específico
Process.exit(Enum.at(pids, 0), :normal)
```

## Troubleshooting

### Simulador não envia posições

Verifique se o servidor Phoenix está rodando em `http://localhost:4000`

### Mudando a URL base

Edite `lib/truckex/simulator/vehicle_simulator.ex`:

```elixir
@base_url "http://localhost:4000"  # Altere aqui
```

### Limpando dados armazenados

```elixir
Truckex.Delivery.TravelStore.clear()
```
