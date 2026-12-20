use std::{error::Error, fmt};
pub struct Config {
    pub camera: CameraConfig,
}

#[derive(Debug)]
pub enum ConfigError {
    EnvVariable(String, std::env::VarError),
    CameraSource(String),
    CameraIndex(std::num::ParseIntError),
}

impl fmt::Display for ConfigError {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        match self {
            ConfigError::EnvVariable(key, error) => {
                write!(f, "failed to read environment variable {key}: {error}")
            }
            ConfigError::CameraIndex(e) => {
                write!(f, "invalid camera index: {e}")
            }
            ConfigError::CameraSource(source) => {
                write!(f, "invalid camera source: {source}")
            }
        }
    }
}

impl Error for ConfigError {}

pub struct CameraConfig {
    pub index: i32,
}

pub fn get_configuration() -> Result<Config, ConfigError> {
    const CAMERA_SOURCE_KEY: &str = "WC_SOURCE";

    let source = std::env::var(CAMERA_SOURCE_KEY)
        .map_err(|error| ConfigError::EnvVariable(CAMERA_SOURCE_KEY.to_owned(), error))?;

    let index = source
        .strip_prefix("/dev/video")
        .ok_or_else(|| ConfigError::CameraSource(source.clone()))?
        .parse::<i32>()
        .map_err(ConfigError::CameraIndex)?;

    Ok(Config {
        camera: CameraConfig { index },
    })
}
