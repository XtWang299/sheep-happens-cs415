Cozy Farm Kit - FREE SAMPLER (from v1.1)
========================================

A cute, chunky low-poly farm: soft bevels, rounded shapes and one small shared palette texture.
12 pieces, 13536 triangles in total.

CONTENTS
  Models/GLB/     12 pieces as binary glTF 2.0, palette texture embedded
  Textures/       cozy_farm_palette.png (the one texture every piece uses)
  README.txt, LICENSE.txt

  This is a sample of the full kit (133 pieces: terrain tiles, buildings, fences, six crops with
  growth stages, nature, props and animals, plus FBX / OBJ exports and a Godot 4 demo project).

CONVENTIONS
  Units       1 unit = 1 metre. Transforms are applied: every model imports at position 0,
              rotation 0, scale 1.
  Up / front  glTF: Y up, the front of a piece faces +Z. (Authored in Blender: Z up, front -Y.)
  Pivots      Props, buildings, crops, nature, animals: bottom centre, standing on y = 0.
              Ground tiles: centre of the walkable top surface (the block of earth hangs below).
              windmill_blades: the hub (so it can spin around its local Z axis in glTF).
  Grid        2 m. Ground tiles are 2 x 2 m blocks, top at y = 0 and 1 m deep, so a tile raised by
              1 m stacks exactly on the layer below (that is how the plateau in the demo is built).
              Grass is the high level; dirt, paths and water are sunk into the tile, so every tile
              border is flush with its neighbours.
              Fence / wall / hedge sections are 2 m long, centred, and chain along tile edges
              (end posts of neighbours coincide). Corner pieces: pivot at the corner post, one
              2 m arm along +X and one along -Z (glTF). Gates are 2 m sections.
              cliff_face / cliff_steps clad the side of a raised tile: pivot bottom centre on the
              tile border, rock sticks out 0.35 m (steps: 1.5 m). cliff_corner closes outer corners.
              Crops: one plant per 1 x 1 m cell (four per soil tile); on ground_soil the furrows
              run along X and the plants stand between the ridges at +-0.5 m.
  Windmill    Place windmill_blades at (0, 5.05, 1.62) relative to the windmill (glTF space) and
              rotate it around its local Z axis.
  Texture     One 128 x 128 PNG for the whole kit: 16 colour ramps (rows, 8 px tall) x 8 shades
              (columns, 16 px wide, dark to light). Every face maps all of its UVs to the centre of
              one swatch, so any filtering works (nearest or linear), mipmaps are safe, and you can
              recolour the kit by repainting swatches. Rows, top to bottom:
              grass, leaf, pine, orange, red, yellow, wood, bark, soil, sand, stone, white, pink, water, slate, purple.
  Material    One material for everything: CozyFarm_Palette. Opaque, non-metallic, roughness 0.9,
              single sided. No transparency (water and glass are opaque stylised colours), no
              emission, no normal maps. Normals are custom (soft bevel shading): keep imported
              normals, do not recalculate them.
  Meshes      One mesh per piece, triangulated, 72 to 8822 triangles.
  Collision   The models contain render meshes only.
  Animals     Static meshes in a standing pose. Not rigged, not animated.

ENGINE NOTES
  Godot 4     Tested with Godot 4.7.2: scale, orientation, material and texture import correctly
              with default settings.
  Blender     Tested (5.3): GLB, FBX and OBJ re-import with matching size, triangle count and UVs.
  Unity       NOT tested by the author. The files follow the usual conventions: GLB needs the glTFast package. Set Normals to "Import".
  Roblox      NOT tested by the author. What should help: one mesh per piece, every piece is far
              below the 20,000 triangle limit, one opaque texture, no transparency. 1 unit = 1 m, so scale to taste (1 stud is about 0.28 m).
  Unreal      NOT tested by the author.

PIECE LIST   (name, triangles, width x depth x height in metres)
  GROUND & TERRAIN (3)  -  2 x 2 m tiles (top at 0, 1 m deep so raised tiles stack), water, rock cladding, steps, bridge.
    ground_grass               180 tris   2.00 x  2.00 x  1.22  2 x 2 m grass tile
    ground_path_straight       304 tris   2.00 x  2.00 x  1.16  grass tile with a 1 m dirt path along X
    ground_soil                222 tris   2.00 x  2.00 x  1.07  2 x 2 m tilled soil plot: furrows along X, crops stand between the ridges

  BUILDINGS (1)  -  Whole buildings, front facing +Z in glTF; the windmill sails are a separate object.
    well                      2434 tris   2.37 x  2.04 x  2.67  stone well with roof, crank and bucket

  FENCES & WALLS (1)  -  2 m sections that chain on the grid, corners with 2 m arms, gates, end posts.
    fence_wood                 528 tris   2.18 x  0.18 x  1.05  2 m rustic rail fence

  CROPS (2)  -  Six crops, four growth stages each, plus the harvested item. One plant fits a 1 x 1 m cell.
    crop_carrot_4              678 tris   0.78 x  0.77 x  0.52  carrots, growth stage 4 of 4 (ripe)
    crop_pumpkin_4             482 tris   0.77 x  0.80 x  0.48  pumpkin, growth stage 4 of 4 (ripe)

  NATURE (2)  -  Trees (with autumn variants), bushes, hedge, flowers, rocks, stumps, mushrooms.
    tree_round                2176 tris   3.29 x  3.39 x  4.48  round leafy tree
    bush_round                1102 tris   1.52 x  1.33 x  0.91  round bush

  PROPS (2)  -  Farmyard clutter, tools, storage, signs.
    hay_bale                   732 tris   0.81 x  1.09 x  1.06  round hay bale
    crate                      924 tris   0.67 x  0.67 x  0.61  wooden crate

  ANIMALS (1)  -  Static, standing pose, one mesh each.
    chicken                   3774 tris   0.41 x  0.60 x  0.57  hen, standing

VERSION
  1.1  Mesh fixes. Every round bar (tool handles, ladder rungs, wheel spokes, legs, horns, stems) was inside out and is now wound correctly, so the models look right with back-face culling. Open undersides are closed, floating and detached parts are attached (well roof, bench stretcher, mailbox brace, market stall awning), overlapping coplanar faces (z-fighting) are gone. Same pieces, names, sizes, pivots and palette as 1.0: a drop-in replacement.
  1.0  First release.

See LICENSE.txt for the terms of use.
