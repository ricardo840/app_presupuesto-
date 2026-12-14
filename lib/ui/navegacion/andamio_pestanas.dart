import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:go_router/go_router.dart';

import '../estilo.dart';
import '../textos.dart';

class _Pestana {
  const _Pestana(this.icono, this.nombre);

  final IconData icono;
  final String nombre;
}

const List<_Pestana> _pestanas = [
  _Pestana(CupertinoIcons.house, Textos.pestanaInicio),
  _Pestana(CupertinoIcons.folder, Textos.pestanaProyectos),
  _Pestana(CupertinoIcons.square_stack_3d_up, Textos.pestanaCatalogo),
  _Pestana(CupertinoIcons.money_dollar_circle, Textos.pestanaCobro),
  _Pestana(CupertinoIcons.settings, Textos.pestanaAjustes),
];

/// Las cinco pestañas con su barra inferior. Cada una conserva su estado.
class AndamioPestanas extends StatelessWidget {
  const AndamioPestanas({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final p = Paleta.de(context);
    final media = MediaQuery.of(context);
    return ColoredBox(
      color: p.fondo,
      child: Column(
        children: [
          Expanded(
            // La barra ya ocupa la zona de abajo del teléfono.
            child: MediaQuery.removePadding(
              context: context,
              removeBottom: true,
              child: shell,
            ),
          ),
          // La letra de la barra crece poco: cinco nombres deben caber.
          MediaQuery(
            data: media.copyWith(
              textScaler: TextScaler.linear(
                media.textScaler.scale(1).clamp(1.0, 1.3),
              ),
            ),
            child: CupertinoTabBar(
              currentIndex: shell.currentIndex,
              height: 60,
              backgroundColor: p.superficie,
              activeColor: p.acento,
              inactiveColor: p.textoSuave,
              border: Border(top: BorderSide(color: p.borde)),
              onTap: (i) =>
                  shell.goBranch(i, initialLocation: i == shell.currentIndex),
              items: [
                for (final t in _pestanas)
                  BottomNavigationBarItem(icon: _IconoPestana(t)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _IconoPestana extends StatelessWidget {
  const _IconoPestana(this.pestana);

  final _Pestana pestana;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Icon(pestana.icono, size: 26),
      FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          pestana.nombre,
          maxLines: 1,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        ),
      ),
    ],
  );
}
