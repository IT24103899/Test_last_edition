function filterSchedules() {
    const date = document.getElementById('dateFilter').value;
    const route = document.getElementById('routeFilter').value.toLowerCase();
    const rows = document.getElementById('scheduleTable').getElementsByTagName('tr');
    for (let i = 0; i < rows.length; i++) {
        const routeText = rows[i].getElementsByTagName('td')[0].textContent.toLowerCase();
        const rowDate = rows[i].getElementsByTagName('td')[1].textContent.split(' ')[0]; // Simple date extraction
        if ((date === '' || rowDate === date) && (route === '' || routeText.includes(route))) {
            rows[i].style.display = '';
        } else {
            rows[i].style.display = 'none';
        }
    }
}