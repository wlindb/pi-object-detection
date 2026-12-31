mod config;
pub mod infrastructure;

use crate::infrastructure::camera_adapter::CameraAdapter;
fn main() -> Result<(), Box<dyn std::error::Error>> {
    let config = config::get_configuration()?;

    println!("index {}", config.camera.index);
    let camera_adapter = CameraAdapter::new(config.camera.index)?;

    println!("+++++++++++++++++++++++ CAMERA CREATED +++++++++++++++++++++++");

    Ok(())
}
