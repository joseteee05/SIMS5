"""Write a manifest of the CC0 resources actually imported from Poly Haven."""
import json,sys
from pathlib import Path
art=Path('game/art')
manifest=['# Créditos y licencias','',
'Proyecto independiente con nombre de trabajo SIMS 5. Sin afiliación con Electronic Arts ni Maxis.','',
'El código del juego, el diseño urbano, la interfaz, la berlina Brisa y el taxi Estela, la animación, el símbolo y los temas Ventanas, Azotea y Planos se han creado para el proyecto.','',
'Godot Engine 4.7.2, licencia MIT y componentes de terceros. Ver Godot-License.txt y Godot-Copyright.txt. Outfit se distribuye bajo SIL Open Font License 1.1 en OFL.txt. Se incluye una instancia de peso 650.','',
'## Personajes','',
'Cuerpos base, objetivos de forma, esqueleto y pesos de [MPFB](https://github.com/makehumancommunity/mpfb2/tree/master/src/mpfb/data), con prendas, ojos, peinados y texturas del [paquete de sistema MakeHuman](https://static.makehumancommunity.org/assets/assetpacks/makehuman_system_assets.html), bajo CC0. Los modelos del juego se exportan ya vestidos. Créditos originales a Data Collection AB, Joel Palmius, Jonas Hauquier y los colaboradores del proyecto.','',
'## Escenarios','',
'Recursos de [Poly Haven](https://polyhaven.com/license) bajo CC0. Se han adaptado las mallas y el nivel de detalle para el juego.','']
for folder,ids in [('models',[p.stem for p in (art/'props').glob('*.glb') if p.stem not in {'berlina','taxi'}]),('skies',[p.stem for p in art.glob('*.hdr')]),('textures',[p.name.split('_diff_1k')[0] for p in (art/'surfaces').glob('*_diff_1k.jpg')])]:
    meta=json.load(open(Path(sys.argv[1])/(folder+'.json')))
    for name in sorted(ids):
        manifest.append('- ['+name+'](https://polyhaven.com/a/'+name+') · '+', '.join(meta[name]['authors']))
Path('docs/CREDITOS.md').write_text('\n'.join(manifest)+'\n')
