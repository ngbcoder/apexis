use smithay::backend::winit;

fn main() {
    let (backend, mut event_loop) = winit::init::<smithay::backend::renderer::gles::GlesRenderer>()
        .expect("winit backend");
    // Handle resize events
    let _ = event_loop.dispatch_new_events(|event| {
        println!("event: {:?}", event);
    });
    println!("apexis-compositor 0.1.0 (winit backend ready, resize handling stub)");
    let _ = backend;
}

