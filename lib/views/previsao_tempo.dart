import 'package:flutter/material.dart';
import 'package:flutter_application_1/service/weather_service.dart';

class PrevisaoTempo extends StatefulWidget {
  const PrevisaoTempo({super.key});

  @override
  State<PrevisaoTempo> createState() => _PrevisaoTempoState();
}

class _PrevisaoTempoState extends State<PrevisaoTempo> {
  final _apiService = WeatherAPIService();
  final _controller = TextEditingController(text: 'Guarapuava, PR');
  late Future<Map<String, dynamic>> _futurePrevisao;

  @override
  void initState() {
    super.initState();
    _futurePrevisao = _apiService.buscaPrevisao(_controller.text);
  }

  void _buscar() {
    if (_controller.text.trim().isEmpty) return;
    setState(() {
      _futurePrevisao = _apiService.buscaPrevisao(_controller.text.trim());
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF1565C0),
        title: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.cloud, color: Colors.white),
            SizedBox(width: 8),
            Text(
              'Previsão do Tempo',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _buscar,
            tooltip: 'Atualizar',
          ),
        ],
      ),
      backgroundColor: const Color(0xFFE3F2FD),
      body: Column(
        children: [
          // Barra de busca
          Container(
            color: const Color(0xFF1976D2),
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: 'Ex: Guarapuava, PR',
                      hintStyle: TextStyle(color: Colors.white.withOpacity(0.6)),
                      prefixIcon: const Icon(Icons.search, color: Colors.white70),
                      filled: true,
                      fillColor: Colors.white.withOpacity(0.15),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(vertical: 10),
                    ),
                    onSubmitted: (_) => _buscar(),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _buscar,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFF1565C0),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 12,
                    ),
                  ),
                  child: const Text('Buscar'),
                ),
              ],
            ),
          ),

          Expanded(
            child: FutureBuilder<Map<String, dynamic>>(
              future: _futurePrevisao,
              builder: (context, snapshot) {
                switch (snapshot.connectionState) {
                  case ConnectionState.waiting:
                  case ConnectionState.none:
                    return const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircularProgressIndicator(
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Color(0xFF1565C0),
                            ),
                            strokeWidth: 4.0,
                          ),
                          SizedBox(height: 16),
                          Text(
                            'Buscando previsão...',
                            style: TextStyle(color: Color(0xFF1565C0)),
                          ),
                        ],
                      ),
                    );

                  default:
                    if (snapshot.hasError) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.cloud_off,
                                size: 60, color: Colors.red),
                            const SizedBox(height: 16),
                            Text(
                              'Erro ao buscar dados.\n${snapshot.error}',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                  color: Colors.red, fontSize: 16),
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton.icon(
                              onPressed: _buscar,
                              icon: const Icon(Icons.refresh),
                              label: const Text('Tentar novamente'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF1565C0),
                                foregroundColor: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    return _exibeResultado(snapshot.data!);
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _exibeResultado(Map<String, dynamic> dados) {
    final forecast = dados['forecast'] as List<dynamic>? ?? [];

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Card principal — condição atual
          _cardAtual(dados),

          // Título seção previsão
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 12, 16, 6),
            child: Text(
              'PRÓXIMOS DIAS',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1565C0),
                letterSpacing: 1.0,
              ),
            ),
          ),

          // Lista de previsão
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
            itemCount: forecast.length,
            itemBuilder: (context, index) =>
                _cardForecast(forecast[index] as Map<String, dynamic>),
          ),
        ],
      ),
    );
  }

  Widget _cardAtual(Map<String, dynamic> d) {
    return Container(
      margin: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1565C0), Color(0xFF0D47A1)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Cidade e data
          Text(
            d['city_name'] ?? d['city'] ?? '—',
            style: const TextStyle(
              color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            '${d['date']} · ${d['time']}',
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
          const SizedBox(height: 16),

          // Temperatura + ícone
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${d['temp']}°C',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 56,
                      fontWeight: FontWeight.w300,
                    ),
                  ),
                  Text(
                    d['description'] ?? '',
                    style: const TextStyle(
                      color: Colors.white70, fontSize: 14,
                    ),
                  ),
                ],
              ),
              Text(
                _condicaoEmoji(d['condition_slug'] ?? ''),
                style: const TextStyle(fontSize: 52),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Métricas
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _metrica('💧 Umidade', '${d['humidity']}%'),
              _metrica('💨 Vento', d['wind_speedy'] ?? '—'),
              _metrica(
                '☁️ Nuvens',
                '${(d['cloudiness'] as num).toStringAsFixed(0)}%',
              ),
            ],
          ),
          const Divider(color: Colors.white24, height: 24),

          // Nascer/Pôr do sol
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _solItem('🌅 Nascer', d['sunrise'] ?? '—'),
              _solItem('🌇 Pôr do sol', d['sunset'] ?? '—'),
              _solItem(
                '🧭 Vento',
                '${d['wind_cardinal'] ?? '—'}',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _metrica(String label, String valor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Text(label,
              style: const TextStyle(fontSize: 10, color: Colors.white70)),
          const SizedBox(height: 2),
          Text(valor,
              style: const TextStyle(
                  fontSize: 13, fontWeight: FontWeight.w500, color: Colors.white)),
        ],
      ),
    );
  }

  Widget _solItem(String label, String valor) {
    return Column(
      children: [
        Text(label,
            style: const TextStyle(fontSize: 10, color: Colors.white70)),
        const SizedBox(height: 2),
        Text(valor,
            style: const TextStyle(
                fontSize: 13, fontWeight: FontWeight.w500, color: Color(0xFFFFF176))),
      ],
    );
  }

  Widget _cardForecast(Map<String, dynamic> f) {
    final bool chuva = (f['rain'] as num) > 0;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 5),
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        leading: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(f['weekday'] ?? '',
                style: const TextStyle(
                    fontWeight: FontWeight.bold, fontSize: 13)),
            Text(f['date'] ?? '',
                style: const TextStyle(
                    fontSize: 10, color: Colors.grey)),
          ],
        ),
        title: Row(
          children: [
            Text(_condicaoEmoji(f['condition'] ?? ''),
                style: const TextStyle(fontSize: 22)),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                f['description'] ?? '',
                style: const TextStyle(fontSize: 13),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '${f['max']}° / ${f['min']}°',
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0D47A1),
              ),
            ),
            if (chuva)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.water_drop, size: 12, color: Color(0xFF1565C0)),
                  const SizedBox(width: 2),
                  Text(
                    '${f['rain_probability']}% · ${(f['rain'] as num).toStringAsFixed(1)}mm',
                    style: const TextStyle(
                        fontSize: 11, color: Color(0xFF1565C0)),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  String _condicaoEmoji(String slug) {
    const mapa = {
      'storm': '⛈️', 'snow': '❄️', 'hail': '🌨️', 'rain': '🌧️',
      'fog': '🌫️', 'clear_day': '☀️', 'clear_night': '🌙',
      'cloud': '☁️', 'cloudly_day': '⛅', 'cloudly_night': '🌥️',
      'sleet': '🌦️', 'wind': '💨', 'tornado': '🌪️',
    };
    return mapa[slug] ?? '🌤️';
  }
}
