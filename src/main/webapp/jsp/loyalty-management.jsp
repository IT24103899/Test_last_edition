<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Loyalty Program Management - Bus Management</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" rel="stylesheet">
    <style>
        body {
            background: linear-gradient(rgba(0,0,0,0.7), rgba(0,0,0,0.7)), 
                        url('https://images.unsplash.com/photo-1449824913935-59a10b8d2000?ixlib=rb-4.0.3') center/cover;
            min-height: 100vh;
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
        }
        .loyalty-container {
            background: rgba(255, 255, 255, 0.95);
            border-radius: 15px;
            padding: 30px;
            margin: 20px 0;
            box-shadow: 0 10px 30px rgba(0,0,0,0.3);
        }
        .tier-card {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            border-radius: 10px;
            padding: 20px;
            margin: 10px 0;
            text-align: center;
        }
        .tier-bronze { background: linear-gradient(135deg, #cd7f32 0%, #b8860b 100%); }
        .tier-silver { background: linear-gradient(135deg, #c0c0c0 0%, #a8a8a8 100%); }
        .tier-gold { background: linear-gradient(135deg, #ffd700 0%, #ffb347 100%); color: #333; }
        .tier-platinum { background: linear-gradient(135deg, #e5e4e2 0%, #b8b8b8 100%); color: #333; }
        .points-badge {
            background: rgba(255, 193, 7, 0.9);
            color: #000;
            padding: 10px 20px;
            border-radius: 25px;
            font-weight: bold;
            font-size: 1.2rem;
        }
        .transaction-item {
            background: #f8f9fa;
            border-left: 4px solid #28a745;
            padding: 15px;
            margin: 10px 0;
            border-radius: 5px;
        }
        .transaction-earned { border-left-color: #28a745; }
        .transaction-redeemed { border-left-color: #dc3545; }

        /* Admin Navbar Styles */
        .navbar {
            background: #23272b;
            color: #fff;
            padding: 0.75rem 2rem;
            display: flex;
            align-items: center;
            justify-content: space-between;
            box-shadow: 0 2px 8px rgba(0,0,0,0.08);
            position: relative;
            z-index: 1000;
        }
        .nav-container {
            display: flex;
            align-items: center;
            width: 100%;
            justify-content: space-between;
        }
        .nav-brand {
            font-size: 1.4rem;
            font-weight: bold;
            color: #fff;
            text-decoration: none;
            display: flex;
            align-items: center;
            gap: 0.5rem;
        }
        .nav-menu {
            list-style: none;
            display: flex;
            gap: 1.5rem;
            margin: 0;
            padding: 0;
        }
        .nav-link {
            color: #fff;
            text-decoration: none;
            font-size: 1rem;
            padding: 0.5rem 1rem;
            border-radius: 4px;
            transition: background 0.2s, color 0.2s;
        }
        .nav-link:hover, .nav-link.active {
            background: #3498db;
            color: #fff;
        }
        .user-menu {
            display: flex;
            align-items: center;
            gap: 1rem;
        }
        .user-avatar {
            background: #3498db;
            color: #fff;
            width: 36px;
            height: 36px;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.2rem;
            font-weight: bold;
        }
        .user-info {
            display: flex;
            flex-direction: column;
            align-items: flex-start;
            font-size: 0.95rem;
        }
        .user-name {
            font-weight: 500;
        }
        .user-role {
            font-size: 0.85rem;
            color: #bbb;
        }
        .btn-danger.btn-sm {
            padding: 0.3rem 0.8rem;
            font-size: 0.95rem;
            border-radius: 4px;
        }
        @media (max-width: 900px) {
            .nav-menu {
                gap: 0.7rem;
            }
            .navbar {
                padding: 0.75rem 0.5rem;
            }
        }
        @media (max-width: 600px) {
            .nav-menu {
                flex-direction: column;
                gap: 0.3rem;
                background: #23272b;
                position: absolute;
                top: 60px;
                left: 0;
                width: 100%;
                padding: 1rem 0;
                box-shadow: 0 2px 8px rgba(0,0,0,0.08);
            }
            .nav-container {
                flex-direction: column;
                align-items: flex-start;
            }
        }
    </style>
</head>
<body>
    <%@ include file="includes/admin-navbar.jsp" %>
    
    <div class="container-fluid mt-4">
        <div class="row">
            <div class="col-md-4">
                <div class="loyalty-container">
                    <h3><i class="fas fa-gift text-primary"></i> Loyalty Tiers</h3>
                    
                    <div class="tier-card tier-bronze">
                        <h5><i class="fas fa-medal"></i> BRONZE</h5>
                        <p>0 - 1,999 points</p>
                        <p><strong>0% Discount</strong></p>
                    </div>
                    
                    <div class="tier-card tier-silver">
                        <h5><i class="fas fa-medal"></i> SILVER</h5>
                        <p>2,000 - 4,999 points</p>
                        <p><strong>5% Discount</strong></p>
                    </div>
                    
                    <div class="tier-card tier-gold">
                        <h5><i class="fas fa-medal"></i> GOLD</h5>
                        <p>5,000 - 9,999 points</p>
                        <p><strong>10% Discount</strong></p>
                    </div>
                    
                    <div class="tier-card tier-platinum">
                        <h5><i class="fas fa-crown"></i> PLATINUM</h5>
                        <p>10,000+ points</p>
                        <p><strong>15% Discount</strong></p>
                    </div>
                </div>
            </div>
            
            <div class="col-md-8">
                <div class="loyalty-container">
                    <h3><i class="fas fa-user-plus text-primary"></i> User Loyalty Management</h3>
                    
                    <form id="userSearchForm" class="mb-4">
                        <div class="row">
                            <div class="col-md-8">
                                <input type="text" class="form-control" id="userId" placeholder="Enter User ID" required style="background: white; border: 1px solid #ccc;">
                            </div>
                            <div class="col-md-4">
                                <button type="submit" class="btn btn-primary w-100">
                                    <i class="fas fa-search"></i> Search User
                                </button>
                            </div>
                        </div>
                    </form>
                    
                    <div id="userLoyaltyInfo" style="display:none;">
                        <div class="row mb-4">
                            <div class="col-md-6">
                                <div class="text-center">
                                    <div class="points-badge" id="userPoints">0 Points</div>
                                    <h5 class="mt-2" id="userTier">BRONZE</h5>
                                    <p id="userDiscount">0% Discount</p>
                                </div>
                            </div>
                            <div class="col-md-6">
                                <div class="row">
                                    <div class="col-6">
                                        <button class="btn btn-success w-100" onclick="showAddPointsModal()">
                                            <i class="fas fa-plus"></i> Add Points
                                        </button>
                                    </div>
                                    <div class="col-6">
                                        <button class="btn btn-warning w-100" onclick="showRedeemPointsModal()">
                                            <i class="fas fa-minus"></i> Redeem Points
                                        </button>
                                    </div>
                                </div>
                            </div>
                        </div>
                        
                        <h5><i class="fas fa-history"></i> Recent Transactions</h5>
                        <div id="transactionsList"></div>
                    </div>
                </div>
            </div>
        </div>
    </div>
    
    <!-- Add Points Modal -->
    <div class="modal fade" id="addPointsModal" tabindex="-1">
        <div class="modal-dialog">
            <div class="modal-content">
                <div class="modal-header">
                    <h5 class="modal-title">Add Loyalty Points</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body">
                    <form id="addPointsForm">
                        <div class="mb-3">
                            <label class="form-label">Points to Add</label>
                            <input type="number" class="form-control" id="pointsToAdd" min="1" required>
                        </div>
                        <div class="mb-3">
                            <label class="form-label">Reason</label>
                            <input type="text" class="form-control" id="addReason" placeholder="e.g., Bonus reward" required>
                        </div>
                    </form>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancel</button>
                    <button type="button" class="btn btn-success" onclick="addPoints()">Add Points</button>
                </div>
            </div>
        </div>
    </div>
    
    <!-- Redeem Points Modal -->
    <div class="modal fade" id="redeemPointsModal" tabindex="-1">
        <div class="modal-dialog">
            <div class="modal-content">
                <div class="modal-header">
                    <h5 class="modal-title">Redeem Loyalty Points</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body">
                    <form id="redeemPointsForm">
                        <div class="mb-3">
                            <label class="form-label">Points to Redeem</label>
                            <input type="number" class="form-control" id="pointsToRedeem" min="1" required>
                        </div>
                        <div class="mb-3">
                            <label class="form-label">Reason</label>
                            <input type="text" class="form-control" id="redeemReason" placeholder="e.g., Discount applied" required>
                        </div>
                    </form>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancel</button>
                    <button type="button" class="btn btn-warning" onclick="redeemPoints()">Redeem Points</button>
                </div>
            </div>
        </div>
    </div>
    
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        let currentUserId = null;
        
        document.getElementById('userSearchForm').addEventListener('submit', function(e) {
            e.preventDefault();
            const userId = document.getElementById('userId').value;
            if (userId) {
                currentUserId = userId;
                loadUserLoyaltyInfo(userId);
            }
        });
        
        function loadUserLoyaltyInfo(userId) {
            fetch('${pageContext.request.contextPath}/loyalty?action=getPoints&userId=' + userId)
            .then(response => response.json())
            .then(data => {
                if (data.success) {
                    document.getElementById('userPoints').textContent = data.points + ' Points';
                    document.getElementById('userTier').textContent = data.tier;
                    document.getElementById('userDiscount').textContent = data.discount + '% Discount';
                    document.getElementById('userLoyaltyInfo').style.display = 'block';
                    loadUserTransactions(userId);
                } else {
                    alert('User not found or error loading data');
                }
            })
            .catch(error => {
                console.error('Error:', error);
                alert('Error loading user loyalty information');
            });
        }
        
        function loadUserTransactions(userId) {
            fetch('${pageContext.request.contextPath}/loyalty?action=getTransactions&userId=' + userId)
            .then(response => response.json())
            .then(data => {
                if (data.success) {
                    const transactionsList = document.getElementById('transactionsList');
                    let html = '';
                    
                    if (data.transactions.length === 0) {
                        html = '<p class="text-muted">No transactions found</p>';
                    } else {
                        data.transactions.forEach(transaction => {
                            const cssClass = transaction.transactionType === 'EARNED' ? 'transaction-earned' : 'transaction-redeemed';
                            const icon = transaction.transactionType === 'EARNED' ? 'fas fa-plus text-success' : 'fas fa-minus text-danger';
                            
                            html += '<div class="transaction-item ' + cssClass + '">';
                            html += '<div class="d-flex justify-content-between align-items-center">';
                            html += '<div>';
                            html += '<h6><i class="' + icon + '"></i> ' + transaction.pointsDisplay + ' points</h6>';
                            html += '<p class="mb-0">' + transaction.reason + '</p>';
                            html += '</div>';
                            html += '<small class="text-muted">' + transaction.formattedDate + '</small>';
                            html += '</div></div>';
                        });
                    }
                    
                    transactionsList.innerHTML = html;
                }
            })
            .catch(error => {
                console.error('Error:', error);
            });
        }
        
        function showAddPointsModal() {
            new bootstrap.Modal(document.getElementById('addPointsModal')).show();
        }
        
        function showRedeemPointsModal() {
            new bootstrap.Modal(document.getElementById('redeemPointsModal')).show();
        }
        
        function addPoints() {
            const points = document.getElementById('pointsToAdd').value;
            const reason = document.getElementById('addReason').value;
            
            if (!points || !reason) {
                alert('Please fill in all fields');
                return;
            }
            
            fetch('${pageContext.request.contextPath}/loyalty', {
                method: 'POST',
                headers: {'Content-Type': 'application/x-www-form-urlencoded'},
                body: 'action=addPoints&userId=' + currentUserId + '&points=' + points + '&reason=' + encodeURIComponent(reason)
            })
            .then(response => response.json())
            .then(data => {
                if (data.success) {
                    alert(data.message);
                    bootstrap.Modal.getInstance(document.getElementById('addPointsModal')).hide();
                    loadUserLoyaltyInfo(currentUserId);
                    document.getElementById('addPointsForm').reset();
                } else {
                    alert('Error: ' + (data.error || 'Unknown error'));
                }
            })
            .catch(error => {
                console.error('Error:', error);
                alert('Error adding points');
            });
        }
        
        function redeemPoints() {
            const points = document.getElementById('pointsToRedeem').value;
            const reason = document.getElementById('redeemReason').value;
            
            if (!points || !reason) {
                alert('Please fill in all fields');
                return;
            }
            
            fetch('${pageContext.request.contextPath}/loyalty', {
                method: 'POST',
                headers: {'Content-Type': 'application/x-www-form-urlencoded'},
                body: 'action=redeemPoints&userId=' + currentUserId + '&points=' + points + '&reason=' + encodeURIComponent(reason)
            })
            .then(response => response.json())
            .then(data => {
                alert(data.message);
                if (data.success) {
                    bootstrap.Modal.getInstance(document.getElementById('redeemPointsModal')).hide();
                    loadUserLoyaltyInfo(currentUserId);
                    document.getElementById('redeemPointsForm').reset();
                }
            })
            .catch(error => {
                console.error('Error:', error);
                alert('Error redeeming points');
            });
        }
    </script>
</body>
</html>