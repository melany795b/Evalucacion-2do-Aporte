// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.
import 'package:flutter_test/flutter_test.dart';
import 'package:evaluacion_2do_ap/models/tarea.dart';
import 'package:evaluacion_2do_ap/services/database_helper.dart';

void main() {
  group('Pruebas de Base de Datos', () {
    late DatabaseHelper databaseHelper;

    setUp(() async {
      databaseHelper = DatabaseHelper();
      // Aquí podrías inicializar una base de datos en memoria para testing
    });

    test('Insertar y obtener tareas', () async {
      final tarea = Tarea(
        titulo: 'Tarea Test',
        prioridad: 'alta',
        fechaVencimiento: '2024-01-01',
      );

      final id = await databaseHelper.insertTarea(tarea);
      expect(id, greaterThan(0));

      final tareas = await databaseHelper.getTareas();
      expect(tareas.length, greaterThan(0));
    });

    test('Actualizar tarea', () async {
      final tarea = Tarea(
        titulo: 'Tarea Original',
        prioridad: 'media',
        fechaVencimiento: '2024-01-01',
      );

      final id = await databaseHelper.insertTarea(tarea);
      tarea.id = id;
      tarea.titulo = 'Tarea Actualizada';

      final filasAfectadas = await databaseHelper.updateTarea(tarea);
      expect(filasAfectadas, 1);
    });

    test('Eliminar tarea', () async {
      final tarea = Tarea(
        titulo: 'Tarea a Eliminar',
        prioridad: 'baja',
        fechaVencimiento: '2024-01-01',
      );

      final id = await databaseHelper.insertTarea(tarea);
      final filasAfectadas = await databaseHelper.deleteTarea(id);
      expect(filasAfectadas, 1);
    });
  });
}