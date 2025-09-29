// Array to store user data
let users = [];
let editingUserId = null;

// Function to load users from server
function loadUsers() {
    fetch('/Test/user-data')
        .then(response => {
            if (!response.ok) throw new Error('HTTP error ' + response.status);
            return response.json();
        })
        .then(data => {
            console.log('Fetched data:', data);
            if (data.error) {
                throw new Error(data.error);
            }
            users = data.users || [];
            renderUsers();
        })
        .catch(error => {
            console.error('Error loading users:', error);
            alert('Failed to load users: ' + error.message);
            users = [];
            renderUsers();
        });
}

// Function to add a new user
function addUser(formData) {
    fetch('/Test/add-user', {
        method: 'POST',
        body: formData
    })
    .then(response => {
        if (!response.ok) throw new Error('HTTP error ' + response.status);
        return response.json();
    })
    .then(data => {
        if (data.success) {
            alert('User added successfully!');
            loadUsers();
        } else {
            alert('Error adding user: ' + (data.error || 'Unknown error'));
        }
    })
    .catch(error => {
        console.error('Error adding user:', error);
        alert('Failed to add user: ' + error.message);
    });
}

// Function to edit an existing user
function editUser(id, name, email, role) {
    const userIndex = users.findIndex(u => u.id === id); // Use 'users' array
    if (userIndex !== -1) {
        users[userIndex] = {
            id,
            name,
            email,
            role,
            status: 'active'
        };
        renderUsers();
    }
}

// Function to render the user table
function renderUsers() {
    const tableBody = document.querySelector('#usersTable tbody');
    tableBody.innerHTML = '';

    if (users.length === 0) {
        const row = document.createElement('tr');
        row.innerHTML = '<td colspan="5" style="text-align: center;">No users found</td>';
        tableBody.appendChild(row);
        return;
    }

    users.forEach(user => {
        const row = document.createElement('tr');
        row.innerHTML = `
            <td>${user.fullName || 'N/A'}</td>
            <td>${user.email || 'N/A'}</td>
            <td>${user.role || 'passenger'}</td>
            <td><span class="status active">Active</span></td>
            <td>
                <button class="btn-edit" data-id="${user.id}"><i class="fas fa-edit"></i></button>
                <button class="btn-delete" data-id="${user.id}"><i class="fas fa-trash"></i></button>
            </td>
        `;
        tableBody.appendChild(row);
    });

    // Attach event listeners to edit and delete buttons
    attachButtonListeners();
}

// Function to attach event listeners to buttons
function attachButtonListeners() {
    // Delete button listeners
    document.querySelectorAll('.btn-delete').forEach(btn => {
        btn.addEventListener('click', (e) => {
            const id = e.target.closest('button').dataset.id;
            if (confirm('Delete this user?')) {
                users = users.filter(user => user.id != id);
                renderUsers();
            }
        });
    });

    // Edit button listeners (optional)
    document.querySelectorAll('.btn-edit').forEach(btn => {
        btn.addEventListener('click', (e) => {
            const id = e.target.closest('button').dataset.id;
            editUser(id);
        });
    });
}

// Event listeners for modal actions
document.addEventListener('DOMContentLoaded', () => {
    const addUserBtn = document.getElementById('addUserBtn');
    const modal = document.getElementById('userModal');
    const cancelModal = document.getElementById('cancelModal');
    const form = document.getElementById('userForm');

    // Open modal on "Add New User" click
    addUserBtn.addEventListener('click', () => {
        document.getElementById('modalTitle').textContent = 'Add User';
        form.reset(); // Reset form inputs
        modal.classList.remove('hidden'); // Show the modal
    });

    // Close modal on "Cancel" button click
    cancelModal.addEventListener('click', () => {
        modal.classList.add('hidden'); // Hide the modal
        form.reset(); // Reset form inputs
    });

    // Handle form submission
    form.addEventListener('submit', (e) => {
        e.preventDefault();

        const formData = new FormData(form);
        const userData = Object.fromEntries(formData.entries());

        console.log("Form data to submit:", userData);
        console.log("Current edit ID:", editingUserId);

        const endpoint = editingUserId ? '/Test/update-user' : '/Test/fixed-add-user';
        
        if (editingUserId) {
            userData.id = parseInt(editingUserId);
            console.log("Updating user with ID:", userData.id);
        }

        fetch(endpoint, {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json'
            },
            body: JSON.stringify(userData)
        })
        .then(response => {
            if (!response.ok) {
                return response.json().then(err => { 
                    console.error('Server error response:', err);
                    throw new Error(err.error || 'Failed to save user'); 
                });
            }
            return response.json();
        })
        .then(data => {
            console.log("Server response:", data);
            
            loadUsers();
            modal.classList.add('hidden');
            
            // Show correct success message BEFORE resetting editingUserId
            const successMessage = editingUserId ? 
                'User updated successfully!' : 
                'User added successfully!';
            
            alert(successMessage);
            
            // NOW reset the edit state
            editingUserId = null;
            document.getElementById('modalTitle').textContent = 'Add New User';
            form.reset();
        })
        .catch(error => {
            console.error('Error:', error);
            alert('Error: ' + error.message);
        });
    });

    // Initial load
    loadUsers();
});

function editUser(userId) {
    editingUserId = userId;
    const user = users.find(u => u.id == userId);
    if (user) {
        document.getElementById('modalTitle').textContent = 'Edit User';
        document.getElementById('userName').value = user.fullName || '';
        document.getElementById('userEmail').value = user.email || '';
        document.getElementById('username').value = user.username || '';
        document.getElementById('userRole').value = user.role || 'passenger';
        
        // Show current password field for self-edit
        const currentUserId = getCurrentUserId();
        if (userId == currentUserId) {
            document.getElementById('currentPasswordGroup').style.display = 'block';
        } else {
            document.getElementById('currentPasswordGroup').style.display = 'none';
        }
        
        document.getElementById('userModal').classList.remove('hidden');
    }
}

function getCurrentUserId() {
    return 1; // Placeholder
}