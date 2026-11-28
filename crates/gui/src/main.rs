mod gui;

#[cfg(not(target_arch = "wasm32"))]
fn main() -> eframe::Result {
    let native_options = eframe::NativeOptions::default();

    eframe::run_native(
        "Hackerfab Control Panel",
        native_options,
        Box::new(|cc| Ok(Box::new(gui::Gui::new(cc)))),
    )
}
