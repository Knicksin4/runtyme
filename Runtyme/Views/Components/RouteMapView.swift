import SwiftUI
import MapKit

struct RouteMapView: UIViewRepresentable {
    let routePoints: [RoutePoint]
    var showsUserLocation: Bool = false

    func makeUIView(context: Context) -> MKMapView {
        let mapView = MKMapView()
        mapView.showsUserLocation = showsUserLocation
        mapView.isZoomEnabled = true
        mapView.isScrollEnabled = true
        mapView.delegate = context.coordinator
        mapView.overrideUserInterfaceStyle = .dark
        return mapView
    }

    func updateUIView(_ mapView: MKMapView, context: Context) {
        mapView.removeOverlays(mapView.overlays)
        mapView.removeAnnotations(mapView.annotations)

        guard routePoints.count > 1 else {
            if let single = routePoints.first {
                let region = MKCoordinateRegion(
                    center: single.coordinate,
                    latitudinalMeters: 500,
                    longitudinalMeters: 500
                )
                mapView.setRegion(region, animated: false)
            }
            return
        }

        let coords = routePoints.map { $0.coordinate }
        let polyline = MKPolyline(coordinates: coords, count: coords.count)
        mapView.addOverlay(polyline)

        // Start and end pins
        let startPin = MKPointAnnotation()
        startPin.coordinate = coords.first!
        startPin.title = "Start"

        let endPin = MKPointAnnotation()
        endPin.coordinate = coords.last!
        endPin.title = "Finish"
        mapView.addAnnotations([startPin, endPin])

        let region = regionFor(coords: coords)
        mapView.setRegion(region, animated: false)
    }

    func makeCoordinator() -> Coordinator { Coordinator() }

    private func regionFor(coords: [CLLocationCoordinate2D]) -> MKCoordinateRegion {
        let lats = coords.map { $0.latitude }
        let lons = coords.map { $0.longitude }
        let minLat = lats.min()!, maxLat = lats.max()!
        let minLon = lons.min()!, maxLon = lons.max()!
        let center = CLLocationCoordinate2D(
            latitude: (minLat + maxLat) / 2,
            longitude: (minLon + maxLon) / 2
        )
        let span = MKCoordinateSpan(
            latitudeDelta: (maxLat - minLat) * 1.4 + 0.002,
            longitudeDelta: (maxLon - minLon) * 1.4 + 0.002
        )
        return MKCoordinateRegion(center: center, span: span)
    }

    class Coordinator: NSObject, MKMapViewDelegate {
        func mapView(_ mapView: MKMapView, rendererFor overlay: MKOverlay) -> MKOverlayRenderer {
            if let polyline = overlay as? MKPolyline {
                let renderer = MKPolylineRenderer(polyline: polyline)
                renderer.strokeColor = UIColor.systemGreen
                renderer.lineWidth = 4
                renderer.lineCap = .round
                renderer.lineJoin = .round
                return renderer
            }
            return MKOverlayRenderer(overlay: overlay)
        }

        func mapView(_ mapView: MKMapView, viewFor annotation: MKAnnotation) -> MKAnnotationView? {
            guard !annotation.isKind(of: MKUserLocation.self) else { return nil }
            let view = MKMarkerAnnotationView(annotation: annotation, reuseIdentifier: "pin")
            view.markerTintColor = annotation.title == "Start" ? .systemGreen : .systemRed
            view.glyphImage = annotation.title == "Start" ? UIImage(systemName: "play.fill") : UIImage(systemName: "flag.fill")
            return view
        }
    }
}
