import Foundation

enum APIConfig {
    static let produccion = "https://api-production-665e5e4a.up.railway.app"

    // Para probar contra tu PC, pon aquí http://<IP>:8080/tacocontrol y agrega una excepción ATS
    static let desarrollo = produccion

    #if DEBUG
    static let baseURL = desarrollo
    #else
    static let baseURL = produccion
    #endif
}
