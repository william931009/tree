import CoreLocation
import MapKit

actor NearbyPlaceService {
    func search(around location: CLLocation) async -> [LifeTouchpoint] {
        var results: [LifeTouchpoint] = []
        for kind in NearbyPlaceKind.allCases {
            let request = MKLocalSearch.Request()
            request.naturalLanguageQuery = kind.searchQuery
            request.region = MKCoordinateRegion(
                center: location.coordinate,
                latitudinalMeters: 4_000,
                longitudinalMeters: 4_000
            )
            guard let response = try? await MKLocalSearch(request: request).start() else { continue }
            results += response.mapItems.prefix(3).map { item in
                guard let placeLocation = item.placemark.location else {
                    return LifeTouchpoint(
                        id: UUID(), name: item.name ?? kind.rawValue, category: kind.rawValue,
                        coordinate: location.coordinate, prompt: kind.prompt,
                        distance: "距離未知", taskTitle: kind.taskTitle
                    )
                }
                let meters = location.distance(from: placeLocation)
                return LifeTouchpoint(
                    id: UUID(),
                    name: item.name ?? kind.rawValue,
                    category: kind.rawValue,
                    coordinate: placeLocation.coordinate,
                    prompt: kind.prompt,
                    distance: distanceLabel(meters),
                    taskTitle: kind.taskTitle
                )
            }
        }
        return deduplicated(results)
    }

    private func distanceLabel(_ meters: CLLocationDistance) -> String {
        if meters < 1_000 { return "距離約 \(Int(meters / 10) * 10) 公尺" }
        return String(format: "距離約 %.1f 公里", meters / 1_000)
    }

    private func deduplicated(_ points: [LifeTouchpoint]) -> [LifeTouchpoint] {
        var names = Set<String>()
        return points.filter { names.insert($0.name).inserted }
    }
}
