mod config;
fn main() -> Result<(), Box<dyn std::error::Error>> {
    let config = config::get_configuration()?;

    println!("index {}", config.camera.index);

    Ok(())
}
