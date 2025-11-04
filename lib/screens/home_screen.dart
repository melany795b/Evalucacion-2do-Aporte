import 'package:flutter/material.dart';
import 'package:evaluacion_2do_ap/models/tarea.dart';
import 'package:evaluacion_2do_ap/services/database_helper.dart';
import 'package:evaluacion_2do_ap/screens/task_form_screen.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final DatabaseHelper _databaseHelper = DatabaseHelper();
  List<Tarea> _tareas = [];

  @override
  void initState() {
    super.initState();
    _cargarTareas();
  }

  void _cargarTareas() async {
    List<Tarea> tareas = await _databaseHelper.getTareas();
    setState(() {
      _tareas = tareas;
    });
  }

  void _navegarAFormulario([Tarea? tarea]) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TaskFormScreen(tarea: tarea),
      ),
    );
    _cargarTareas();
  }

  void _eliminarTarea(int id) async {
    await _databaseHelper.deleteTarea(id);
    _cargarTareas();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Tarea eliminada')),
    );
  }

  void _mostrarDialogoEliminar(int id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar Tarea'),
        content: const Text('¿Estás seguro de que quieres eliminar esta tarea?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              _eliminarTarea(id);
              Navigator.pop(context);
            },
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }

  void _marcarCompletada(Tarea tarea, bool completada) async {
    tarea.completada = completada ? 1 : 0;
    await _databaseHelper.updateTarea(tarea);
    _cargarTareas();
  }

  Color _obtenerColorPrioridad(String prioridad) {
    switch (prioridad) {
      case 'alta':
        return Colors.red;
      case 'media':
        return Colors.orange;
      case 'baja':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  IconData _obtenerIconoPrioridad(String prioridad) {
    switch (prioridad) {
      case 'alta':
        return Icons.warning;
      case 'media':
        return Icons.access_time;
      case 'baja':
        return Icons.check_circle;
      default:
        return Icons.circle;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 253, 247, 255),
      appBar: AppBar(
        title: const Text('Tareas Pendientes!'),
        backgroundColor: const Color.fromARGB(255, 157, 76, 255),
        foregroundColor: Colors.white,
      ),
      body: _tareas.isEmpty
          ? const Center(
              child: Text(
                'No hay tareas\n¡Agrega una nueva tarea!',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
            )
          : ListView.builder(
              itemCount: _tareas.length,
              itemBuilder: (context, index) {
                Tarea tarea = _tareas[index];
                return Container(
                  margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
                  decoration: BoxDecoration(
                    color: _obtenerColorPrioridad(tarea.prioridad).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: _obtenerColorPrioridad(tarea.prioridad),
                      width: 1.5,
                    ),
                  ),
                  child: ListTile(
                    leading: Icon(
                      _obtenerIconoPrioridad(tarea.prioridad),
                      color: _obtenerColorPrioridad(tarea.prioridad),
                    ),
                    title: Text(
                      tarea.titulo,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        decoration: tarea.completada == 1
                            ? TextDecoration.lineThrough
                            : TextDecoration.none,
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (tarea.descripcion.isNotEmpty)
                          Text(
                            tarea.descripcion,
                            style: const TextStyle(fontSize: 14),
                          ),
                        const SizedBox(height: 4),
                        Text(
                          'Prioridad: ${tarea.prioridad.toUpperCase()}',
                          style: const TextStyle(fontSize: 12, color: Colors.black54),
                        ),
                        Text(
                          'Vence: ${tarea.fechaVencimiento.split("T")[0]}',
                          style: const TextStyle(fontSize: 12, color: Colors.black54),
                        ),
                      ],
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Checkbox(
                          value: tarea.completada == 1,
                          onChanged: (value) {
                            _marcarCompletada(tarea, value!);
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.redAccent),
                          onPressed: () => _mostrarDialogoEliminar(tarea.id!),
                        ),
                      ],
                    ),
                    onTap: () => _navegarAFormulario(tarea),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _navegarAFormulario(),
        backgroundColor: const Color.fromARGB(255, 157, 76, 255),
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }
}