import Foundation
import CoreLocation
import UIKit

final class DeliveryTrackingViewModel: BaseViewModel {
    
    private(set) var activeDeliveries: [DeliveryOrderModel] = []
    private(set) var selectedDelivery: DeliveryOrderModel?
    private var simulationTimer: Timer?
    private var simulatedProgress: Double = 0.0
    
    var onDeliveriesUpdated: (() -> Void)?
    var onSelectedDeliveryLocationUpdated: ((CLLocationCoordinate2D, Double, Int) -> Void)? // Coordinate, Bearing, ETA
    var onGateApproved: ((String) -> Void)?
    
    deinit {
        simulationTimer?.invalidate()
    }
    
    func fetchActiveDeliveries() {
        guard let user = SessionManager.shared.currentUser,
              let society = SessionManager.shared.currentSociety else {
            loadMockDeliveries()
            return
        }
        
        setState(.loading)
        
        let endpoint = AppAPIEndpoint.getLiveDeliveries(societyId: society.societyId, unitId: society.unitId)
        NetworkManager.shared.request(endpoint: endpoint, responseType: ActiveDeliveriesResponse.self) { [weak self] result in
            guard let self = self else { return }
            
            switch result {
            case .success(let response):
                if let list = response.deliveries, !list.isEmpty {
                    self.activeDeliveries = list
                    self.selectedDelivery = list.first
                    self.setState(.success)
                    self.onDeliveriesUpdated?()
                    self.startLiveTrackingSimulation()
                } else {
                    self.loadMockDeliveries()
                }
            case .failure:
                self.loadMockDeliveries()
            }
        }
    }
    
    private func loadMockDeliveries() {
        let societyGate = LatLngCoordinate(latitude: 23.0225, longitude: 72.5714)
        let residentTower = LatLngCoordinate(latitude: 23.0232, longitude: 72.5728)
        let swiggyDriverStart = LatLngCoordinate(latitude: 23.0160, longitude: 72.5620)
        let uberDriverStart = LatLngCoordinate(latitude: 23.0185, longitude: 72.5800)
        let blinkitDriverStart = LatLngCoordinate(latitude: 23.0270, longitude: 72.5680)
        
        let sample1 = DeliveryOrderModel(
            orderId: "SWG-88219",
            partnerType: .swiggy,
            orderDescription: "Paneer Biryani & Garlic Naan (Biryani By Kilo)",
            driverName: "Rahul Sharma",
            driverPhone: "+919876543210",
            driverRating: 4.85,
            vehicleNumber: "GJ01-AB-4521",
            etaMinutes: 8,
            gateOTP: "5824",
            gateStatus: .onTheWay,
            driverCurrentLocation: swiggyDriverStart,
            societyGateLocation: societyGate,
            destinationTowerLocation: residentTower,
            routePolylineCoordinates: [
                swiggyDriverStart,
                LatLngCoordinate(latitude: 23.0180, longitude: 72.5650),
                LatLngCoordinate(latitude: 23.0205, longitude: 72.5685),
                societyGate,
                residentTower
            ]
        )
        
        let sample2 = DeliveryOrderModel(
            orderId: "UBR-90124",
            partnerType: .uber,
            orderDescription: "Uber Premier (Airport Pickup Drop)",
            driverName: "Vikram Singh",
            driverPhone: "+919811223344",
            driverRating: 4.92,
            vehicleNumber: "GJ01-CZ-8877 (White Dzire)",
            etaMinutes: 14,
            gateOTP: "9312",
            gateStatus: .onTheWay,
            driverCurrentLocation: uberDriverStart,
            societyGateLocation: societyGate,
            destinationTowerLocation: residentTower,
            routePolylineCoordinates: [
                uberDriverStart,
                LatLngCoordinate(latitude: 23.0200, longitude: 72.5760),
                societyGate,
                residentTower
            ]
        )
        
        let sample3 = DeliveryOrderModel(
            orderId: "BLK-44120",
            partnerType: .blinkit,
            orderDescription: "Fresh Milk, Bread & Organic Eggs",
            driverName: "Amit Verma",
            driverPhone: "+919712345678",
            driverRating: 4.78,
            vehicleNumber: "GJ01-EE-1290",
            etaMinutes: 4,
            gateOTP: "4190",
            gateStatus: .reachedMainGate,
            driverCurrentLocation: societyGate,
            societyGateLocation: societyGate,
            destinationTowerLocation: residentTower,
            routePolylineCoordinates: [
                blinkitDriverStart,
                societyGate,
                residentTower
            ]
        )
        
        self.activeDeliveries = [sample1, sample2, sample3]
        self.selectedDelivery = sample1
        self.setState(.success)
        self.onDeliveriesUpdated?()
        self.startLiveTrackingSimulation()
    }
    
    func selectDelivery(at index: Int) {
        guard index < activeDeliveries.count else { return }
        selectedDelivery = activeDeliveries[index]
        simulatedProgress = 0.0
        onDeliveriesUpdated?()
    }
    
    // MARK: - Gate Pass Direct Approval
    func approveGatePass(for deliveryId: String) {
        setState(.loading)
        let endpoint = AppAPIEndpoint.updateDeliveryGateStatus(deliveryId: deliveryId, status: "gate_approved", otp: selectedDelivery?.gateOTP)
        
        NetworkManager.shared.request(endpoint: endpoint, responseType: BaseApiResponse<EmptyData>.self) { [weak self] result in
            guard let self = self else { return }
            
            // Mark approved locally
            if let index = self.activeDeliveries.firstIndex(where: { $0.orderId == deliveryId }) {
                self.activeDeliveries[index].gateStatus = .gateApproved
                if self.selectedDelivery?.orderId == deliveryId {
                    self.selectedDelivery?.gateStatus = .gateApproved
                }
            }
            self.setState(.success)
            self.onGateApproved?(deliveryId)
            self.onDeliveriesUpdated?()
        }
    }
    
    // MARK: - Real-time Smooth Interpolation Simulation
    private func startLiveTrackingSimulation() {
        simulationTimer?.invalidate()
        simulationTimer = Timer.scheduledTimer(withTimeInterval: 2.5, repeats: true) { [weak self] _ in
            guard let self = self, let delivery = self.selectedDelivery else { return }
            
            let start = delivery.driverCurrentLocation
            let gate = delivery.societyGateLocation
            
            self.simulatedProgress += 0.05
            if self.simulatedProgress > 1.0 {
                self.simulatedProgress = 1.0
            }
            
            let currentLat = start.latitude + (gate.latitude - start.latitude) * self.simulatedProgress
            let currentLng = start.longitude + (gate.longitude - start.longitude) * self.simulatedProgress
            let coord = CLLocationCoordinate2D(latitude: currentLat, longitude: currentLng)
            
            let remainingMinutes = max(1, Int(Double(delivery.etaMinutes) * (1.0 - self.simulatedProgress)))
            let bearing = self.calculateBearing(from: start.clLocationCoordinate2D, to: gate.clLocationCoordinate2D)
            
            self.onSelectedDeliveryLocationUpdated?(coord, bearing, remainingMinutes)
        }
    }
    
    private func calculateBearing(from start: CLLocationCoordinate2D, to end: CLLocationCoordinate2D) -> Double {
        let lat1 = start.latitude * .pi / 180
        let lon1 = start.longitude * .pi / 180
        let lat2 = end.latitude * .pi / 180
        let lon2 = end.longitude * .pi / 180
        
        let dLon = lon2 - lon1
        let y = sin(dLon) * cos(lat2)
        let x = cos(lat1) * sin(lat2) - sin(lat1) * cos(lat2) * cos(dLon)
        let radiansBearing = atan2(y, x)
        
        return radiansBearing * 180 / .pi
    }
    
    func callDriver(phone: String) {
        let cleaned = phone.components(separatedBy: CharacterSet.decimalDigits.inverted).joined()
        if let url = URL(string: "tel://\(cleaned)"), UIApplication.shared.canOpenURL(url) {
            UIApplication.shared.open(url)
        }
    }
}
