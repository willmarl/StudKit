# Icon template (1:1)

The game icon shows as a small tile (~150 px) with the title printed under it, so it needs no
name: one object, a strong silhouette, a bold colour field.

## Rules behind it
- **One object**, usually the game's vehicle, tool or character, seen from the front or a slight
  3/4, filling the square edge to edge. No scene.
- **Silhouette + 2-3 flat saturated colours + a thick dark outline.** A face if it has one.
- **Background:** one bold colour field (a radial glow or simple rays are fine), contrasting
  with the subject.
- **Text:** usually none. A short banner ("FIGHTS OFFLINE") at the bottom is the one exception.
  Never the game's name: among simulator and tycoon icons it is on 8% of the top 10% and 26.5%
  of the bottom quarter; any text at all 37% vs 59% (Intelfy's study, see thumbnail.md).
- **Study the niche:** `research.py ... --kind icon` gives the genre's top and bottom icons.
- **Test small:** shrink to 150 px; if the subject isn't instantly readable, simplify.

## Prompt
```prompt
A square Roblox game icon, 1:1, opaque, filling the whole square. One single object: {subject}, seen {view}, filling the frame almost edge to edge with a strong, instantly readable silhouette. Polished glossy 3D cartoon style with a thick dark outline, two or three bold saturated colours plus bright highlights. Background: {background}. {extras} {text_rule} It must read clearly when shrunk to 150 pixels: no scene, no small details, no Roblox logo, no watermark, no border.
```

## Defaults
- `view`: from the front, slightly from below, so it looks big and heroic
- `background`: a bold saturated colour field with a soft radial glow behind the subject
- `extras`: (empty)
- `text_rule` with `text` set: One short banner across the bottom with chunky white letters and a thick black outline, reading exactly: "{text}". No other words or letters.
- `text_rule` without `text`: No words anywhere in the image; numbers only where described above.
