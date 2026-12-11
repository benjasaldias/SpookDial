-- Arma un .aseprite desde una descripción en JSON y PNG sueltos (lo usa tools/make_cinematic_art.py).
-- Uso: Aseprite.exe -b --script-param spec=C:\ruta\spec.json --script build_aseprite.lua
-- La descripción lleva: out, width, height, layers (de abajo hacia arriba), frames (duración en ms de cada cuadro),
-- cels ({layer, frame, image}, frame desde 1) y tags ({name, from, to, repeats}, desde 1; repeats > 0: el tag se ve esas
-- veces, y Aseprite Wizard no lo repite en Godot).
local file = io.open(app.params["spec"], "r")
local spec = json.decode(file:read("a"))
file:close()

local sprite = Sprite(spec.width, spec.height, ColorMode.RGB)
local layers = {}
for index, name in ipairs(spec.layers) do
  local layer
  if index == 1 then
    layer = sprite.layers[1]
  else
    layer = sprite:newLayer()
  end
  layer.name = name
  layers[name] = layer
end
for index, duration in ipairs(spec.frames) do
  if index > 1 then
    sprite:newEmptyFrame()
  end
  sprite.frames[index].duration = duration / 1000.0
end
for _, cel in ipairs(spec.cels) do
  local image = Image{ fromFile = cel.image }
  sprite:newCel(layers[cel.layer], cel.frame, image, Point(0, 0))
end
for _, tag in ipairs(spec.tags) do
  local made = sprite:newTag(tag.from, tag.to)
  made.name = tag.name
  if tag.repeats and tag.repeats > 0 then
    made.repeats = tag.repeats
  end
end
sprite:saveAs(spec.out)
sprite:close()
