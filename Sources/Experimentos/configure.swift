import Leaf
import Vapor

/// configures your application
func configure(_ app: Application) async throws {
    // uncomment to serve files from /Public folder
    // app.middleware.use(FileMiddleware(publicDirectory: app.directory.publicDirectory))

    app.views.use(.leaf)

    // Platforms like Railway tell the app which port to listen on through the PORT
    // environment variable. Locally it is not set, so Vapor keeps its default (8080).
    if let port = Environment.get("PORT").flatMap(Int.init) {
        app.http.server.configuration.port = port
    }

    // register routes
    try routes(app)
}
