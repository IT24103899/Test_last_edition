<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <title>Route Optimization Test</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" rel="stylesheet">
    <style>
        body { background: #f8f9fa; padding: 20px; }
        .weather-box { background: white; padding: 20px; border-radius: 10px; margin: 10px 0; box-shadow: 0 2px 10px rgba(0,0,0,0.1); }
        .weather-icon { font-size: 2rem; color: #007bff; }
        .delay-badge { background: #ffc107; color: #000; padding: 5px 10px; border-radius: 15px; font-weight: bold; }
    </style>
</head>
<body>
    <div class="container">
        <h1><i class="fas fa-route"></i> Route Optimization & Weather</h1>
        
        <div class="row">
            <div class="col-md-6">
                <div class="weather-box">
                    <h3>Route Optimization</h3>
                    <form>
                        <div class="mb-3">
                            <label>Start City</label>
                            <select class="form-select">
                                <option>Colombo</option>
                                <option>Kandy</option>
                                <option>Galle</option>
                            </select>
                        </div>
                        <div class="mb-3">
                            <label>Destination</label>
                            <select class="form-select">
                                <option>Colombo</option>
                                <option>Kandy</option>
                                <option>Galle</option>
                            </select>
                        </div>
                        <button type="button" class="btn btn-primary">Find Route</button>
                    </form>
                </div>
            </div>
            
            <div class="col-md-6">
                <div class="weather-box">
                    <h3><i class="fas fa-cloud-sun"></i> Live Weather</h3>
                    
                    <div class="row">
                        <div class="col-6 mb-3">
                            <div class="text-center">
                                <i class="fas fa-cloud-rain weather-icon"></i>
                                <h6>Colombo</h6>
                                <p>Rainy, 28°C</p>
                                <span class="delay-badge">15 min delay</span>
                            </div>
                        </div>
                        <div class="col-6 mb-3">
                            <div class="text-center">
                                <i class="fas fa-smog weather-icon"></i>
                                <h6>Kandy</h6>
                                <p>Foggy, 22°C</p>
                                <span class="delay-badge">20 min delay</span>
                            </div>
                        </div>
                        <div class="col-6 mb-3">
                            <div class="text-center">
                                <i class="fas fa-sun weather-icon"></i>
                                <h6>Galle</h6>
                                <p>Clear, 30°C</p>
                                <span class="delay-badge">0 min delay</span>
                            </div>
                        </div>
                        <div class="col-6 mb-3">
                            <div class="text-center">
                                <i class="fas fa-cloud weather-icon"></i>
                                <h6>Negombo</h6>
                                <p>Cloudy, 29°C</p>
                                <span class="delay-badge">5 min delay</span>
                            </div>
                        </div>
                    </div>
                    
                    <div class="alert alert-warning">
                        <strong>Total Delay:</strong> 40 minutes<br>
                        <strong>Recommendation:</strong> Plan for weather delays
                    </div>
                </div>
            </div>
        </div>
        
        <div class="weather-box mt-4">
            <h3><i class="fas fa-calendar-alt"></i> Schedule Adjustment</h3>
            <form>
                <div class="row">
                    <div class="col-md-6">
                        <label>Route</label>
                        <input type="text" class="form-control" placeholder="e.g., Colombo-Kandy">
                    </div>
                    <div class="col-md-6">
                        <label>Scheduled Time</label>
                        <input type="datetime-local" class="form-control">
                    </div>
                </div>
                <button type="button" class="btn btn-warning mt-3">Check Weather Impact</button>
            </form>
            
            <div class="alert alert-info mt-3">
                <h6>Schedule Information</h6>
                <p><strong>Original:</strong> Submit form to see</p>
                <p><strong>Adjusted:</strong> Submit form to see</p>
                <span class="delay-badge">Weather delays will appear here</span>
            </div>
        </div>
    </div>
</body>
</html>