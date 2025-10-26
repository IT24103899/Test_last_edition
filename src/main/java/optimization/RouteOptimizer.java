package optimization;

import java.util.*;

public class RouteOptimizer {
    
    private Map<String, Map<String, Integer>> distanceMatrix;
    private Map<String, Map<String, Integer>> trafficMatrix;
    
    public RouteOptimizer() {
        initializeMatrices();
    }
    
    private void initializeMatrices() {
        // Sri Lankan cities distance matrix (km)
        distanceMatrix = new HashMap<>();
        
        Map<String, Integer> colombo = new HashMap<>();
        colombo.put("Kandy", 115);
        colombo.put("Galle", 119);
        colombo.put("Negombo", 37);
        colombo.put("Matara", 160);
        distanceMatrix.put("Colombo", colombo);
        
        Map<String, Integer> kandy = new HashMap<>();
        kandy.put("Colombo", 115);
        kandy.put("Galle", 145);
        kandy.put("Negombo", 152);
        kandy.put("Matara", 186);
        distanceMatrix.put("Kandy", kandy);
        
        Map<String, Integer> galle = new HashMap<>();
        galle.put("Colombo", 119);
        galle.put("Matara", 41);
        galle.put("Kandy", 145);
        distanceMatrix.put("Galle", galle);
        
        Map<String, Integer> negombo = new HashMap<>();
        negombo.put("Colombo", 37);
        negombo.put("Kandy", 152);
        negombo.put("Galle", 156);
        negombo.put("Matara", 197);
        distanceMatrix.put("Negombo", negombo);
        
        Map<String, Integer> matara = new HashMap<>();
        matara.put("Galle", 41);
        matara.put("Colombo", 160);
        matara.put("Kandy", 186);
        matara.put("Negombo", 197);
        distanceMatrix.put("Matara", matara);
        
        // Traffic factor matrix (adjusted distances with traffic)
        trafficMatrix = new HashMap<>();
        Map<String, Integer> colomboTraffic = new HashMap<>();
        colomboTraffic.put("Kandy", 130); // Heavy traffic route
        colomboTraffic.put("Galle", 140);
        colomboTraffic.put("Negombo", 45);
        colomboTraffic.put("Matara", 175);
        trafficMatrix.put("Colombo", colomboTraffic);
        
        Map<String, Integer> kandyTraffic = new HashMap<>();
        kandyTraffic.put("Colombo", 130);
        kandyTraffic.put("Galle", 160);
        trafficMatrix.put("Kandy", kandyTraffic);
        
        Map<String, Integer> galleTraffic = new HashMap<>();
        galleTraffic.put("Colombo", 140);
        galleTraffic.put("Kandy", 160);
        trafficMatrix.put("Galle", galleTraffic);
    }
    
    public OptimizedRoute findOptimalRoute(String start, String destination) {
        // Simple direct route calculation for now
        List<String> path = new ArrayList<>();
        int totalDistance = 0;
        
        // Check if direct route exists
        if (distanceMatrix.containsKey(start) && distanceMatrix.get(start).containsKey(destination)) {
            path.add(start);
            path.add(destination);
            totalDistance = distanceMatrix.get(start).get(destination);
            
            // Apply traffic factor if exists
            if (trafficMatrix.containsKey(start) && trafficMatrix.get(start).containsKey(destination)) {
                totalDistance = trafficMatrix.get(start).get(destination);
            }
        } else {
            // No direct route, return empty path
            path.add(start);
            path.add(destination);
            totalDistance = 200; // Default distance
        }
        
        return new OptimizedRoute(path, totalDistance, calculateEstimatedTime(totalDistance));
    }
    
    private int calculateEstimatedTime(int distance) {
        return (int) (distance / 50.0 * 60); // Assuming 50 km/h average speed, return minutes
    }
    
    public static class OptimizedRoute {
        private List<String> path;
        private int totalDistance;
        private int estimatedTime;
        
        public OptimizedRoute(List<String> path, int totalDistance, int estimatedTime) {
            this.path = path;
            this.totalDistance = totalDistance;
            this.estimatedTime = estimatedTime;
        }
        
        public List<String> getPath() { return path; }
        public int getTotalDistance() { return totalDistance; }
        public int getEstimatedTime() { return estimatedTime; }
    }
}