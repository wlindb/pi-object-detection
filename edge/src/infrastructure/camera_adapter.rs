#[derive(Debug)]
pub struct CameraAdapter {
    device_index: i32,
}

impl CameraAdapter {
    pub fn new(device_index: i32) -> Self {
        CameraAdapter {
            device_index: device_index,
        }
    }
}
