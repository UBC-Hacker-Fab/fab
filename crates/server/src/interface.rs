use actix_web::{get, post, web, App, HttpResponse, HttpServer, Responder};

use crate::state;
use std::sync::RwLock;

#[get("/")]
async fn hello() -> impl Responder {
    HttpResponse::Ok().body("Hello world!")
}

#[post("/echo")]
async fn echo(req_body: String) -> impl Responder {
    HttpResponse::Ok().body(req_body)
}

pub async fn interface(tools: &RwLock<Vec<RwLock<Option<state::Tool>>>>) -> std::io::Result<()> {
    HttpServer::new(|| {
        App::new()
            .service(hello)
            .service(echo)
    })
    .bind(("127.0.0.1", 8080))?
    .run()
    .await
}
