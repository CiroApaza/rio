import 'package:flutter/material.dart';
import 'drywall_service.dart';
import '../captura_gobal/captura_service.dart';
import 'package:screenshot/screenshot.dart';

class DrywallScreen extends StatefulWidget {
  const DrywallScreen({super.key});

  @override
  State<DrywallScreen> createState() => _DrywallScreenState();
}

class _DrywallScreenState extends State<DrywallScreen> {
  final TextEditingController _largoController = TextEditingController(text: '10');
  final TextEditingController _altoController = TextEditingController(text: '2.40');
  final CapturaService _capturaService = CapturaService();

  ModoDrywall _modo = ModoDrywall.tabique;
  TipoTabique _tipoTabique = TipoTabique.gyplacContraplacado;
  double _separacionParantes = 40.0;
  double _desperdicios = 5.0;
  int _cantidadEsquinas = 2;
  RefuerzoEsquinas _refuerzoEsquinas = RefuerzoEsquinas.regular;
  bool _panelUnSoloLado = false;
  bool _conAislante = false;
  double _rendimientoAislante = 28.2;
  ConfiguracionMateriales _configMateriales = ConfiguracionMateriales();

  Map<String, dynamic>? _resultados;
  bool _mostrarConfigMateriales = false;

  void _calcular() {
    final largo = double.tryParse(_largoController.text) ?? 0;
    final alto = double.tryParse(_altoController.text) ?? 0;

    setState(() {
      if (_modo == ModoDrywall.tabique) {
        _resultados = CalculadoraDrywallService.calcularTabique(
          largo: largo,
          alto: alto,
          tipoTabique: _tipoTabique,
          config: _configMateriales,
          separacionParantes: _separacionParantes,
          desperdicios: _desperdicios,
          cantidadEsquinas: _cantidadEsquinas,
          refuerzoEsquinas: _refuerzoEsquinas,
          panelUnSoloLado: _panelUnSoloLado,
          conAislante: _conAislante,
          rendimientoAislante: _rendimientoAislante,
        );
      } else {
        _resultados = CalculadoraDrywallService.calcularCieloRaso(
          largoHab: largo,
          anchoHab: alto,
          config: _configMateriales,
          separacionParantes: _separacionParantes,
          desperdicios: _desperdicios,
          conAislante: _conAislante,
          rendimientoAislante: _rendimientoAislante,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final sw = MediaQuery.of(context).size.width;

    return Screenshot(
      controller: _capturaService.obtenerControlador(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Calculadora Drywall', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          backgroundColor: Colors.blue,
          centerTitle: true,
          iconTheme: const IconThemeData(color: Colors.white),
        ),
        body: Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSelectorModo(),
                  const SizedBox(height: 16),
                  _buildCard(
                    title: 'Dimensiones',
                    icon: Icons.straighten,
                    child: Row(
                      children: [
                        Expanded(child: _buildTextField(_largoController, _modo == ModoDrywall.tabique ? 'Largo (m)' : 'Largo Hab. (m)')),
                        const SizedBox(width: 8),
                        Expanded(child: _buildTextField(_altoController, _modo == ModoDrywall.tabique ? 'Alto (m)' : 'Ancho Hab. (m)')),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (_modo == ModoDrywall.tabique) _buildCard(
                    title: 'Tipo de Pared',
                    icon: Icons.layers,
                    child: _buildDropdownTipoTabique(),
                  ),
                  const SizedBox(height: 12),
                  _buildConfiguracionRapida(),
                  const SizedBox(height: 12),
                  _buildBotonAvanzado(),
                  if (_mostrarConfigMateriales) _buildConfiguracionMateriales(),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _calcular,
                      icon: const Icon(Icons.calculate),
                      label: const Text('CALCULAR MATERIALES'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                      ),
                    ),
                  ),
                  if (_resultados != null) ...[
                    const SizedBox(height: 20),
                    _buildResultadosWidget(),
                  ],
                  const SizedBox(height: 80),
                ],
              ),
            ),
            Positioned(
              bottom: 16,
              right: 16,
              child: FloatingActionButton(
                onPressed: () => _capturaService.compartirCaptura(context, 'drywall'),
                backgroundColor: Colors.blue,
                child: const Icon(Icons.share, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSelectorModo() {
    return Container(
      decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(10)),
      child: Row(
        children: [
          _buildModoBoton('TABIQUE', ModoDrywall.tabique, Icons.view_column),
          _buildModoBoton('CIELO RASO', ModoDrywall.cieloRaso, Icons.roofing),
        ],
      ),
    );
  }

  Widget _buildModoBoton(String label, ModoDrywall modo, IconData icon) {
    final activo = _modo == modo;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() { _modo = modo; _resultados = null; }),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: activo ? Colors.blue : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: activo ? Colors.white : Colors.grey, size: 18),
              const SizedBox(width: 4),
              Text(label, style: TextStyle(color: activo ? Colors.white : Colors.grey, fontWeight: FontWeight.bold, fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCard({required String title, required IconData icon, required Widget child}) {
    return Card(
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: Colors.blue, size: 20),
                const SizedBox(width: 6),
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
              ],
            ),
            const SizedBox(height: 10),
            child,
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(labelText: label, border: const OutlineInputBorder(), isDense: true),
    );
  }

  Widget _buildDropdownTipoTabique() {
    return DropdownButton<TipoTabique>(
      value: _tipoTabique,
      isExpanded: true,
      items: const [
        DropdownMenuItem(value: TipoTabique.gyplacContraplacado, child: Text('GYPLAC + GYPLAC')),
        DropdownMenuItem(value: TipoTabique.gyplacSuperboard, child: Text('GYPLAC + SUPERBOARD')),
        DropdownMenuItem(value: TipoTabique.gyplacAquapanel, child: Text('GYPLAC + AQUAPANEL')),
      ],
      onChanged: (v) => setState(() => _tipoTabique = v!),
    );
  }

  Widget _buildConfiguracionRapida() {
    return _buildCard(
      title: 'Configuracion Rápida',
      icon: Icons.tune,
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Sep. Parantes (cm):'),
              DropdownButton<double>(
                value: _separacionParantes,
                items: [30.0, 40.0, 48.0, 61.0].map((e) => DropdownMenuItem(value: e, child: Text('$e'))).toList(),
                onChanged: (v) => setState(() => _separacionParantes = v!),
              ),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Desperdicio (%):'),
              DropdownButton<double>(
                value: _desperdicios,
                items: [0.0, 2.5, 5.0, 7.5, 10.0].map((e) => DropdownMenuItem(value: e, child: Text('$e%'))).toList(),
                onChanged: (v) => setState(() => _desperdicios = v!),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBotonAvanzado() {
    return TextButton.icon(
      onPressed: () => setState(() => _mostrarConfigMateriales = !_mostrarConfigMateriales),
      icon: Icon(_mostrarConfigMateriales ? Icons.expand_less : Icons.expand_more),
      label: const Text('Opciones Avanzadas de Material'),
    );
  }

  Widget _buildConfiguracionMateriales() {
    return _buildCard(
      title: 'Dimensiones Internas',
      icon: Icons.build,
      child: Column(
        children: [
          _buildTextField(TextEditingController(text: _configMateriales.largoRiel.toString()), 'Largo Riel (m)'),
          const SizedBox(height: 8),
          _buildTextField(TextEditingController(text: _configMateriales.largoParante.toString()), 'Largo Parante (m)'),
        ],
      ),
    );
  }

  Widget _buildResultadosWidget() {
    final materiales = _resultados!['materiales'] as Map<String, dynamic>;
    final notas = _resultados!['notasTecnicas'] as List<String>;

    return _buildCard(
      title: 'Resultados Estimados',
      icon: Icons.assessment,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ...materiales.entries.map((e) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(child: Text(e.key, style: const TextStyle(fontWeight: FontWeight.w500))),
                Text('${e.value['cantidad']} ${e.value['unidad']}', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
              ],
            ),
          )),
          const Divider(),
          const Text('NOTAS:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
          ...notas.map((n) => Text(n, style: const TextStyle(fontSize: 11, color: Colors.grey))),
        ],
      ),
    );
  }
}
