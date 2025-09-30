<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    String userRole = (String) session.getAttribute("userRole");
    if (session.getAttribute("loggedInUser") == null || !"admin".equals(userRole)) {
        response.sendRedirect(request.getContextPath() + "/jsp/login.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
    <title>User Management</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/admin-dashboard.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/user-management.css?ts=<%= System.currentTimeMillis() %>">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
</head>
<body>
    <div class="dashboard">
        <div class="sidebar">
            <h2>Bus Booking System</h2>
            <ul>
                <li><a href="${pageContext.request.contextPath}/jsp/admin-dashboard.jsp"><i class="fas fa-home"></i> Dashboard</a></li>
                <li><a href="${pageContext.request.contextPath}/jsp/user-management.jsp" class="active"><i class="fas fa-users"></i> User Management</a></li>
                <li><a href="${pageContext.request.contextPath}/jsp/bus-info.jsp"><i class="fas fa-bus"></i> Bus Management</a></li>
                <li><a href="${pageContext.request.contextPath}/jsp/schedule-management.jsp"><i class="fas fa-calendar"></i> Schedule Management</a></li>
                <li><a href="${pageContext.request.contextPath}/jsp/booking-history.jsp"><i class="fas fa-chart-bar"></i> Bookings</a></li>
                <li><a href="${pageContext.request.contextPath}/logout"><i class="fas fa-sign-out-alt"></i> Logout</a></li>
            </ul>
        </div>
        
        <div class="main-content">
            <div class="header">
                <h1>User Management</h1>
                <div class="user-info">
                    <i class="fas fa-user"></i> <%= session.getAttribute("userFullName") %> 
                    <span class="role-badge admin">Admin</span>
                </div>
            </div>
            
            <div class="card user-management-card">
                <h2><i class="fas fa-users-cog"></i> User Management</h2>
                <button id="addUserBtn" class="btn-primary">Add New User</button>

                <!-- Filter Bar -->
                <div class="filter-bar">
                    <button class="filter-btn active" data-role="all">
                        <i class="fas fa-users"></i> All (<span id="count-all">0</span>)
                    </button>
                    <button class="filter-btn" data-role="admin">
                        <i class="fas fa-user-shield"></i> Admin (<span id="count-admin">0</span>)
                    </button>
                    <button class="filter-btn" data-role="staff">
                        <i class="fas fa-user-tie"></i> Staff (<span id="count-staff">0</span>)
                    </button>
                    <button class="filter-btn" data-role="passenger">
                        <i class="fas fa-user"></i> Passenger (<span id="count-passenger">0</span>)
                    </button>
                </div>
                
                <!-- Users Grid Container -->
                <div class="users-grid-container">
                    <div class="users-grid" id="usersGrid">
                        <div style="text-align: center; padding: 40px; color: #666; grid-column: 1 / -1;">
                            <i class="fas fa-spinner fa-spin" style="font-size: 24px;"></i>
                            <p>Loading users...</p>
                        </div>
                    </div>
                </div>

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
        </div>
    </div>

<script>
    let allUsers = [];
    let currentFilter = 'all';
    
    function loadUserData() {
        fetch('${pageContext.request.contextPath}/fixed-user-data')
            .then(response => {
                if (!response.ok) throw new Error('HTTP error ' + response.status);
                return response.json();
            })
            .then(data => {
                console.log('Received data:', data);
                allUsers = data.users || [];
                updateCounts();
                filterUsers();
            })
            .catch(error => {
                console.error('Error loading users:', error);
                document.getElementById('usersGrid').innerHTML = 
                    '<div style="text-align: center; padding: 40px; color: #dc3545; grid-column: 1 / -1;">Failed to load users</div>';
            });
    }
    
    function updateCounts() {
        const counts = {
            all: allUsers.length,
            admin: allUsers.filter(user => user.role === 'admin').length,
            staff: allUsers.filter(user => user.role === 'staff').length,
            passenger: allUsers.filter(user => user.role === 'passenger').length
        };
        
        document.getElementById('count-all').textContent = counts.all;
        document.getElementById('count-admin').textContent = counts.admin;
        document.getElementById('count-staff').textContent = counts.staff;
        document.getElementById('count-passenger').textContent = counts.passenger;
    }
    
    function filterUsers() {
        let filteredUsers = allUsers;
        if (currentFilter !== 'all') {
            filteredUsers = allUsers.filter(user => user.role === currentFilter);
        }
        displayUsers(filteredUsers);
    }
    
    function displayUsers(users) {
        const usersGrid = document.getElementById('usersGrid');
        
        if (!users || users.length === 0) {
            usersGrid.innerHTML = '<div style="text-align: center; padding: 40px; color: #666; grid-column: 1 / -1;">No users found</div>';
            return;
        }
        
        let html = '';
        users.forEach((user, index) => {
            const role = (user.role || 'passenger').toLowerCase();
            
            html += '<div class="user-card ' + role + '">';
            html += '<div class="user-header">';
            html += '<div class="user-avatar">';
            html += getAvatarContent(user.fullName, role);
            html += '</div>';
            html += '<div class="user-info">';
            html += '<h4>' + (user.fullName || 'Unknown User') + '</h4>';
            html += '<span class="user-role ' + role + '">' + (user.role || 'Passenger') + '</span>';
            html += '</div>';
            html += '</div>';
            html += '<div class="user-body">';
            html += '<div class="user-detail"><i class="fas fa-user"></i>' + (user.username || 'N/A') + '</div>';
            html += '<div class="user-detail"><i class="fas fa-envelope"></i>' + (user.email || 'N/A') + '</div>';
            html += '<div class="user-detail"><i class="fas fa-calendar"></i>' + (user.createdAt || 'N/A') + '</div>';
            html += '<div class="user-detail"><i class="fas fa-id-badge"></i>ID: ' + (user.id || 'N/A') + '</div>';
            html += '</div>';
            html += '<div class="user-actions">';
            html += '<button class="btn-edit" onclick="editUser(' + user.id + ')"><i class="fas fa-edit"></i> Edit</button>';
            html += '<button class="btn-delete" data-id="' + user.id + '"><i class="fas fa-trash"></i> Delete</button>';
            html += '</div>';
            html += '</div>';
        });
        
        usersGrid.innerHTML = html;
        attachDeleteListeners();
    }
    
    function getAvatarContent(fullName, role) {
        const initials = getInitials(fullName);
        const avatarStyle = getAvatarStyle(fullName);
        
        return `
            <div class="avatar-face ${avatarStyle}">
                <div class="avatar-initials">${initials}</div>
                <div class="avatar-features">
                    <div class="eyes">
                        <div class="eye left"></div>
                        <div class="eye right"></div>
                    </div>
                    <div class="mouth"></div>
                </div>
                <div class="role-indicator ${role}">
                    <i class="${getRoleIcon(role)}"></i>
                </div>
            </div>
        `;
    }
    
    function getInitials(fullName) {
        if (!fullName) return 'U';
        const names = fullName.split(' ');
        if (names.length >= 2) {
            return names[0].charAt(0).toUpperCase() + names[1].charAt(0).toUpperCase();
        }
        return fullName.charAt(0).toUpperCase();
    }
    
    function getAvatarStyle(fullName) {
        if (!fullName) return 'style1';
        const hash = fullName.split('').reduce((a, b) => {
            a = ((a << 5) - a) + b.charCodeAt(0);
            return a & a;
        }, 0);
        const styles = ['style1', 'style2', 'style3', 'style4', 'style5'];
        return styles[Math.abs(hash) % styles.length];
    }
    
    function getRoleIcon(role) {
        switch(role) {
            case 'admin': return 'fas fa-user-shield';
            case 'staff': return 'fas fa-user-tie';
            default: return 'fas fa-user';
        }
    }

    document.addEventListener('DOMContentLoaded', function() {
        loadUserData();
        
        // Filter functionality
        document.querySelectorAll('.filter-btn').forEach(btn => {
            btn.addEventListener('click', function() {
                document.querySelectorAll('.filter-btn').forEach(b => b.classList.remove('active'));
                this.classList.add('active');
                currentFilter = this.dataset.role;
                filterUsers();
            });
        });

        const form = document.getElementById('userForm');
        const modal = document.getElementById('userModal');
        let currentEditId = null;

        // Add new user button
        document.getElementById('addUserBtn').addEventListener('click', () => {
            currentEditId = null;
            document.getElementById('modalTitle').textContent = 'Add New User';
            document.getElementById('userForm').reset();
            document.getElementById('userModal').classList.remove('hidden');
        });

        // Form submission
        document.getElementById('userForm').addEventListener('submit', function(e) {
            e.preventDefault();
            
            const formData = new FormData(this);
            const userData = Object.fromEntries(formData.entries());
            
            if (currentEditId) {
                userData.id = parseInt(currentEditId);
            }

            const endpoint = currentEditId ? 
                '${pageContext.request.contextPath}/update-user' : 
                '${pageContext.request.contextPath}/fixed-add-user';

            fetch(endpoint, {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/json'
                },
                body: JSON.stringify(userData)
            })
            .then(response => response.json())
            .then(data => {
                if (data.success) {
                    alert(currentEditId ? 'User updated successfully!' : 'User added successfully!');
                    modal.classList.add('hidden');
                    this.reset();
                    currentEditId = null;
                    loadUserData();
                } else {
                    alert('Error: ' + (data.error || data.message));
                }
            })
            .catch(error => {
                console.error('Error:', error);
                alert('Error: ' + error.message);
            });
        });

        // Modal close handlers
        document.querySelector('.cancel-edit').addEventListener('click', function() {
            modal.classList.add('hidden');
            currentEditId = null;
            form.reset();
        });

        document.querySelector('.close-btn').addEventListener('click', function() {
            modal.classList.add('hidden');
            currentEditId = null;
            form.reset();
        });
    });

    function attachDeleteListeners() {
        document.querySelectorAll('.btn-delete').forEach(btn => {
            btn.addEventListener('click', (e) => {
                const userId = e.target.closest('button').dataset.id;
                if (confirm('Are you sure you want to delete this user?')) {
                    fetch('${pageContext.request.contextPath}/delete-user', {
                        method: 'POST',
                        headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
                        body: 'id=' + encodeURIComponent(userId)
                    })
                    .then(response => response.json())
                    .then(data => {
                        if (data.success) {
                            alert('User deleted successfully!');
                            loadUserData();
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

    function editUser(userId) {
        currentEditId = userId;
        const user = allUsers.find(u => u.id == userId);
        if (user) {
            document.getElementById('modalTitle').textContent = 'Edit User';
            document.getElementById('fullName').value = user.fullName || '';
            document.getElementById('email').value = user.email || '';
            document.getElementById('username').value = user.username || '';
            document.getElementById('password').value = '';
            document.getElementById('role').value = user.role || 'passenger';
            document.getElementById('userModal').classList.remove('hidden');
        }
    }
</script>
</body>
</html>