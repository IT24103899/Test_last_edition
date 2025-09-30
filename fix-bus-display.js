function displayBuses(buses) {
    const busGrid = document.getElementById('busGrid');
    
    if (!buses || buses.length === 0) {
        busGrid.innerHTML = '<div class="loading"><i class="fas fa-bus"></i><p>No buses found. Add your first bus!</p></div>';
        return;
    }
    
    busGrid.innerHTML = buses.map(bus => {
        // Fix null/false values
        const busNumber = (bus.busNumber && bus.busNumber !== 'null' && bus.busNumber !== '') ? bus.busNumber : 
                         (bus.busId && bus.busId !== 'null' && bus.busId !== '') ? bus.busId : 'BUS-' + bus.id;
        
        const model = (bus.model && bus.model !== 'null' && bus.model !== '') ? bus.model : 'Standard Bus';
        
        const capacity = (bus.capacity && bus.capacity > 0 && bus.capacity !== 'null') ? bus.capacity : 40;
        
        const status = (bus.status && bus.status !== 'null' && bus.status !== '') ? bus.status : 'available';
        
        const route = (bus.route && bus.route !== 'null' && bus.route.trim() !== '') ? bus.route : 'Route not assigned';
        
        return `
            <div class="bus-card ${status}">
                <div class="bus-header">
                    <div class="bus-number">${busNumber}</div>
                    <span class="bus-status status-${status}">${status.charAt(0).toUpperCase() + status.slice(1)}</span>
                </div>
                <div class="bus-details">
                    <div class="bus-detail">
                        <i class="fas fa-bus"></i>
                        <strong>${model}</strong>
                    </div>
                    <div class="bus-detail">
                        <i class="fas fa-users"></i>
                        ${capacity} seats
                    </div>
                    <div class="bus-detail">
                        <i class="fas fa-route"></i>
                        ${route}
                    </div>
                    <div class="bus-detail">
                        <i class="fas fa-id-card"></i>
                        ID: ${bus.id || 'N/A'}
                    </div>
                </div>
                <div class="bus-actions">
                    <button class="btn-edit" onclick="editBus(${bus.id})">
                        <i class="fas fa-edit"></i> Edit
                    </button>
                    <button class="btn-delete" onclick="deleteBus(${bus.id})">
                        <i class="fas fa-trash"></i> Delete
                    </button>
                </div>
            </div>
        `;
    }).join('');
}