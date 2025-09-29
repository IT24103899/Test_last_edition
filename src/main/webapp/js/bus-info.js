document.addEventListener('DOMContentLoaded', () => {
    const busGrid = document.getElementById('busGrid');
    const busModal = document.getElementById('busModal');
    const editModal = document.getElementById('editModal');
    const addBusBtn = document.getElementById('addBusBtn');
    const busForm = document.getElementById('busForm');
    const searchBus = document.getElementById('searchBus');
    const statusFilter = document.getElementById('statusFilter');
    const totalBuses = document.getElementById('totalBuses');
    const availableBuses = document.getElementById('availableBuses');
    const maintenanceBuses = document.getElementById('maintenanceBuses');
    const inactiveBuses = document.getElementById('inactiveBuses');

    // Sample data
    let buses = [
        {
            id: 1,
            busId: 'BUS-101',
            model: 'Volvo B7R',
            capacity: 45,
            status: 'available',
            route: 'Colombo - Kandy',
            lastMaintenance: '2025-06-15',
            nextMaintenance: '2025-09-15'
        },
        {
            id: 2,
            busId: 'BUS-205',
            model: 'Scania K230UB',
            capacity: 40,
            status: 'maintenance',
            route: '',
            lastMaintenance: '2025-07-20',
            nextMaintenance: '2025-10-20'
        },
        {
            id: 3,
            busId: 'BUS-312',
            model: 'Mercedes-Benz Tourismo',
            capacity: 35,
            status: 'available',
            route: 'Colombo - Jaffna',
            lastMaintenance: '2025-05-10',
            nextMaintenance: '2025-08-10'
        }
    ];

    function updateStats() {
        const available = buses.filter(b => b.status === 'available').length;
        const maintenance = buses.filter(b => b.status === 'maintenance').length;
        const inactive = buses.filter(b => b.status === 'inactive').length;

        totalBuses.textContent = buses.length.toString();
        availableBuses.textContent = available.toString();
        maintenanceBuses.textContent = maintenance.toString();
        inactiveBuses.textContent = inactive.toString();
    }

    function renderBuses(filteredBuses = buses) {
        busGrid.innerHTML = '';
        filteredBuses.forEach(bus => {
            const card = document.createElement('div');
            card.className = 'bus-card';
            card.dataset.id = bus.id;

            card.innerHTML = `
        <div class="bus-header">
          <h3>${bus.busId}</h3>
          <span class="status-badge status-${bus.status}">
            ${bus.status.charAt(0).toUpperCase() + bus.status.slice(1)}
          </span>
        </div>
        <div class="bus-body">
          <div class="bus-row">
            <span>Model:</span>
            <strong>${bus.model}</strong>
          </div>
          <div class="bus-row">
            <span>Capacity:</span>
            <strong>${bus.capacity} seats</strong>
          </div>
          ${bus.route ? `
          <div class="bus-row">
            <span>Current Route:</span>
            <strong>${bus.route}</strong>
          </div>
          ` : ''}
          <div class="bus-row">
            <span>Next Maintenance:</span>
            <span>${formatDate(bus.nextMaintenance)}</span>
          </div>
        </div>
      `;

            card.addEventListener('click', () => openBusDetails(bus));
            busGrid.appendChild(card);
        });
    }

    function openBusDetails(bus) {
        const details = document.getElementById('busDetails');
        details.innerHTML = `
      <div class="detail-row">
        <span class="detail-label">Bus ID:</span>
        <span>${bus.busId}</span>
      </div>
      <div class="detail-row">
        <span class="detail-label">Model:</span>
        <span>${bus.model}</span>
      </div>
      <div class="detail-row">
        <span class="detail-label">Capacity:</span>
        <span>${bus.capacity} passengers</span>
      </div>
      <div class="detail-row">
        <span class="detail-label">Status:</span>
        <span class="status-badge status-${bus.status}">
          ${bus.status.charAt(0).toUpperCase() + bus.status.slice(1)}
        </span>
      </div>
      <div class="detail-row">
        <span class="detail-label">Current Route:</span>
        <span>${bus.route || 'Not assigned'}</span>
      </div>
      <div class="detail-row">
        <span class="detail-label">Last Maintenance:</span>
        <span>${formatDate(bus.lastMaintenance)}</span>
      </div>
      <div class="detail-row">
        <span class="detail-label">Next Maintenance:</span>
        <span>${formatDate(bus.nextMaintenance)}</span>
      </div>
    `;

        document.getElementById('editBus').dataset.id = bus.id;
        document.getElementById('updateStatus').dataset.id = bus.id;
        busModal.classList.remove('hidden');
    }

    function formatDate(dateString) {
        return new Date(dateString).toLocaleDateString('en-US', {
            year: 'numeric',
            month: 'short',
            day: 'numeric'
        });
    }

    // === Open Add Modal ===
    addBusBtn.addEventListener('click', () => {
        busForm.reset();
        document.getElementById('editModalTitle').textContent = 'Add New Bus';
        delete busForm.dataset.editId;
        editModal.classList.remove('hidden');
    });

    // === Close Edit Modal (Cancel Button) ===
    document.querySelector('.cancel-edit')?.addEventListener('click', () => {
        editModal.classList.add('hidden');
    });

    // === Close Edit Modal (× Button) ===
    document.querySelector('#editModal .close-btn')?.addEventListener('click', () => {
        editModal.classList.add('hidden');
    });

    // === Close Details Modal (× Button) ===
    document.querySelector('#busModal .close-btn')?.addEventListener('click', () => {
        busModal.classList.add('hidden');
    });

    // === Close Modals when clicking outside ===
    window.addEventListener('click', (e) => {
        if (e.target === editModal) editModal.classList.add('hidden');
        if (e.target === busModal) busModal.classList.add('hidden');
    });

    // === Search & Filter ===
    function filterBuses() {
        const searchTerm = searchBus.value.toLowerCase();
        const statusValue = statusFilter.value;

        const filtered = buses.filter(bus => {
            const matchesSearch =
                bus.busId.toLowerCase().includes(searchTerm) ||
                bus.model.toLowerCase().includes(searchTerm) ||
                (bus.route && bus.route.toLowerCase().includes(searchTerm));

            const matchesStatus = statusValue ? bus.status === statusValue : true;

            return matchesSearch && matchesStatus;
        });

        renderBuses(filtered);
    }

    searchBus.addEventListener('input', filterBuses);
    statusFilter.addEventListener('change', filterBuses);

    // === Form Submission (Add/Edit Bus) ===
    busForm.addEventListener('submit', (e) => {
        e.preventDefault();

        const data = {
            busId: document.getElementById('busId').value,
            model: document.getElementById('model').value,
            capacity: parseInt(document.getElementById('capacity').value),
            status: document.getElementById('busStatus').value,
            route: document.getElementById('route').value,
            lastMaintenance: document.getElementById('lastMaintenance').value,
            nextMaintenance: document.getElementById('nextMaintenance').value
        };

        if (busForm.dataset.editId) {
            const id = parseInt(busForm.dataset.editId);
            const index = buses.findIndex(b => b.id === id);
            if (index !== -1) {
                buses[index] = { ...buses[index], ...data };
            }
        } else {
            const newId = Math.max(0, ...buses.map(b => b.id)) + 1;
            buses.push({ id: newId, ...data });
        }

        editModal.classList.add('hidden');
        busForm.reset();
        filterBuses();
        updateStats();
    });

    // === Initialize ===
    renderBuses();
    updateStats();
});