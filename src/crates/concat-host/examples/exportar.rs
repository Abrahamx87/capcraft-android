//! Exporta un proyecto guardado, como lo hace la app, para medir el archivo sin teléfono (pruebas/exportar_motor.py).
//! Uso: cargo run -p concat-host --example exportar -- <carpeta del proyecto> <salida.mp4> <ancho> <alto> <cuadros por segundo>

use std::path::Path;
use std::sync::atomic::AtomicBool;

use concat_host::dirs::AppDirs;
use concat_host::export::{self, ExportSpec};
use concat_host::session::Session;
use concat_host::titles::Titles;
use concat_media::{ColorRange, RateMode, VideoCodec};
use concat_project::DocumentSettings;

fn main() -> Result<(), String> {
    let args: Vec<String> = std::env::args().skip(1).collect();
    let [project, output, width, height, fps] = args.as_slice() else {
        return Err("faltan datos: proyecto salida ancho alto cuadros".to_owned());
    };
    let number = |text: &String| {
        text.parse::<u32>()
            .map_err(|error| format!("{text}: {error}"))
    };
    let (width, height, fps) = (number(width)?, number(height)?, number(fps)?);

    // solo se usan si el proyecto no trae los suyos
    let settings = DocumentSettings {
        name: "Prueba".to_owned(),
        canvas: [0, 0, 0, 255],
        width,
        height,
        rate_num: i64::from(fps),
        rate_den: 1,
    };
    let session = Session::open(project, settings)?;
    // las mismas opciones que `MobileSession::export_request`, con x264 en lugar del chip del teléfono
    let spec = ExportSpec {
        output: output.clone(),
        crf: 20,
        preset: "veryfast".to_owned(),
        codec: VideoCodec::H264,
        ten_bit: false,
        rate_mode: RateMode::Cbr,
        bitrate_kbps: (f64::from(width) * f64::from(height) * 0.2 * f64::from(fps) / 1000.0) as u32,
        color_range: ColorRange::default(),
        hdr: false,
    };
    let titles = Titles::new(&AppDirs::under(&Path::new(project).join("cache")));
    let titles = titles.clips(session.project(), width, height);
    let mut request = export::request(
        &session,
        &spec,
        titles.into_iter().map(|title| title.clip).collect(),
    );
    (request.width, request.height) = (width, height);
    (request.rate_num, request.rate_den) = (i64::from(fps), 1);
    export::run(&request, &AtomicBool::new(false), |_| {}).map(|_| ())
}
