# 🌡️ Temperature Monitor

Sistema de monitoramento de temperatura em tempo real com **Ruby on Rails 8**, **Apache Kafka** e **Karafka**.

## 📋 Sobre o Projeto

API REST que recebe leituras de sensores de temperatura, processa em tempo real via streaming com Kafka e dispara alertas automáticos por email quando a temperatura excede os limites configurados.

## 🏗️ Arquitetura

```
Sensor → API REST → PostgreSQL
         ↓
    Apache Kafka
      ↙ ↘
temperature_readings  temperature_alerts
      ↓                     ↓
Consumer (log)         Consumer (salva + email)
```

## 🛠️ Stack

| Tecnologia | Uso |
|---|---|
| Ruby on Rails 7 | API REST |
| Apache Kafka | Message streaming |
| Karafka | Consumer framework para Kafka |
| PostgreSQL | Banco de dados |
| Docker Compose | Infraestrutura (Kafka, Zookeeper, PostgreSQL) |
| Action Mailer | Notificações por email |
| Letter Opener Web | Simulação de emails em desenvolvimento |

## 📦 Pré-requisitos

- Ruby 3.2+
- Rails 8
- Docker e Docker Compose
- Bundler

## 🚀 Setup

### 1. Clone o repositório

```bash
git clone https://github.com/seu-usuario/temperature_monitor.git
cd temperature_monitor
```

### 2. Instale as dependências

```bash
bundle install
```

### 3. Suba a infraestrutura (Kafka, Zookeeper, PostgreSQL)

```bash
docker-compose up -d
```

### 4. Configure o banco de dados

```bash
rails db:create db:migrate
```

### 5. Crie os tópicos do Kafka

```bash
docker exec -it kafka kafka-topics --create --topic temperature_readings --bootstrap-server localhost:9092 --partitions 3 --replication-factor 1

docker exec -it kafka kafka-topics --create --topic temperature_alerts --bootstrap-server localhost:9092 --partitions 3 --replication-factor 1
```

### 6. Inicie os serviços

```bash
# Terminal 1 - Rails server
rails server

# Terminal 2 - Karafka consumers
bundle exec karafka server
```

## 📡 Endpoints da API

### Sensores

| Método | Endpoint | Descrição |
|---|---|---|
| GET | /api/v1/sensors | Listar sensores |
| POST | /api/v1/sensors | Criar sensor |
| GET | /api/v1/sensors/:id | Detalhe do sensor |
| PUT | /api/v1/sensors/:id | Atualizar sensor |
| DELETE | /api/v1/sensors/:id | Remover sensor |

### Leituras de Temperatura

| Método | Endpoint | Descrição |
|---|---|---|
| GET | /api/v1/sensors/:id/temperature_readings | Listar leituras |
| POST | /api/v1/sensors/:id/temperature_readings | Criar leitura |
| GET | /api/v1/sensors/:id/latest_reading | Última leitura |
| GET | /api/v1/sensors/:id/average | Média de temperatura |

### Alertas

| Método | Endpoint | Descrição |
|---|---|---|
| GET | /api/v1/sensors/:id/temperature_alerts | Listar alertas do sensor |

## 💡 Exemplos de Uso

### Criar um sensor

```bash
curl -s -X POST http://localhost:3000/api/v1/sensors \
  -H "Content-Type: application/json" \
  -d '{"sensor": {"name": "Sensor Sala", "max_temperature": 25.0}}'
```

### Registrar leitura (normal)

```bash
curl -s -X POST http://localhost:3000/api/v1/sensors/1/temperature_readings \
  -H "Content-Type: application/json" \
  -d '{"reading": {"temperature": 22.5}}'
```

### Registrar leitura (dispara alerta)

```bash
curl -s -X POST http://localhost:3000/api/v1/sensors/1/temperature_readings \
  -H "Content-Type: application/json" \
  -d '{"reading": {"temperature": 55.0}}'
```

## 📊 Painéis de Monitoramento

| Painel | URL |
|---|---|
| Karafka Web UI | http://localhost:3000/karafka |
| Letter Opener (emails) | http://localhost:3000/letter_opener |

## 🔄 Fluxo de Dados

1. POST na API cria uma TemperatureReading
2. A leitura é publicada no tópico Kafka `temperature_readings`
3. Se a temperatura excede o limite do sensor, um alerta é publicado em `temperature_alerts`
4. O TemperatureAlertsConsumer consome o alerta, salva no banco e envia email de notificação
5. O TemperatureReadingsConsumer consome a leitura e loga no sistema

## 📧 Notificações

Alertas de temperatura disparam emails automáticos com:

- Temperatura registrada
- Limite máximo configurado
- Excedente calculado
- Dados do sensor e timestamp

Em desenvolvimento, os emails são capturados pelo Letter Opener Web em `/letter_opener`.

## 📁 Estrutura do Projeto

```
app/
├── consumers/
│   ├── temperature_readings_consumer.rb
│   └── temperature_alerts_consumer.rb
├── controllers/api/v1/
│   ├── sensors_controller.rb
│   └── sensors/
│       ├── temperature_readings_controller.rb
│       └── temperature_alerts_controller.rb
├── mailers/
│   └── temperature_alert_mailer.rb
├── models/
│   ├── sensor.rb
│   ├── temperature_reading.rb
│   └── temperature_alert.rb
├── producers/
│   ├── sensor_readings_producer.rb
│   └── temperature_alerts_producer.rb
└── views/temperature_alert_mailer/
    └── critical_temperature.html.erb
```

## 📝 Licença

MIT License
