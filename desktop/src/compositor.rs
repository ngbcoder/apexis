use smithay::backend::winit;

fn main() {
    let (mut backend, mut event_loop) = winit::init::<smithay::backend::renderer::gles::GlesRenderer>()
        .expect("winit backend");
    let mut size = (0, 0);
    let mut running = true;
    while running {
        use smithay::backend::winit::WinitEvent;
        match event_loop.dispatch_new_events(|event| {
            match event {
                WinitEvent::Resized { size: s, .. } => {
                    size = (s.w, s.h);
                    println!("resized: {}x{}", s.w, s.h);
                }
                WinitEvent::Input(input) => println!("input: {:?}", input),
                WinitEvent::CloseRequested => {
                    println!("close requested");
                    running = false;
                }
                WinitEvent::Redraw => {
                    let _ = backend.bind();
                    let _ = backend.submit(None);
                    println!("redraw {}x{}", size.0, size.1);
                }
                other => println!("event: {:?}", other),
            }
        }) {
            _ => {}
        }
    }
    println!("apexis-compositor 0.1.0 exiting");
}