use smithay::backend::winit;

fn main() {
    let (backend, mut event_loop) = winit::init::<smithay::backend::renderer::gles::GlesRenderer>()
        .expect("winit backend");
    let mut size = (0, 0);
    let _ = event_loop.dispatch_new_events(|event| {
        use smithay::backend::winit::WinitEvent;
        match event {
            WinitEvent::Resized { size: s, .. } => {
                size = (s.w, s.h);
                println!("resized: {}x{}", s.w, s.h);
            }
            WinitEvent::Redraw => {
                println!("redraw {}x{} (solid background)", size.0, size.1);
            }
            other => println!("event: {:?}", other),
        }
    });
    println!("apexis-compositor 0.1.0 (winit backend ready)");
    let _ = backend;
}