import 'package:flutter/material.dart';

import '../models/publicacion.dart';
import '../services/publicacion_api_service.dart';
import '../theme/app_theme.dart';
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
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error al guardar: $error')));
    }
  }

  Future<void> _elegirAutor() async {
    final elegido = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.7,
          ),
          child: ListView(
            shrinkWrap: true,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 18, 20, 8),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text('Autor', style: AppText.itemTitle),
                ),
              ),
              ...List.generate(10, (i) => i + 1).map((id) {
                final seleccionado = id == _usuarioId;
                final color = AppColors.autor(id);
                return ListTile(
                  onTap: () => Navigator.of(context).pop(id),
                  leading: Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(9),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '$id',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: color,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  title: Text(
                    'Usuario #$id',
                    style: AppText.body.copyWith(color: AppColors.ink),
                  ),
                  trailing: seleccionado
                      ? const Icon(Icons.check_rounded, color: AppColors.accent)
                      : null,
                );
              }),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );

    if (elegido != null) setState(() => _usuarioId = elegido);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: AppBar(
        title: Text(
          widget.esEdicion ? 'Editar publicación' : 'Nueva publicación',
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            _GrupoCampos(
              children: [
                _Campo(
                  etiqueta: 'Título',
                  child: TextFormField(
                    key: const Key('campo-titulo'),
                    controller: _tituloController,
                    maxLength: 120,
                    autocorrect: false,
                    enableSuggestions: false,
                    style: const TextStyle(fontSize: 16, color: AppColors.ink),
                    buildCounter: (
                      _, {
                      required currentLength,
                      required isFocused,
                      maxLength,
                    }) => null,
                    validator: Validadores.validarTitulo,
                    textInputAction: TextInputAction.next,
                  ),
                ),
                _Campo(
                  etiqueta: 'Contenido',
                  child: TextFormField(
                    key: const Key('campo-contenido'),
                    controller: _cuerpoController,
                    maxLength: 500,
                    minLines: 4,
                    maxLines: 8,
                    autocorrect: false,
                    enableSuggestions: false,
                    style: const TextStyle(
                      fontSize: 16,
                      color: AppColors.ink,
                      height: 1.4,
                    ),
                    buildCounter: (
                      _, {
                      required currentLength,
                      required isFocused,
                      maxLength,
                    }) => null,
                    validator: Validadores.validarCuerpo,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _GrupoCampos(
              children: [
                InkWell(
                  onTap: _elegirAutor,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        const Text(
                          'Autor',
                          style: TextStyle(fontSize: 16, color: AppColors.ink),
                        ),
                        const Spacer(),
                        Container(
                          width: 26,
                          height: 26,
                          decoration: BoxDecoration(
                            color: AppColors.autor(_usuarioId)
                                .withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            '$_usuarioId',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                              color: AppColors.autor(_usuarioId),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Icon(
                          Icons.unfold_more_rounded,
                          size: 18,
                          color: AppColors.inkFaint,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),
            FilledButton(
              onPressed: _guardando ? null : _guardar,
              child: _guardando
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation(Colors.white),
                      ),
                    )
                  : Text(
                      widget.esEdicion
                          ? 'Guardar cambios'
                          : 'Crear publicación',
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Agrupa campos como una sección de Ajustes de iOS: una superficie blanca
/// con una línea fina entre cada campo, en vez de una caja por campo.
class _GrupoCampos extends StatelessWidget {
  const _GrupoCampos({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.hairline),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: children[i],
            ),
          ],
        ],
      ),
    );
  }
}

class _Campo extends StatelessWidget {
  const _Campo({required this.etiqueta, required this.child});

  final String etiqueta;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(etiqueta, style: AppText.sectionLabel),
        const SizedBox(height: 4),
        child,
      ],
    );
  }
}
