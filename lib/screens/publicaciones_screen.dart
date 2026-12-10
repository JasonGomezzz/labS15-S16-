import 'package:flutter/material.dart';

import '../models/publicacion.dart';
import '../services/publicacion_api_service.dart';
import '../theme/app_theme.dart';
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
        content: Text('Se eliminará "${publicacion.titulo}".'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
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
      backgroundColor: AppColors.paper,
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            const SliverToBoxAdapter(child: _Cabecera()),
            SliverToBoxAdapter(
              child: _Buscador(
                controller: _buscadorController,
                onChanged: (texto) => setState(() => _busqueda = texto),
              ),
            ),
            if (!_cargando && _error == null)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
                  child: Text(
                    'Mostrando ${_filtradas.length} de ${_publicaciones.length} publicaciones',
                    style: AppText.sectionLabel,
                  ),
                ),
              ),
            _contenidoSliver(),
            const SliverToBoxAdapter(child: SizedBox(height: 96)),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _irAFormulario(),
        icon: const Icon(Icons.add),
        label: const Text('Nueva publicación'),
      ),
    );
  }

  Widget _contenidoSliver() {
    if (_cargando) {
      return const SliverFillRemaining(
        hasScrollBody: false,
        child: Center(child: CircularProgressIndicator(color: AppColors.accent)),
      );
    }

    if (_error != null) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: _EstadoVacio(
          icono: Icons.cloud_off_rounded,
          titulo: 'No se pudo conectar',
          mensaje: _error!,
          accion: ('Reintentar', _cargar),
        ),
      );
    }

    final publicaciones = _filtradas;

    if (publicaciones.isEmpty) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: _EstadoVacio(
          icono: _publicaciones.isEmpty
              ? Icons.auto_stories_outlined
              : Icons.search_off_rounded,
          titulo: _publicaciones.isEmpty
              ? 'No hay publicaciones todavía'
              : 'Sin resultados',
          mensaje: _publicaciones.isEmpty
              ? 'Crea la primera con el botón de abajo.'
              : 'Nada coincide con "$_busqueda".',
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.only(top: 4),
      sliver: SliverList.separated(
        itemCount: publicaciones.length,
        separatorBuilder: (context, index) => const Padding(
          padding: EdgeInsets.only(left: 68),
          child: Divider(height: 1),
        ),
        itemBuilder: (context, index) {
          final publicacion = publicaciones[index];
          return Dismissible(
            key: ValueKey(publicacion.id),
            direction: DismissDirection.endToStart,
            background: Container(
              color: AppColors.dangerSoft,
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: const Icon(Icons.delete_outline_rounded,
                  color: AppColors.danger),
            ),
            confirmDismiss: (_) async {
              await _confirmarEliminar(publicacion);
              return false; // la lista se actualiza por setState, no por Dismissible
            },
            child: _FilaPublicacion(
              publicacion: publicacion,
              onTap: () => _irAFormulario(publicacion: publicacion),
              onEliminar: () => _confirmarEliminar(publicacion),
            ),
          );
        },
      ),
    );
  }
}

class _Cabecera extends StatelessWidget {
  const _Cabecera();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: Text('Publicaciones', style: AppText.display),
    );
  }
}

class _Buscador extends StatelessWidget {
  const _Buscador({required this.controller, required this.onChanged});

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Container(
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.hairline),
        ),
        child: Row(
          children: [
            const Icon(Icons.search_rounded, size: 20, color: AppColors.inkFaint),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                controller: controller,
                onChanged: onChanged,
                style: const TextStyle(fontSize: 16, color: AppColors.ink),
                decoration: const InputDecoration(
                  hintText: 'Buscar por título o contenido',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilaPublicacion extends StatelessWidget {
  const _FilaPublicacion({
    required this.publicacion,
    required this.onTap,
    required this.onEliminar,
  });

  final Publicacion publicacion;
  final VoidCallback onTap;
  final VoidCallback onEliminar;

  @override
  Widget build(BuildContext context) {
    final colorAutor = AppColors.autor(publicacion.usuarioId);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 12, 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _MonogramaAutor(usuarioId: publicacion.usuarioId, color: colorAutor),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    publicacion.titulo,
                    style: AppText.itemTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    Formato.resumen(publicacion.cuerpo, maxCaracteres: 92),
                    style: AppText.body,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: onEliminar,
              tooltip: 'Eliminar',
              icon: const Icon(Icons.delete_outline_rounded,
                  size: 20, color: AppColors.inkFaint),
              visualDensity: VisualDensity.compact,
            ),
          ],
        ),
      ),
    );
  }
}

class _MonogramaAutor extends StatelessWidget {
  const _MonogramaAutor({required this.usuarioId, required this.color});

  final int usuarioId;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 38,
      height: 38,
      margin: const EdgeInsets.only(top: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(11),
      ),
      alignment: Alignment.center,
      child: Text(
        '$usuarioId',
        style: TextStyle(
          fontFamily: '.SF Pro Text',
          fontSize: 15,
          fontWeight: FontWeight.w800,
          color: color,
        ),
      ),
    );
  }
}

class _EstadoVacio extends StatelessWidget {
  const _EstadoVacio({
    required this.icono,
    required this.titulo,
    required this.mensaje,
    this.accion,
  });

  final IconData icono;
  final String titulo;
  final String mensaje;
  final (String, VoidCallback)? accion;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icono, size: 40, color: AppColors.inkFaint),
            const SizedBox(height: 14),
            Text(titulo, style: AppText.itemTitle, textAlign: TextAlign.center),
            const SizedBox(height: 6),
            Text(mensaje, style: AppText.body, textAlign: TextAlign.center),
            if (accion != null) ...[
              const SizedBox(height: 18),
              TextButton(
                onPressed: accion!.$2,
                style: TextButton.styleFrom(foregroundColor: AppColors.accent),
                child: Text(accion!.$1),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
