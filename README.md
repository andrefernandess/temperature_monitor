# 🌡️ Temperature Monitor

Sistema de monitoramento de temperatura em tempo real com **Ruby on Rails 7.1.6**, **Apache Kafka** e **Karafka**.

## 📋 Sobre o Projeto

API REST que recebe leituras de sensores de temperatura, processa em tempo real via streaming com Kafka e dispara alertas automáticos por email quando a temperatura excede os limites configurados.

**Arquitetura Híbrida de Banco de Dados:**
- **PostgreSQL**: Armazena dados de sensores (SQL/ActiveRecord)
- **MongoDB**: Armazena histórico de leituras e alertas (NoSQL/Mongoid)

## 🛠️ Stack

| Tecnologia | Uso |
|---|---|
| Ruby on Rails 7.1.6 | API REST |
| Apache Kafka | Message streaming |
| Karafka | Consumer framework para Kafka |
| PostgreSQL | Banco de dados (Sensors) |
| MongoDB | Banco de dados (Temperature Readings, Alerts) |
| Mongoid | ODM para MongoDB |
| Docker Compose | Infraestrutura (Kafka, Zookeeper, PostgreSQL, MongoDB) |
| Action Mailer | Notificações por email |
| Letter Opener Web | Simulação de emails em desenvolvimento |

## 📦 Pré-requisitos

- Ruby 3.3.6
- Rails 7.1.6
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

### 3. Suba a infraestrutura (Kafka, Zookeeper, PostgreSQL, MongoDB)

```bash
docker-compose up -d
```

### 4. Configure os bancos de dados

```bash
# PostgreSQL - cria banco e executa migrations
rails db:create db:migrate

# MongoDB - Mongoid cria automaticamente ao salvar documentos
# Mas você pode verificar a conexão com:
# rails dbconsole --database=mongodb (se implementado)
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

## � Painéis de Monitoramento

Após iniciar o servidor Rails, acesse:

| Painel | URL | Descrição |
|---|---|---|
| Karafka Web UI | http://localhost:3000/karafka | Dashboard de monitoring dos consumers e tópicos Kafka |
| Letter Opener | http://localhost:3000/letter_opener | Visualização dos emails enviados em desenvolvimento |

## �🔄 Fluxo de Dados

1. **POST na API** - Um sensor envia uma leitura via `/api/v1/sensors/:id/temperature_readings`
2. **Salva em MongoDB** - TemperatureReading é armazenado no MongoDB
3. **Publica em Kafka** - A leitura é publicada no tópico `temperature_readings` via `SensorReadingsProducer`
4. **Validação de Alerta** - Se `temperature > sensor.max_temperature`, um alerta é publicado em `temperature_alerts`
5. **Consumers Processam**:
   - `TemperatureReadingsConsumer`: Consome do tópico `temperature_readings` e registra logs
   - `TemperatureAlertsConsumer`: Consome do tópico `temperature_alerts`, salva em MongoDB e envia email

## 🏗️ Arquitetura Detalhada

```
Sensor (Cliente)
   ↓ POST /api/v1/sensors/:id/temperature_readings
API REST (Rails)
   ↓ Salva em MongoDB
TemperatureReading (MongoDB)
   ↓ Publica via SensorReadingsProducer
Kafka: temperature_readings
   ├─→ TemperatureReadingsConsumer (Log)
   └─→ SensorReadingsProducer (verifica limite)
      ↓ Se temperature > max_temperature
   Publica via TemperatureAlertsProducer
Kafka: temperature_alerts
   ↓
TemperatureAlertsConsumer
   ├─→ Salva alerta em MongoDB (TemperatureAlert)
   └─→ Envia email via TemperatureAlertMailer
```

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
│   ├── application_consumer.rb
│   ├── temperature_readings_consumer.rb
│   └── temperature_alerts_consumer.rb
├── controllers/api/v1/
│   ├── base_controller.rb
│   ├── sensors_controller.rb
│   └── sensors/
│       ├── temperature_readings_controller.rb
│       └── temperature_alerts_controller.rb
├── mailers/
│   ├── application_mailer.rb
│   └── temperature_alert_mailer.rb
├── models/
│   ├── application_record.rb
│   ├── sensor.rb (PostgreSQL/ActiveRecord)
│   ├── temperature_reading.rb (MongoDB/Mongoid)
│   └── temperature_alert.rb (MongoDB/Mongoid)
├── producers/
│   ├── sensor_readings_producer.rb
│   └── temperature_alerts_producer.rb
└── views/temperature_alert_mailer/
    └── critical_temperature.html.erb
```

## 📝 Licença

MIT License
