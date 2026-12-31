//! Exynos en el navegador: el mismo motor que la app de Android, compilado a WebAssembly.
//!
//! La página guarda y edita el documento (`concat.json`) como JSON; aquí se usa el motor para lo que
//! tiene que verse idéntico al celular: comprobar que la app lo abre, dibujar cada título con
//! concat-text y calcular dónde está y cómo se ve un clip en un instante (sus keyframes).

use concat_project::model::{Clip, KeyProperty, TextAlign, TextStyle};
use concat_text::{Align, Fonts, TitleRun, TitleStyle};
use wasm_bindgen::prelude::*;

/// Un título dibujado: el lienzo del motor (puede ser mayor que el cuadro) recortado a su tinta.
/// `crop_*` dice dónde está el recorte dentro del lienzo; el lienzo va centrado en el cuadro.
#[wasm_bindgen]
pub struct Title {
    width: u32,
    height: u32,
    overscan: f64,
    crop_x: u32,
    crop_y: u32,
    crop_w: u32,
    crop_h: u32,
    rgba: Vec<u8>,
}

#[wasm_bindgen]
impl Title {
    #[wasm_bindgen(getter)]
    pub fn width(&self) -> u32 {
        self.width
    }
    #[wasm_bindgen(getter)]
    pub fn height(&self) -> u32 {
        self.height
    }
    #[wasm_bindgen(getter)]
    pub fn overscan(&self) -> f64 {
        self.overscan
    }
    #[wasm_bindgen(getter)]
    pub fn crop_x(&self) -> u32 {
        self.crop_x
    }
    #[wasm_bindgen(getter)]
    pub fn crop_y(&self) -> u32 {
        self.crop_y
    }
    #[wasm_bindgen(getter)]
    pub fn crop_w(&self) -> u32 {
        self.crop_w
    }
    #[wasm_bindgen(getter)]
    pub fn crop_h(&self) -> u32 {
        self.crop_h
    }
    /// Los píxeles del recorte (crop_w x crop_h, RGBA con alfa directo); se copian a un ImageData.
    pub fn rgba(&self) -> Vec<u8> {
        self.rgba.clone()
    }
}

#[wasm_bindgen]
pub struct Engine {
    fonts: Fonts,
}

#[wasm_bindgen]
impl Engine {
    /// Carga las fuentes que trae Exynos (las mismas del celular).
    #[wasm_bindgen(constructor)]
    pub fn new() -> Engine {
        Engine { fonts: Fonts::new() }
    }

    /// Suma una fuente del proyecto (carpeta fonts/). Devuelve las familias que trae.
    pub fn add_font(&mut self, bytes: &[u8]) -> Vec<String> {
        let before = self.fonts.families();
        self.fonts.add_data(bytes.to_vec());
        self.fonts.families().into_iter().filter(|f| !before.contains(f)).collect()
    }

    /// Todas las familias disponibles, para el selector de fuentes.
    pub fn families(&self) -> Vec<String> {
        self.fonts.families()
    }

    /// Dibuja el texto de un clip (`clip.text` del documento, como JSON) en un cuadro de
    /// `width` x `height`, exactamente como lo dibuja la app.
    pub fn render_title(&self, text_json: &str, width: u32, height: u32) -> Result<Title, JsError> {
        let style: TextStyle = serde_json::from_str(text_json).map_err(|e| JsError::new(&format!("texto: {e}")))?;
        let frame = concat_text::render_frame(&self.fonts, &title_style(&style), width, height)
            .map_err(|e| JsError::new(&format!("{e:?}")))?;
        let (w, h) = (frame.width as usize, frame.height as usize);
        let (mut x0, mut y0, mut x1, mut y1) = (w, h, 0usize, 0usize);
        for y in 0..h {
            let row = &frame.rgba[y * w * 4..(y + 1) * w * 4];
            for x in 0..w {
                if row[x * 4 + 3] != 0 {
                    x0 = x0.min(x);
                    x1 = x1.max(x + 1);
                    y0 = y0.min(y);
                    y1 = y1.max(y + 1);
                }
            }
        }
        if x1 <= x0 || y1 <= y0 {
            (x0, y0, x1, y1) = (0, 0, 1, 1);
        }
        let mut rgba = Vec::with_capacity((x1 - x0) * (y1 - y0) * 4);
        for y in y0..y1 {
            rgba.extend_from_slice(&frame.rgba[(y * w + x0) * 4..(y * w + x1) * 4]);
        }
        Ok(Title {
            width: frame.width,
            height: frame.height,
            overscan: frame.overscan,
            crop_x: x0 as u32,
            crop_y: y0 as u32,
            crop_w: (x1 - x0) as u32,
            crop_h: (y1 - y0) as u32,
            rgba,
        })
    }
}

impl Default for Engine {
    fn default() -> Self {
        Engine::new()
    }
}

/// Dónde está un clip en `at` (fracción 0..1 de su duración): `[escala, offsetX, offsetY, rotación,
/// opacidad]`, con sus keyframes, la misma cuenta que hace el motor.
#[wasm_bindgen]
pub fn clip_state(clip_json: &str, at: f64) -> Result<Vec<f64>, JsError> {
    let clip: Clip = serde_json::from_str(clip_json).map_err(|e| JsError::new(&format!("clip: {e}")))?;
    Ok([KeyProperty::Scale, KeyProperty::OffsetX, KeyProperty::OffsetY, KeyProperty::Rotation, KeyProperty::Opacity]
        .iter()
        .map(|p| clip.value_at(*p, at))
        .collect())
}

/// Comprueba que la app de Android abriría este documento. Devuelve "" si sí, o el motivo si no.
#[wasm_bindgen]
pub fn check_document(json: &str) -> String {
    let value: serde_json::Value = match serde_json::from_str(json) {
        Ok(v) => v,
        Err(e) => return format!("no es JSON válido: {e}"),
    };
    match concat_project::doc::from_document(&value) {
        Some(_) => String::new(),
        None => "la app no reconoce este proyecto".to_owned(),
    }
}

/// El estilo del documento en términos del pintor; copia de `title_style` de concat-host
/// (concat-host no compila para web), campo por campo.
fn title_style(style: &TextStyle) -> TitleStyle {
    let (content, runs) = style.display();
    TitleStyle {
        content,
        font_family: style.font_family.clone(),
        font_size: style.font_size,
        font_weight: style.font_weight,
        italic: style.italic,
        underline: style.underline,
        strikethrough: style.strikethrough,
        color: style.color.clone(),
        align: match style.align {
            TextAlign::Left => Align::Left,
            TextAlign::Center => Align::Center,
            TextAlign::Right => Align::Right,
        },
        stroke_width: style.stroke_width,
        stroke_color: style.stroke_color.clone(),
        shadow: style.shadow && !style.window,
        background: style.background.clone(),
        background_radius: style.background_radius,
        background_padding_x: style.background_padding_x,
        background_padding_y: style.background_padding_y,
        line_height: style.line_height,
        max_width: style.max_width,
        room: 0.0,
        max_height: style.max_height,
        tracking: style.tracking,
        word_spacing: style.word_spacing,
        vertical: style.vertical,
        background_shape: concat_text::PlateShape::from_name(&style.background_shape),
        background_outline: style.background_outline.clone(),
        gradient: style.gradient.clone(),
        window: style.window.then(|| concat_text::WindowLook {
            dim: style.window_dim,
            tint: style.window_tint.clone(),
            invert: style.window_invert,
            soften: style.window_soften,
        }),
        runs: runs
            .into_iter()
            .map(|run| TitleRun {
                start: run.start,
                end: run.end,
                color: run.style.color,
                font_weight: run.style.font_weight,
                italic: run.style.italic,
                underline: run.style.underline,
                strikethrough: run.style.strikethrough,
                font_scale: run.style.font_scale,
                stroke_color: run.style.stroke_color,
            })
            .collect(),
    }
}
