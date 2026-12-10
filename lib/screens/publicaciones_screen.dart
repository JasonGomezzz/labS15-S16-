import 'package:flutter/material.dart';

import '../models/publicacion.dart';
import '../services/publicacion_api_service.dart';
import '../utils/formato.dart';
import 'publicacion_form_screen.dart';

/// Pantalla principal: lista las publicaciones obtenidas de la API,
/// permite buscar, crear, editar y eliminar.
///
/// La lista que se ve en pantalla vive en `_publicaciones` (en memoria).
/// Se llena con el GET inicial y luego se actualiza localmente cada vez que
/// la API confirma un create/update/delete, porque JSONPlaceholder es una
/// API de pruebas que no guarda nada de verdad en su servidor. Si se hace
/// "pull to refresh", la lista vuelve a traer los datos originales de la
/// API (se explica en el README).
class PublicacionesScreen extends StatefulWidget {
  const PublicacionesScreen({super.key, this.servicio});

  final PublicacionApiService? servicio;

  @override
  State<PublicacionesScreen> createState() => _PublicacionesScreenState();
}

class _PublicacionesScreenState extends State<PublicacionesScreen> {
  late final PublicacionApiService _servicio;
  final TextEditingController _buscadorController = TextEditingController();

  List<Publicacion> _publicaciones = [];
  String _busqueda = '';
  bool _cargando = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _servicio = widget.servicio ?? PublicacionApiService();
    _cargar();
  }

  @override
  void dispose() {
    _buscadorController.dispose();
    if (widget.servicio == null) {
      _servicio.dispose();
    }
    super.dispose();
  }

  Future<void> _cargar() async {
    setState(() {
      _cargando = true;
      _error = null;
    });
    try {
      final publicaciones = await _servicio.listar();
      setState(() {
        _publicaciones = publicaciones;
        _cargando = false;
      });
    } catch (error) {
      setState(() {
        _error = error.toString();
        _cargando = false;
      });
    }
  }

  List<Publicacion> get _filtradas {
    if (_busqueda.trim().isEmpty) return _publicaciones;
    final texto = _busqueda.trim().toLowerCase();
    return _publicaciones
        .where((p) =>
            p.titulo.toLowerCase().contains(texto) ||
            p.cuerpo.toLowerCase().contains(texto))
        .toList();
  }

  Future<void> _irAFormulario({Publicacion? publicacion}) async {
    final resultado = await Navigator.of(context).push<Publicacion>(
      MaterialPageRoute(
        builder: (_) => PublicacionFormScreen(
          servicio: _servicio,
          publicacionExistente: publicacion,
        ),
      ),
    );

    if (resultado == null) return;

    setState(() {
      final indice = _publicaciones.indexWhere((p) => p.id == resultado.id);
      if (indice >= 0) {
        _publicaciones[indice] = resultado;
      } else {
        _publicaciones = [resultado, ..._publicaciones];
      }
    });
  }

  Future<void> _confirmarEliminar(Publicacion publicacion) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar publicación'),
        content: Text('¿Eliminar "${publicacion.titulo}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmar != true) return;
    await _eliminar(publicacion);
  }

  Future<void> _eliminar(Publicacion publicacion) async {
    final indiceOriginal = _publicaciones.indexWhere(
      (p) => p.id == publicacion.id,
    );
    if (indiceOriginal < 0) return;

    try {
      await _servicio.eliminar(publicacion.id);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se pudo eliminar: $error')),
      );
      return;
    }

    if (!mounted) return;
    setState(() {
      _publicaciones.removeAt(indiceOriginal);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('"${publicacion.titulo}" eliminada'),
        action: SnackBarAction(
          label: 'Deshacer',
          onPressed: () {
            setState(() {
              final posicion = indiceOriginal.clamp(0, _publicaciones.length);
              _publicaciones.insert(posicion, publicacion);
            });
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Publicaciones'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: TextField(
              controller: _buscadorController,
              decoration: const InputDecoration(
                labelText: 'Buscar por título o contenido',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (texto) => setState(() => _busqueda = texto),
            ),
          ),
          if (!_cargando && _error == null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Mostrando ${_filtradas.length} de ${_publicaciones.length} publicaciones',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ),
          Expanded(child: _contenido()),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _irAFormulario(),
        tooltip: 'Nueva publicación',
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _contenido() {
    if (_cargando) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.wifi_off, size: 48),
              const SizedBox(height: 12),
              Text('No se pudo cargar: $_error', textAlign: TextAlign.center),
              const SizedBox(height: 12),
              FilledButton(onPressed: _cargar, child: const Text('Reintentar')),
            ],
          ),
        ),
      );
    }

    final publicaciones = _filtradas;

    if (publicaciones.isEmpty) {
      return Center(
        child: Text(
          _publicaciones.isEmpty
              ? 'No hay publicaciones todavía'
              : 'No hay resultados para "$_busqueda"',
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _cargar,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: publicaciones.length,
        separatorBuilder: (context, index) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final publicacion = publicaciones[index];
          return Dismissible(
            key: ValueKey(publicacion.id),
            direction: DismissDirection.endToStart,
            background: Container(
              color: Theme.of(context).colorScheme.errorContainer,
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: const Icon(Icons.delete_outline),
            ),
            confirmDismiss: (_) async {
              await _confirmarEliminar(publicacion);
              return false; // la lista se actualiza por setState, no por Dismissible
            },
            child: ListTile(
              title: Text(publicacion.titulo,
                  maxLines: 1, overflow: TextOverflow.ellipsis),
              subtitle: Text(
                '${Formato.autor(publicacion.usuarioId)} · ${Formato.resumen(publicacion.cuerpo)}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              onTap: () => _irAFormulario(publicacion: publicacion),
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline),
                tooltip: 'Eliminar',
                onPressed: () => _confirmarEliminar(publicacion),
              ),
            ),
          );
        },
      ),
    );
  }
}
