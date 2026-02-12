puts "🧹 Limpando dados..."
TemperatureReading.delete_all
Sensor.destroy_all

puts "🔧 Criando sensores..."
sensors = Sensor.create!([
  { name: "Sensor Sala A", location: "Sala de Reunião A", status: "active" },
  { name: "Sensor Lab B", location: "Laboratório B", status: "active" },
  { name: "Sensor CPD", location: "Data Center", status: "active" },
  { name: "Sensor Externo", location: "Área Externa", status: "inactive" }
])

puts "🌡️ Gerando leituras de temperatura..."
sensors.each do |sensor|
  base_temp = case sensor.location
              when "Data Center" then 22.0
              when "Área Externa" then 28.0
              else 24.0
              end

  48.times do |i|
    recorded_at = (48 - i).hours.ago
    variation = rand(-3.0..3.0).round(1)

    TemperatureReading.create!(
      sensor_id: sensor.id,
      temperature: (base_temp + variation).round(1),
      recorded_at: recorded_at
    )
  end

  puts "  ✅ #{sensor.name}: 48 leituras criadas"
end

total = TemperatureReading.count
puts "\n🎉 Seed concluído! #{Sensor.count} sensores e #{total} leituras criadas."
