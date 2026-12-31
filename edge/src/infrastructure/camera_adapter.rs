use opencv::videoio::{CAP_ANY, VideoCapture, VideoCaptureTraitConst};
use std::{error::Error, fmt::Display};

// TODO: Move to domain
#[derive(Debug)]
pub enum CameraError {
    OpenCamera(opencv::Error),
    Unavailable(i32),
}

impl Error for CameraError {}

impl Display for CameraError {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        match self {
            CameraError::OpenCamera(error) => write!(f, "failed to open camera: {error}"),
            CameraError::Unavailable(index) => write!(f, "failed to open camera on: {index}"),
        }
    }
}

#[derive(Debug)]
pub struct CameraAdapter {
    camera: VideoCapture,
}

impl CameraAdapter {
    pub fn new(device_index: i32) -> Result<Self, CameraError> {
        let camera = VideoCapture::new(device_index, CAP_ANY).map_err(CameraError::OpenCamera)?;
        let is_open = camera.is_opened().map_err(CameraError::OpenCamera)?;

        if !is_open {
            return Err(CameraError::Unavailable(device_index));
        }

        Ok(CameraAdapter { camera })
    }
}
