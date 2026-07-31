import SwiftUI
import MapKit

struct SOSView: View {

    @State private var position: MapCameraPosition = .region(
        MKCoordinateRegion(
            center: CLLocationCoordinate2D(
                latitude: 48.2082,
                longitude: 16.3738
            ),
            span: MKCoordinateSpan(
                latitudeDelta: 0.01,
                longitudeDelta: 0.01
            )
        )
    )

    var body: some View {

        NavigationView {

            VStack(spacing: 0) {

                Map(position: $position) {
                    UserAnnotation()
                }
                .ignoresSafeArea(edges: .top)

                VStack(spacing: 12) {
                    Button {
                        findPharmacy()
                    } label: {
                        Label("Find Nearby Pharmacy", systemImage: "cross.fill")
                            .frame(maxWidth: .infinity)
                            .padding()
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(LunaTheme.accent)
                }
                .padding()
                .background(LunaTheme.background)
            }
            .navigationTitle("SOS")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    func findPharmacy() {
        print("Searching pharmacies...")
    }
}
