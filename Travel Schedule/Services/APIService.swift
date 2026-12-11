import Foundation
import OpenAPIRuntime
import OpenAPIURLSession

class APIService {
    let client: Client
    let apikey: String
    
    init(client: Client, apikey: String) {
        self.client = client
        self.apikey = apikey
    }
}
