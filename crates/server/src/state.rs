use std::num::NonZeroU64;
use tokio::sync::{mpsc, oneshot};
use communication::tool_messages::*;

// everything the user can see, as well as anything we're remembering on behalf of the device
pub struct TubeFurnace {
    pub desired_temp_k: f64,
    pub current_temp_k: f64,
}

impl TubeFurnace {
    pub fn new(desired_temp_k: f64, current_temp_k: f64) -> Self {
	TubeFurnace {
	    desired_temp_k,
	    current_temp_k,
	}
    }
}

pub struct Tool {
    operated_by: Option<NonZeroU64>,
    controller: ToolController
}

impl Tool {
    fn controller(&self, operator: NonZeroU64) -> Option<&ToolController> {
	if Some(operator) == self.operated_by {
	    Some(&self.controller)
	} else {
	    None
	}
    }
}

impl From<ToolController> for Tool {
    fn from(controller: ToolController) -> Tool {
	Tool {
	    operated_by: None,
	    controller,
	}
    }
}

pub enum ToolController {
    TubeFurnace(mpsc::Sender<(TubeFurnaceReq, oneshot::Sender<TubeFurnaceResp>)>),
}

impl Tool {
    pub fn name(&self) -> &str {
	match self.controller {
	    ToolController::TubeFurnace(_) => "Tube furnace",
	}
    }
}
