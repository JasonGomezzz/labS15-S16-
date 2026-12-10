import 'package:flutter/material.dart';

import '../models/publicacion.dart';
import '../services/publicacion_api_service.dart';
import '../utils/validadores.dart';

/// Formulario para crear o editar una publicación.
///
/// Si [publicacionExistente] es `null` se crea una nueva (POST); si no, se
/// edita la existente (PUT). Al guardar, hace `Navigator.pop` devolviendo la
/// publicación resultante para que la pantalla de lista actualice su copia
/// en memoria.
class PublicacionFormScreen extends StatefulWidget {
  const PublicacionFormScreen({
    super.key,
    required this.servicio,
    this.publicacionExistente,
  });

  final PublicacionApiService servicio;
  final Publicacion? publicacionExistente;

  bool get esEdicion => publicacionExistente != null;

  @override
  State<PublicacionFormScreen> createState() => _PublicacionFormScreenState();
}

class _PublicacionFormScreenState extends State<PublicacionFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _tituloController;
  late final TextEditingController _cuerpoController;
  late int _usuarioId;

  bool _guardando = false;

  @override
  void initState() {
    super.initState();
    final existente = widget.publicacionExistente;
    _tituloController = TextEditingController(text: existente?.titulo ?? '');
    _cuerpoController = TextEditingController(text: existente?.cuerpo ?? '');
    _usuarioId = existente?.usuarioId ?? 1;
  }

  @override
  void dispose() {
    _tituloController.dispose();
    _cuerpoController.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _guardando = true);

    final borrador = Publicacion(
      id: widget.publicacionExistente?.id ?? 0,
      usuarioId: _usuarioId,
      titulo: _tituloController.text.trim(),
      cuerpo: _cuerpoController.text.trim(),
    );

    try {
      final resultado = widget.esEdicion
          ? await widget.servicio.actualizar(borrador)
          : await widget.servicio.crear(borrador);

      if (!mounted) return;
      Navigator.of(context).pop(resultado);
    } catch (error) {
      if (!mounted) return;
      setState(() => _guardando = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al guardar: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.esEdicion ? 'Editar publicación' : 'Nueva publicación'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _tituloController,
                maxLength: 120,
                autocorrect: false,
                enableSuggestions: false,
                decoration: const InputDecoration(
                  labelText: 'Título',
                  border: OutlineInputBorder(),
                ),
                validator: Validadores.validarTitulo,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _cuerpoController,
                maxLength: 500,
                minLines: 4,
                maxLines: 8,
                autocorrect: false,
                enableSuggestions: false,
                decoration: const InputDecoration(
                  labelText: 'Contenido',
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
                validator: Validadores.validarCuerpo,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<int>(
                initialValue: _usuarioId,
                decoration: const InputDecoration(
                  labelText: 'Autor (usuario de prueba de la API)',
                  border: OutlineInputBorder(),
                ),
                items: List.generate(10, (i) => i + 1)
                    .map((id) => DropdownMenuItem(
                          value: id,
                          child: Text('Usuario #$id'),
                        ))
                    .toList(),
                onChanged: (valor) {
                  if (valor != null) setState(() => _usuarioId = valor);
                },
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _guardando ? null : _guardar,
                child: _guardando
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(widget.esEdicion ? 'Guardar cambios' : 'Crear publicación'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
