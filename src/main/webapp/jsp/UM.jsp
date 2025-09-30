<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
    <title>User Management</title>
    <link rel="stylesheet" href="../css/user-management.css" />
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" />
    <style>
        .modal { display: none; position: fixed; top: 0; left: 0; width: 100%; height: 100%; background: rgba(0,0,0,0.5); z-index: 1000; }
        .modal.hidden { display: none; }
        .modal:not(.hidden) { display: flex; align-items: center; justify-content: center; }
        .modal-content { background: white; padding: 20px; border-radius: 8px; width: 400px; }
        .modal-content input, .modal-content select { width: 100%; margin: 10px 0; padding: 8px; }
        .modal-buttons { display: flex; gap: 10px; margin-top: 20px; }
        .btn-secondary { background: #6c757d; color: white; padding: 8px 16px; border: none; border-radius: 4px; cursor: pointer; }
        .form-row { display: flex; gap: 15px; margin-bottom: 15px; }
        .form-group { flex: 1; }
        .form-group label { display: block; margin-bottom: 5px; font-weight: 600; }
        .form-actions { display: flex; gap: 10px; justify-content: flex-end; margin-top: 20px; }
        .close-btn { position: absolute; top: 10px; right: 15px; font-size: 24px; cursor: pointer; }
    </style>

</head>
<body>
<div class="card user-management-card">
    <h2><i class="fas fa-users-cog"></i> User Management</h2>
    <button id="addUserBtn" class="btn-primary">Add New User</button>

    <table id="usersTable" class="data-table">
        <thead>
        <tr>
            <th>ID</th>
            <th>Username</th>
            <th>Full Name</th>
            <th>Email</th>
            <th>Role</th>
            <th>Created At</th>
            <th>Actions</th>
        </tr>
        </thead>
        <tbody id="usersTableBody">
        <!-- Users will be loaded dynamically -->
        </tbody>
    </table>

    <!-- User Modal -->
    <div id="userModal" class="modal hidden">
        <div class="modal-content">
            <span class="close-btn">&times;</span>
            <h2 id="modalTitle">Add New User</h2>
            <form id="userForm">
                <div class="form-row">
                    <div class="form-group">
                        <label>Full Name</label>
                        <input type="text" id="fullName" name="fullName" placeholder="John Doe">
                    </div>
                    <div class="form-group">
                        <label>Email</label>
                        <input type="email" id="email" name="email" placeholder="john@example.com">
                    </div>
                </div>
                <div class="form-group" id="currentPasswordGroup" style="display: none;">
                    <label>Current Password</label>
                    <div class="relative">
                        <div class="absolute inset-y-0 left-0 pl-3 flex items-center pointer-events-none">
                            <i class="fas fa-lock text-gray-400"></i>
                        </div>
                        <input type="password" id="currentPassword" name="currentPassword" 
                               placeholder="Enter current password" 
                               class="w-full pl-10 pr-3 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-blue-500/20 focus:border-blue-500">
                    </div>
                </div>
                <div class="form-row">
                    <div class="form-group">
                        <label>Username</label>
                        <input type="text" id="username" name="username" placeholder="johndoe" required>
                    </div>
                    <div class="form-group">
                        <label>Password</label>
                        <input type="password" id="password" name="password" placeholder="••••••••" required>
                    </div>
                </div>
                <div class="form-group">
                    <label>Role</label>
                    <select id="role" name="role">
                        <option value="passenger">Passenger</option>
                        <option value="staff">Staff</option>
                        <option value="admin">Admin</option>
                    </select>
                </div>
                <div class="form-actions">
                    <button type="button" class="btn-secondary cancel-edit">Cancel</button>
                    <button type="submit" class="btn-primary">Save User</button>
                </div>
            </form>
        </div>
    </div>
</div>
<script>
    function loadUserData() {
        fetch('/Test/fixed-user-data')
            .then(response => {
                if (!response.ok) throw new Error('HTTP error ' + response.status);
                return response.json();
            })
            .then(data => {
                console.log('Received data:', data);
                const tbody = document.getElementById('usersTableBody');
                tbody.innerHTML = '';

                if (!data.users || data.users.length === 0) {
                    tbody.innerHTML = '<tr><td colspan="7" style="text-align: center;">No users found</td></tr>';
                    return;
                }

                data.users.forEach(user => {
                    console.log('Frontend user data:', user);
                    const row = document.createElement('tr');
                    row.innerHTML =
                        '<td>' + (user.id || 'NULL') + '</td>' +
                        '<td>' + (user.username || 'NULL') + '</td>' +
                        '<td>' + (user.fullName || 'NULL') + '</td>' +
                        '<td>' + (user.email || 'NULL') + '</td>' +
                        '<td>' + (user.role || 'NULL') + '</td>' +
                        '<td>' + (user.createdAt || 'NULL') + '</td>' +
                        '<td>' +
                        '<button class="btn-edit" data-id="' + user.id + '" onclick="editUser(' + user.id + ')" title="Edit User"><i class="fas fa-edit"></i></button>' +
                        '<button class="btn-delete" data-id="' + user.id + '" title="Delete User"><i class="fas fa-trash"></i></button>' +
                        '</td>';
                    tbody.appendChild(row);
                });

                // Attach delete listeners after table is populated
                attachDeleteListeners();
            })
            .catch(error => {
                console.error('Error loading users:', error);
                const tbody = document.getElementById('usersTableBody');
                tbody.innerHTML = '<tr><td colspan="5" style="text-align: center; color: red;">Error loading users. Check console.</td></tr>';
            });
    }

    document.addEventListener('DOMContentLoaded', function() {
        loadUserData();

        // Auto-refresh table every 30 seconds
        setInterval(() => {
            loadUserData();
        }, 30000);

        const form = document.getElementById('userForm');
        const modal = document.getElementById('userModal');
        let currentEditId = null;

        // Form submission handler
        document.getElementById('userForm').addEventListener('submit', function(e) {
            e.preventDefault();

            const formData = new FormData(this);
            const userData = Object.fromEntries(formData.entries());

            console.log("Form data to submit:", userData);
            console.log("Current edit ID:", currentEditId);

            const endpoint = currentEditId ? '/Test/update-user' : '/Test/fixed-add-user';
            
            if (currentEditId) {
                userData.id = parseInt(currentEditId);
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
                
                loadUserData();
                document.getElementById('userModal').classList.add('hidden');
                
                // Show correct success message BEFORE resetting currentEditId
                const successMessage = currentEditId ? 
                    'User updated successfully!' : 
                    'User added successfully!';
                
                alert(successMessage);
                
                // NOW reset the edit state
                currentEditId = null;
                document.getElementById('modalTitle').textContent = 'Add New User';
                document.getElementById('userForm').reset();
            })
            .catch(error => {
                console.error('Error:', error);
                alert('Error: ' + error.message);
            });
        });

        // Add new user button
        document.getElementById('addUserBtn').addEventListener('click', () => {
            currentEditId = null;
            document.getElementById('modalTitle').textContent = 'Add New User';
            document.getElementById('userForm').reset();
            document.getElementById('currentPasswordGroup').style.display = 'none';
            document.getElementById('userModal').classList.remove('hidden');
        });

        document.querySelector('.cancel-edit').addEventListener('click', function() {
            modal.classList.add('hidden');
            currentEditId = null;
            document.getElementById('modalTitle').textContent = 'Add New User';
            form.reset();
        });

        document.querySelector('.close-btn').addEventListener('click', function() {
            modal.classList.add('hidden');
            currentEditId = null;
            document.getElementById('modalTitle').textContent = 'Add New User';
            form.reset();
        });
    });

    // Add event listeners for delete buttons after table is loaded
    function attachDeleteListeners() {
        document.querySelectorAll('.btn-delete').forEach(btn => {
            btn.addEventListener('click', (e) => {
                const userId = e.target.closest('button').dataset.id;

                if (confirm('Are you sure you want to delete this user?')) {
                    fetch('/Test/delete-user', {
                        method: 'POST',
                        headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
                        body: 'id=' + encodeURIComponent(userId)
                    })
                        .then(response => {
                            if (!response.ok) throw new Error('Failed to delete user');
                            return response.json();
                        })
                        .then(data => {
                            if (data.success) {
                                alert('User deleted successfully!');
                                setTimeout(() => loadUserData(), 100);
                            } else {
                                alert('Error: ' + (data.error || 'Unknown error'));
                            }
                        })
                        .catch(error => {
                            console.error('Error:', error);
                            alert('Failed to delete user: ' + error.message);
                        });
                }
            });
        });
    }


</script>
</body>
</html>