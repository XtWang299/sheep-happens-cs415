VOXEL MICRO FARM — GODOT 1.2.0 / EXPANSION 02
Dopamine King | Godot 4.7.2 Standard, Windows x64, Compatibility renderer

START
Open examples/farm_expansion02.tscn and press F6, or run the supplied project.
1 / 2 / 3 / 4 select Till / Plant / Water / Harvest. Choose a crop, click a plot,
water once, wait 15–24 seconds, harvest and click Ship harvest to sell.
The first four crops yield six items per plot. Pumpkin, wheat and potato use
one larger plant per plot and yield one item. Seven crops match the Unity demo.
Click the shed door, coop entrance/hatch, well, compost front, wheelbarrow wheel,
crate lid and gate to animate them. Barrel and scarecrow interactions remain.
Sound toggles audio; Reset asks before clearing the current session.

INSTALL / REUSE
Copy addons/voxel_micro_farm into a Godot project and allow first import.
No Unity, Blender, .NET, editor plugin, autoload or custom InputMap is required.
Drag scenes/expansion02/PF_*.tscn into a scene. Keep their dependency folders.
The 98 native scenes mirror 40 baseline prefabs, 47 expansion assets and
11 ground/path/grass modules. They share 330 native mesh resources.
Refined baseline assets have separate Expansion02 wrappers so the old examples
remain intact. These are not 98 entirely new assets.
51 reviewed GLB exports in models/expansion02 include the 47 expansion models
and four refined baseline models. Exact source hashes are in data/expansion02.

CONTENTS
Buildings: farm shed, tool shelter, chicken coop with separate moving parts.
Crops: pumpkin, wheat, potato; three growth stages and harvest variants.
Storage: wheelbarrow, sacks, basket, stackable crate, lid and compositions.
Nature: shrubs, flowers, rocks, tree stump and two additional tree silhouettes.
Facilities: well, compost bin, directional sign, low/picket fences and gate.
Ground: the reviewed grass/path layout and sparse edge vegetation.
Accepted sounds are reused; no new crop inventory PNG icons are claimed.

MATERIALS / COLLISION / ANIMATION
1 unit = 1 metre. Nearest-filtered palette textures, flat normals and shared
native materials are configured. GLBs retain their own imported materials.
Engine lighting differs, so Unity and Godot output is not pixel-identical.
Static collision follows moving pivot children for pointer interaction.
This is a visual farming sample, not a physics-driven character/door system.
Review collision layers and use AnimatableBody3D for physical moving obstacles.
Crop and soil visual collisions are disabled inside the playable plots.
Motion tracks expose paths, offsets, axes, angles and scale multipliers.
No character controller, saving, multiplayer, LOD or lightmap UV2 is supplied.

LEGACY EXAMPLES
examples/farm_interactive.tscn remains the four-crop 1.1.0 playable farm.
examples/farm_showcase.tscn and examples/asset_overview.tscn remain available.
See documentation/Legacy_1.1.0.txt for those examples' controls and contents.

LICENSE
Free personal and commercial use under the included LICENSE.
You may modify and incorporate assets into games and finished works.
Do not redistribute or resell the assets as a standalone asset library.
Read LICENSE for complete terms. Existing third-party notices remain included.

SUPPORT
Website: https://dopamine-king.fancy-bloom-3544.chatgpt.site/
Updates: https://x.com/ziCheng82438936
Feedback: chellocsay@gmail.com
Include engine version, asset version, steps to reproduce and a screenshot.

中文快速开始
打开 examples/farm_expansion02.tscn 按 F6；工程默认入口也是新版农场。
1–4 切换翻土、播种、浇水和收获。下方选择作物，点击地块操作。
南瓜、小麦、土豆每块地一株；其余作物每块地六株。成熟后收获并出售。
可点击房门、鸡舍、水井、堆肥箱前板、车轮、箱盖和门等查看动画。
旧版 Demo 与资源标识保留。新版示例入口为 farm_expansion02.tscn。
