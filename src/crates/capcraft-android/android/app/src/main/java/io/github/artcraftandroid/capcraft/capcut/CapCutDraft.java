package io.github.artcraftandroid.capcraft.capcut;

import org.json.JSONArray;
import org.json.JSONObject;

import java.util.ArrayList;
import java.util.Collections;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * What a CapCut project on a computer holds that CapCraft can bring in: its frame, its video and
 * photo clips, and its sound, read from the project's draft_content.json. Nothing here touches the
 * phone: it only reads the JSON, so it can be tried on any machine.
 *
 * <p>CapCut keeps times in microseconds, as CapCraft does. Its positions are in half frames
 * (1.0 is half the frame's width or height from the centre) with up positive; CapCraft's are in
 * frames with down positive.
 */
public final class CapCutDraft {
    /** One clip of the project, ready to be placed. */
    public static final class Item {
        /** "video", "image" or "audio". */
        public String kind;
        /** Where the file is, from the project's folder ("video/ABC.mp4"), or just its name when CapCut linked a file elsewhere. */
        public String file;
        /** The name of the file alone. */
        public String fileName;
        /** The clip's own name, when CapCut has one. */
        public String label = "";
        /** 0 for the main video row, 1 and up for the rows over it, -1 for sound. */
        public int row;
        /** Where the clip starts on the timeline, and how long it plays there, in microseconds. */
        public long startUs, durationUs;
        /** The part of the file it plays, in microseconds. */
        public long sourceStartUs, sourceDurationUs;
        public double speed = 1.0;
        public double volume = 1.0;
        public double opacity = 1.0;
        public double scale = 1.0;
        /** In frames from the centre, down positive: CapCraft's way. */
        public double offsetX, offsetY;
        /** Clockwise degrees. */
        public double rotation;
        public boolean flipH, flipV, reverse;
    }

    public String name = "";
    public int width = 1080, height = 1920, fps = 30;
    public long durationUs;
    public final List<Item> items = new ArrayList<>();
    /** What was left out, in words a person can read: "3 textos", "2 transiciones". */
    public final List<String> skipped = new ArrayList<>();

    /** Reads a draft; throws when it is no CapCut draft, or one CapCut has locked. */
    public static CapCutDraft parse(String json) throws Exception {
        String text = json == null ? "" : json.trim();
        if (text.startsWith("﻿")) text = text.substring(1).trim();
        if (!text.startsWith("{")) {
            throw new IllegalArgumentException("Este proyecto de CapCut está protegido (encriptado) y no se puede leer.");
        }
        JSONObject root = new JSONObject(text);
        if (!root.has("tracks") || !root.has("materials")) {
            throw new IllegalArgumentException("Este archivo no parece un proyecto de CapCut.");
        }
        CapCutDraft draft = new CapCutDraft();
        draft.name = root.optString("name", "");
        draft.durationUs = root.optLong("duration", 0);
        JSONObject canvas = root.optJSONObject("canvas_config");
        if (canvas != null) {
            int w = canvas.optInt("width", 0), h = canvas.optInt("height", 0);
            if (w > 0 && h > 0) {
                draft.width = w;
                draft.height = h;
            }
        }
        double fps = root.optDouble("fps", 30.0);
        draft.fps = (int) Math.max(1, Math.min(120, Math.round(fps)));

        JSONObject materials = root.getJSONObject("materials");
        Map<String, JSONObject> videos = byId(materials.optJSONArray("videos"));
        Map<String, JSONObject> audios = byId(materials.optJSONArray("audios"));
        Map<String, JSONObject> speeds = byId(materials.optJSONArray("speeds"));
        Map<String, JSONObject> animations = byId(materials.optJSONArray("material_animations"));
        Map<String, JSONObject> transitions = byId(materials.optJSONArray("transitions"));

        int texts = 0, stickers = 0, effects = 0, filters = 0, animated = 0, changes = 0, curves = 0, joined = 0;
        int row = 0;
        JSONArray tracks = root.getJSONArray("tracks");
        for (int t = 0; t < tracks.length(); t++) {
            JSONObject track = tracks.getJSONObject(t);
            String type = track.optString("type");
            JSONArray segments = track.optJSONArray("segments");
            if (segments == null || segments.length() == 0) continue;
            boolean video = type.equals("video");
            boolean sound = type.equals("audio");
            if (!video && !sound) {
                switch (type) {
                    case "text": texts += segments.length(); break;
                    case "sticker": stickers += segments.length(); break;
                    case "effect": effects += segments.length(); break;
                    case "filter": filters += segments.length(); break;
                    default: break;
                }
                continue;
            }
            int thisRow = video ? row++ : -1;
            List<Item> placed = new ArrayList<>();
            for (int s = 0; s < segments.length(); s++) {
                JSONObject seg = segments.getJSONObject(s);
                if (!seg.optBoolean("visible", true)) continue;
                JSONObject material = (video ? videos : audios).get(seg.optString("material_id"));
                if (material == null) continue;
                Item item = new Item();
                String mediaType = material.optString("type");
                item.kind = sound ? "audio" : (mediaType.equals("photo") ? "image" : "video");
                String path = material.optString("path", "");
                item.file = relative(path);
                item.fileName = lastName(path);
                item.label = material.optString("material_name", "");
                item.row = thisRow;
                JSONObject src = seg.optJSONObject("source_timerange");
                JSONObject tgt = seg.optJSONObject("target_timerange");
                if (tgt == null) continue;
                item.startUs = tgt.optLong("start", 0);
                item.durationUs = tgt.optLong("duration", 0);
                if (src != null) {
                    item.sourceStartUs = src.optLong("start", 0);
                    item.sourceDurationUs = src.optLong("duration", item.durationUs);
                } else {
                    item.sourceDurationUs = item.durationUs;
                }
                if (item.durationUs <= 0) continue;
                item.speed = seg.optDouble("speed", 1.0);
                if (!(item.speed > 0)) item.speed = 1.0;
                item.volume = seg.optDouble("volume", 1.0);
                item.reverse = seg.optBoolean("reverse", false);
                JSONObject clip = seg.optJSONObject("clip");
                if (clip != null) {
                    item.opacity = clip.optDouble("alpha", 1.0);
                    JSONObject scale = clip.optJSONObject("scale");
                    if (scale != null) item.scale = scale.optDouble("x", 1.0);
                    JSONObject move = clip.optJSONObject("transform");
                    if (move != null) {
                        item.offsetX = move.optDouble("x", 0.0) / 2.0;
                        item.offsetY = -move.optDouble("y", 0.0) / 2.0;
                    }
                    item.rotation = clip.optDouble("rotation", 0.0);
                    JSONObject flip = clip.optJSONObject("flip");
                    if (flip != null) {
                        item.flipH = flip.optBoolean("horizontal", false);
                        item.flipV = flip.optBoolean("vertical", false);
                    }
                }
                // what CapCut does to the clip that CapCraft does not bring over
                JSONArray refs = seg.optJSONArray("extra_material_refs");
                if (refs != null) {
                    for (int r = 0; r < refs.length(); r++) {
                        String ref = refs.optString(r);
                        JSONObject anim = animations.get(ref);
                        if (anim != null && anim.optJSONArray("animations") != null && anim.getJSONArray("animations").length() > 0) animated++;
                        if (transitions.containsKey(ref)) changes++;
                        JSONObject sp = speeds.get(ref);
                        if (sp != null && sp.optString("mode", "0").equals("1")) curves++;
                    }
                }
                if (seg.optJSONArray("common_keyframes") != null && seg.getJSONArray("common_keyframes").length() > 0) joined++;
                placed.add(item);
            }
            Collections.sort(placed, (a, b) -> Long.compare(a.startUs, b.startUs));
            draft.items.addAll(placed);
        }
        addCount(draft.skipped, texts, "texto", "textos");
        addCount(draft.skipped, stickers, "sticker", "stickers");
        addCount(draft.skipped, effects, "efecto", "efectos");
        addCount(draft.skipped, filters, "filtro", "filtros");
        addCount(draft.skipped, animated, "animación", "animaciones");
        addCount(draft.skipped, changes, "transición", "transiciones");
        addCount(draft.skipped, curves, "curva de velocidad", "curvas de velocidad");
        addCount(draft.skipped, joined, "clip con fotogramas clave", "clips con fotogramas clave");
        return draft;
    }

    private static void addCount(List<String> out, int n, String one, String many) {
        if (n > 0) out.add(n + " " + (n == 1 ? one : many));
    }

    private static Map<String, JSONObject> byId(JSONArray list) {
        Map<String, JSONObject> map = new HashMap<>();
        if (list == null) return map;
        for (int i = 0; i < list.length(); i++) {
            JSONObject o = list.optJSONObject(i);
            if (o != null) map.put(o.optString("id"), o);
        }
        return map;
    }

    /** "##_draftpath_placeholder_GUID_##/video/A.mp4" is "video/A.mp4"; a path elsewhere on the computer is just its name. */
    static String relative(String path) {
        if (path == null) return "";
        String p = path.replace('\\', '/');
        int mark = p.indexOf("_##/");
        if (p.startsWith("##_draftpath_placeholder_") && mark >= 0) return p.substring(mark + 4);
        return lastName(p);
    }

    static String lastName(String path) {
        if (path == null) return "";
        String p = path.replace('\\', '/');
        return p.substring(p.lastIndexOf('/') + 1);
    }

    /** A line for each thing a person should know about what came over, for after the import. */
    public String summary() {
        int video = 0, image = 0, sound = 0;
        for (Item i : items) {
            if (i.kind.equals("audio")) sound++;
            else if (i.kind.equals("image")) image++;
            else video++;
        }
        StringBuilder out = new StringBuilder();
        out.append(video).append(video == 1 ? " video" : " videos");
        if (image > 0) out.append(", ").append(image).append(image == 1 ? " foto" : " fotos");
        if (sound > 0) out.append(", ").append(sound).append(sound == 1 ? " audio" : " audios");
        return out.toString();
    }

    // a quick look at a draft on any machine: java CapCutDraft draft_content.json
    public static void main(String[] args) throws Exception {
        String json = new String(java.nio.file.Files.readAllBytes(java.nio.file.Paths.get(args[0])), java.nio.charset.StandardCharsets.UTF_8);
        CapCutDraft d = parse(json);
        System.out.println(d.name + " " + d.width + "x" + d.height + " @" + d.fps + " dur=" + d.durationUs + " -> " + d.summary() + " | sin importar: " + d.skipped);
        for (Item i : d.items) {
            System.out.println(String.format("%-5s row=%d %-48s start=%.3f dur=%.3f src=%.3f+%.3f spd=%.2f vol=%.2f sc=%.2f off=(%.3f,%.3f) rot=%.1f op=%.2f",
                    i.kind, i.row, i.file, i.startUs / 1e6, i.durationUs / 1e6, i.sourceStartUs / 1e6, i.sourceDurationUs / 1e6,
                    i.speed, i.volume, i.scale, i.offsetX, i.offsetY, i.rotation, i.opacity));
        }
    }
}
