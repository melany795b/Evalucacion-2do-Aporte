import 'package:flutter/material.dart';
import 'package:evaluacion_2do_ap/models/tarea.dart';
import 'package:evaluacion_2do_ap/services/database_helper.dart';

class TaskFormScreen extends StatefulWidget {
  final Tarea? tarea;

  TaskFormScreen({this.tarea});

  @override
  _TaskFormScreenState createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _tituloController = TextEditingController();
  final _descripcionController = TextEditingController();
  String _prioridadSeleccionada = 'media';
  DateTime _fechaVencimiento = DateTime.now();

  final DatabaseHelper _databaseHelper = DatabaseHelper();

  @override
  void initState() {
    super.initState();
    if (widget.tarea != null) {
      _tituloController.text = widget.tarea!.titulo;
      _descripcionController.text = widget.tarea!.descripcion;
      _prioridadSeleccionada = widget.tarea!.prioridad;
      _fechaVencimiento = DateTime.parse(widget.tarea!.fechaVencimiento);
    }
  }

  Future<void> _seleccionarFecha() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _fechaVencimiento,
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );
    if (picked != null && picked != _fechaVencimiento) {
      setState(() {
        _fechaVencimiento = picked;
      });
    }
  }

  void _guardarTarea() async {
    if (_formKey.currentState!.validate()) {
      Tarea tarea = Tarea(
        id: widget.tarea?.id,
        titulo: _tituloController.text,
        descripcion: _descripcionController.text,
        prioridad: _prioridadSeleccionada,
        fechaVencimiento: _fechaVencimiento.toIso8601String(),
      );

      if (widget.tarea == null) {
        await _databaseHelper.insertTarea(tarea);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Tarea creada')),
        );
      } else {
        await _databaseHelper.updateTarea(tarea);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Tarea actualizada')),
        );
      }

      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.tarea == null ? 'Nueva Tarea' : 'Editar Tarea'),
        actions: [
          IconButton(
            icon: Icon(Icons.save),
            onPressed: _guardarTarea,
          ),
        ],
      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _tituloController,
                decoration: InputDecoration(
                  labelText: 'Título *',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Por favor ingresa un título';
                  }
                  return null;
                },
              ),
              SizedBox(height: 16),
              TextFormField(
                controller: _descripcionController,
                decoration: InputDecoration(
                  labelText: 'Descripción',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
              SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _prioridadSeleccionada,
                decoration: InputDecoration(
                  labelText: 'Prioridad',
                  border: OutlineInputBorder(),
                ),
                items: ['alta', 'media', 'baja']
                    .map((prioridad) => DropdownMenuItem(
                          value: prioridad,
                          child: Text(prioridad.toUpperCase()),
                        ))
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    _prioridadSeleccionada = value!;
                  });
                },
              ),
              SizedBox(height: 16),
              InkWell(
                onTap: _seleccionarFecha,
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: 'Fecha de Vencimiento',
                    border: OutlineInputBorder(),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(_fechaVencimiento.toString().split(' ')[0]),
                      Icon(Icons.calendar_today),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: _guardarTarea,
                child: Text('Guardar Tarea'),
                style: ElevatedButton.styleFrom(
                  minimumSize: Size(double.infinity, 50),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}