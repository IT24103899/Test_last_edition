document.addEventListener('DOMContentLoaded', () => {
    const addScheduleBtn = document.getElementById('addScheduleBtn');
    const modal = document.getElementById('scheduleModal');
    const cancelModal = document.getElementById('cancelModal');
    const form = document.getElementById('scheduleForm');
    const tableBody = document.querySelector('#scheduleTable tbody');
    const modalTitle = document.getElementById('modalTitle');

    // Sample data
    let schedules = [
        {
            id: 1,
            route: 'Colombo - Kandy',
            departureDate: '2025-08-15',
            departureTime: '08:00',
            arrivalTime: '11:30',
            busId: 'BUS-101',
            frequency: 'Daily'
        }
    ];

    function renderSchedules() {
        tableBody.innerHTML = '';
        schedules.forEach(schedule => {
            const row = document.createElement('tr');
            row.innerHTML = `
        <td>${schedule.route}</td>
        <td>${schedule.departureDate} ${schedule.departureTime}</td>
        <td>${schedule.arrivalTime}</td>
        <td>${schedule.busId}</td>
        <td><span class="badge">${schedule.frequency}</span></td>
        <td>
          <button class="btn-edit" data-id="${schedule.id}"><i class="fas fa-edit"></i></button>
          <button class="btn-delete" data-id="${schedule.id}"><i class="fas fa-trash"></i></button>
        </td>
      `;
            tableBody.appendChild(row);
        });
        attachButtonListeners();
    }

    function attachButtonListeners() {
        // Delete Schedule
        document.querySelectorAll('.btn-delete').forEach(btn => {
            btn.addEventListener('click', (e) => {
                const id = e.target.closest('button').dataset.id;
                if (confirm('Delete this schedule?')) {
                    schedules = schedules.filter(s => s.id != id);
                    renderSchedules();
                }
            });
        });

        // Edit Schedule
        document.querySelectorAll('.btn-edit').forEach(btn => {
            btn.addEventListener('click', (e) => {
                const id = e.target.closest('button').dataset.id;
                const schedule = schedules.find(s => s.id == id);
                if (schedule) {
                    modalTitle.textContent = 'Edit Schedule';
                    document.getElementById('route').value = schedule.route;
                    document.getElementById('departureDate').value = schedule.departureDate;
                    document.getElementById('departureTime').value = schedule.departureTime;
                    document.getElementById('arrivalTime').value = schedule.arrivalTime;
                    document.getElementById('busId').value = schedule.busId;
                    document.getElementById('frequency').value = schedule.frequency;

                    // Store the ID for update
                    form.dataset.editId = id;
                    modal.classList.remove('hidden');
                }
            });
        });
    }

    // Open Modal - Add New
    addScheduleBtn.addEventListener('click', () => {
        form.reset();
        delete form.dataset.editId;
        modalTitle.textContent = 'Add Schedule';
        modal.classList.remove('hidden');
    });

    // Cancel Modal
    cancelModal.addEventListener('click', () => {
        modal.classList.add('hidden');
        form.reset();
    });

    // Form Submission
    form.addEventListener('submit', (e) => {
        e.preventDefault();
        const route = document.getElementById('route').value;
        const departureDate = document.getElementById('departureDate').value;
        const departureTime = document.getElementById('departureTime').value;
        const arrivalTime = document.getElementById('arrivalTime').value;
        const busId = document.getElementById('busId').value;
        const frequency = document.getElementById('frequency').value;

        if (!route || !departureDate || !departureTime || !arrivalTime || !busId || !frequency) {
            alert('Please fill all fields.');
            return;
        }

        if (form.dataset.editId) {
            // Update existing
            const id = form.dataset.editId;
            const index = schedules.findIndex(s => s.id == id);
            if (index !== -1) {
                schedules[index] = { id, route, departureDate, departureTime, arrivalTime, busId, frequency };
            }
        } else {
            // Add new
            const newId = schedules.length > 0 ? Math.max(...schedules.map(s => s.id)) + 1 : 1;
            schedules.push({
                id: newId,
                route,
                departureDate,
                departureTime,
                arrivalTime,
                busId,
                frequency
            });
        }

        modal.classList.add('hidden');
        form.reset();
        renderSchedules();
    });

    // Close modal when clicking outside
    window.addEventListener('click', (e) => {
        if (e.target === modal) {
            modal.classList.add('hidden');
            form.reset();
        }
    });

    // Initial render
    renderSchedules();
});