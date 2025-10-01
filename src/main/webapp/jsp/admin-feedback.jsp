<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    String userRole = (String) session.getAttribute("userRole");
    if (session.getAttribute("loggedInUser") == null || !"admin".equals(userRole)) {
        response.sendRedirect(request.getContextPath() + "/jsp/login.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html>
<head>
    <title>Feedback Center - Premium Travel</title>
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800;900&display=swap" rel="stylesheet">
    <style>
        :root {
            --primary-gradient: linear-gradient(135deg, #667eea 0%, #764ba2 50%, #f093fb 100%);
            --neon-blue: linear-gradient(135deg, #00d4ff 0%, #090979 100%);
            --neon-pink: linear-gradient(135deg, #ff0844 0%, #ffb199 100%);
            --neon-green: linear-gradient(135deg, #00ff88 0%, #00b4db 100%);
            --neon-purple: linear-gradient(135deg, #a29bfe 0%, #6c5ce7 100%);
            --neon-orange: linear-gradient(135deg, #fdcb6e 0%, #e17055 100%);
            --cosmic-gradient: linear-gradient(135deg, #667eea 0%, #764ba2 25%, #f093fb 50%, #f5576c 75%, #4facfe 100%);
            --glass-bg: rgba(255, 255, 255, 0.08);
            --glass-border: rgba(255, 255, 255, 0.12);
            --dark-glass: rgba(0, 0, 0, 0.1);
        }
        * { margin: 0; padding: 0; box-sizing: border-box; }
        
        body {
            font-family: 'Inter', -apple-system, BlinkMacSystemFont, sans-serif;
            background-image: url('https://images.unsplash.com/photo-1451187580459-43490279c0fa?ixlib=rb-4.0.3&auto=format&fit=crop&w=2072&q=80');
            background-size: cover;
            background-position: center;
            background-attachment: fixed;
            min-height: 100vh;
            position: relative;
            overflow-x: hidden;
        }
        
        body::before {
            content: '';
            position: fixed;
            top: 0; left: 0; width: 100%; height: 100%;
            background: linear-gradient(135deg, rgba(102, 126, 234, 0.92), rgba(118, 75, 162, 0.88), rgba(240, 147, 251, 0.85));
            z-index: -1;
            animation: cosmicFlow 15s ease-in-out infinite;
        }
        
        @keyframes cosmicFlow {
            0%, 100% { background: linear-gradient(135deg, rgba(102, 126, 234, 0.92), rgba(118, 75, 162, 0.88)); }
            25% { background: linear-gradient(135deg, rgba(240, 147, 251, 0.88), rgba(245, 87, 108, 0.92)); }
            50% { background: linear-gradient(135deg, rgba(79, 172, 254, 0.88), rgba(0, 242, 254, 0.92)); }
            75% { background: linear-gradient(135deg, rgba(0, 255, 136, 0.88), rgba(0, 180, 219, 0.92)); }
        }
        
        .dashboard {
            display: flex;
            min-height: 100vh;
            position: relative;
        }
        
        .sidebar {
            width: 320px;
            background: var(--glass-bg);
            backdrop-filter: blur(30px);
            border-right: 1px solid var(--glass-border);
            position: fixed;
            height: 100vh;
            overflow-y: auto;
            z-index: 1000;
            box-shadow: 
                0 25px 80px rgba(0, 0, 0, 0.3),
                inset 0 1px 0 rgba(255, 255, 255, 0.1);
        }
        
        .sidebar-header {
            padding: 2.5rem 2rem;
            border-bottom: 1px solid var(--glass-border);
            background: rgba(255, 255, 255, 0.05);
            position: relative;
            overflow: hidden;
        }
        
        .sidebar-header::before {
            content: '';
            position: absolute;
            top: 0; left: 0; right: 0;
            height: 3px;
            background: var(--cosmic-gradient);
            animation: headerGlow 4s ease-in-out infinite;
        }
        
        @keyframes headerGlow {
            0%, 100% { opacity: 1; }
            50% { opacity: 0.7; }
        }
        
        .sidebar h2 {
            color: white;
            font-size: 1.6rem;
            font-weight: 800;
            text-shadow: 0 2px 20px rgba(0, 0, 0, 0.5);
            display: flex;
            align-items: center;
            gap: 0.75rem;
        }
        
        .sidebar h2 i {
            font-size: 2rem;
            background: var(--neon-blue);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            background-clip: text;
            animation: iconPulse 3s ease-in-out infinite;
        }
        
        @keyframes iconPulse {
            0%, 100% { transform: scale(1); }
            50% { transform: scale(1.1); }
        }
        
        .sidebar ul {
            list-style: none;
            padding: 1.5rem 0;
        }
        
        .sidebar li {
            margin: 0.5rem 1.5rem;
        }
        
        .sidebar a {
            display: flex;
            align-items: center;
            padding: 1rem 1.5rem;
            color: rgba(255, 255, 255, 0.85);
            text-decoration: none;
            border-radius: 15px;
            transition: all 0.4s cubic-bezier(0.4, 0, 0.2, 1);
            font-weight: 600;
            font-size: 0.95rem;
            position: relative;
            overflow: hidden;
            margin-bottom: 0.25rem;
        }
        
        .sidebar a::before {
            content: '';
            position: absolute;
            top: 0; left: -100%; width: 100%; height: 100%;
            background: var(--neon-blue);
            transition: all 0.4s ease;
            z-index: -1;
            border-radius: 15px;
        }
        
        .sidebar a:hover::before,
        .sidebar a.active::before {
            left: 0;
        }
        
        .sidebar a:hover,
        .sidebar a.active {
            color: white;
            transform: translateX(10px) scale(1.02);
            box-shadow: 
                0 15px 40px rgba(0, 212, 255, 0.4),
                0 0 30px rgba(0, 212, 255, 0.3);
            text-shadow: 0 2px 10px rgba(0, 0, 0, 0.3);
        }
        
        .sidebar a i {
            margin-right: 1rem;
            width: 24px;
            font-size: 1.1rem;
            text-align: center;
            transition: all 0.3s ease;
        }
        
        .sidebar a:hover i {
            transform: scale(1.2) rotate(5deg);
            filter: drop-shadow(0 0 8px rgba(255, 255, 255, 0.6));
        }
        
        .main-content {
            flex: 1;
            margin-left: 320px;
            padding: 2rem;
            overflow-y: auto;
            min-height: 100vh;
        }
        
        .header {
            background: var(--glass-bg);
            backdrop-filter: blur(30px);
            padding: 2rem 2.5rem;
            border-radius: 25px;
            box-shadow: 
                0 25px 80px rgba(0, 0, 0, 0.2),
                inset 0 1px 0 rgba(255, 255, 255, 0.1);
            border: 1px solid var(--glass-border);
            margin-bottom: 2rem;
            display: flex;
            justify-content: space-between;
            align-items: center;
            position: relative;
            overflow: hidden;
        }
        
        .header::before {
            content: '';
            position: absolute;
            top: 0; left: 0; right: 0;
            height: 4px;
            background: var(--cosmic-gradient);
            border-radius: 25px 25px 0 0;
        }
        
        .header h1 {
            font-size: 2.5rem;
            font-weight: 900;
            background: var(--cosmic-gradient);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            background-clip: text;
            text-shadow: 0 2px 20px rgba(0, 0, 0, 0.3);
            animation: titleShimmer 5s ease-in-out infinite;
            display: flex;
            align-items: center;
            gap: 1rem;
        }
        
        @keyframes titleShimmer {
            0%, 100% { background: var(--cosmic-gradient); -webkit-background-clip: text; -webkit-text-fill-color: transparent; }
            25% { background: var(--neon-blue); -webkit-background-clip: text; -webkit-text-fill-color: transparent; }
            50% { background: var(--neon-pink); -webkit-background-clip: text; -webkit-text-fill-color: transparent; }
            75% { background: var(--neon-green); -webkit-background-clip: text; -webkit-text-fill-color: transparent; }
        }
        
        .header h1 i {
            font-size: 2.2rem;
            animation: dashboardIcon 4s ease-in-out infinite;
        }
        
        @keyframes dashboardIcon {
            0%, 100% { transform: rotate(0deg) scale(1); }
            50% { transform: rotate(10deg) scale(1.1); }
        }
        
        .user-info {
            display: flex;
            align-items: center;
            gap: 1rem;
            color: white;
            font-weight: 600;
            background: rgba(255, 255, 255, 0.1);
            padding: 1rem 1.5rem;
            border-radius: 50px;
            backdrop-filter: blur(15px);
            border: 1px solid var(--glass-border);
            transition: all 0.3s ease;
        }
        
        .user-info:hover {
            background: rgba(255, 255, 255, 0.15);
            transform: translateY(-2px);
            box-shadow: 0 10px 30px rgba(0, 0, 0, 0.2);
        }
        
        .user-avatar {
            width: 50px;
            height: 50px;
            border-radius: 50%;
            background: var(--neon-blue);
            display: flex;
            align-items: center;
            justify-content: center;
            color: white;
            font-size: 1.3rem;
            border: 2px solid rgba(255, 255, 255, 0.3);
            box-shadow: 0 0 20px rgba(0, 212, 255, 0.4);
            position: relative;
            overflow: hidden;
        }
        
        .user-avatar::before {
            content: '';
            position: absolute;
            top: -50%; left: -50%; width: 200%; height: 200%;
            background: linear-gradient(45deg, transparent, rgba(255, 255, 255, 0.3), transparent);
            animation: avatarShine 3s infinite;
        }
        
        @keyframes avatarShine {
            0% { transform: rotate(0deg); }
            100% { transform: rotate(360deg); }
        }
        
        .role-badge {
            background: var(--neon-pink);
            color: white;
            padding: 0.6rem 1.2rem;
            border-radius: 25px;
            font-size: 0.8rem;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 0.8px;
            box-shadow: 0 0 20px rgba(255, 8, 68, 0.4);
            border: 1px solid rgba(255, 255, 255, 0.2);
            animation: badgeGlow 3s ease-in-out infinite;
        }
        
        @keyframes badgeGlow {
            0%, 100% { box-shadow: 0 0 20px rgba(255, 8, 68, 0.4); }
            50% { box-shadow: 0 0 30px rgba(255, 8, 68, 0.7); }
        }
        
        .filter-bar {
            background: var(--glass-bg);
            backdrop-filter: blur(30px);
            border-radius: 25px;
            padding: 2rem;
            box-shadow: 
                0 25px 80px rgba(0, 0, 0, 0.2),
                inset 0 1px 0 rgba(255, 255, 255, 0.1);
            border: 1px solid var(--glass-border);
            margin-bottom: 2rem;
            display: flex;
            gap: 1.5rem;
            flex-wrap: wrap;
            position: relative;
            overflow: hidden;
        }
        
        .filter-bar::before {
            content: '';
            position: absolute;
            top: 0; left: 0; right: 0;
            height: 4px;
            background: var(--cosmic-gradient);
            border-radius: 25px 25px 0 0;
        }
        
        .filter-btn {
            padding: 1rem 2rem;
            border: 2px solid var(--glass-border);
            background: rgba(255, 255, 255, 0.08);
            color: rgba(255, 255, 255, 0.85);
            border-radius: 20px;
            cursor: pointer;
            font-size: 0.95rem;
            font-weight: 600;
            transition: all 0.4s cubic-bezier(0.4, 0, 0.2, 1);
            position: relative;
            overflow: hidden;
            text-transform: uppercase;
            letter-spacing: 0.5px;
            display: flex;
            align-items: center;
            gap: 0.5rem;
        }
        
        .filter-btn::before {
            content: '';
            position: absolute;
            top: 0; left: -100%; width: 100%; height: 100%;
            background: var(--neon-blue);
            transition: all 0.4s ease;
            z-index: -1;
            border-radius: 20px;
        }
        
        .filter-btn:hover::before,
        .filter-btn.active::before {
            left: 0;
        }
        
        .filter-btn:hover,
        .filter-btn.active {
            color: white;
            transform: translateY(-3px) scale(1.02);
            box-shadow: 
                0 15px 40px rgba(0, 212, 255, 0.4),
                0 0 30px rgba(0, 212, 255, 0.3);
            border-color: rgba(0, 212, 255, 0.6);
        }
        
        .feedback-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(400px, 1fr));
            gap: 2rem;
        }
        
        .feedback-card {
            background: var(--glass-bg);
            backdrop-filter: blur(30px);
            border-radius: 25px;
            box-shadow: 
                0 25px 80px rgba(0, 0, 0, 0.2),
                inset 0 1px 0 rgba(255, 255, 255, 0.1);
            border: 1px solid var(--glass-border);
            position: relative;
            overflow: hidden;
            transition: all 0.5s cubic-bezier(0.4, 0, 0.2, 1);
            cursor: pointer;
        }
        
        .feedback-card::before {
            content: '';
            position: absolute;
            top: 0; left: 0; right: 0;
            height: 5px;
            background: var(--cosmic-gradient);
            border-radius: 25px 25px 0 0;
            animation: cardGlow 4s ease-in-out infinite;
        }
        
        .feedback-card::after {
            content: '';
            position: absolute;
            top: -50%; right: -50%;
            width: 100%; height: 100%;
            background: radial-gradient(circle, rgba(255, 255, 255, 0.1) 0%, transparent 70%);
            transform: rotate(45deg);
            transition: all 0.5s ease;
            opacity: 0;
        }
        
        @keyframes cardGlow {
            0%, 100% { opacity: 1; }
            50% { opacity: 0.7; }
        }
        
        .feedback-card:hover {
            transform: translateY(-15px) scale(1.02);
            box-shadow: 
                0 35px 100px rgba(0, 0, 0, 0.3),
                0 0 40px rgba(255, 255, 255, 0.1);
            background: rgba(255, 255, 255, 0.12);
        }
        
        .feedback-card:hover::after {
            opacity: 1;
            top: -25%;
            right: -25%;
        }
        
        .feedback-header {
            padding: 2rem;
            border-bottom: 1px solid var(--glass-border);
            background: rgba(255, 255, 255, 0.05);
            display: flex;
            justify-content: space-between;
            align-items: center;
        }
        
        .rating-display {
            display: flex;
            align-items: center;
            gap: 1rem;
        }
        
        .stars {
            font-size: 1.5rem;
            background: linear-gradient(45deg, #ffd700, #ffed4e, #ffa500);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            background-clip: text;
            filter: drop-shadow(0 0 10px #ffd700);
            animation: starGlow 2s ease-in-out infinite;
        }
        
        @keyframes starGlow {
            0%, 100% { filter: drop-shadow(0 0 10px #ffd700); }
            50% { filter: drop-shadow(0 0 20px #ffa500); }
        }
        
        .rating-number {
            color: white;
            font-weight: 900;
            font-size: 1.2rem;
            text-shadow: 0 2px 10px rgba(0, 0, 0, 0.5);
        }
        
        .feedback-type {
            padding: 0.6rem 1.2rem;
            border-radius: 20px;
            font-size: 0.8rem;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 0.5px;
            border: 2px solid rgba(255, 255, 255, 0.2);
            text-shadow: 0 1px 5px rgba(0, 0, 0, 0.3);
        }
        
        .feedback-type.complaint { 
            background: var(--neon-pink);
            color: white;
            box-shadow: 0 0 20px rgba(255, 8, 68, 0.4);
        }
        .feedback-type.suggestion { 
            background: var(--neon-blue);
            color: white;
            box-shadow: 0 0 20px rgba(0, 212, 255, 0.4);
        }
        .feedback-type.compliment { 
            background: var(--neon-green);
            color: white;
            box-shadow: 0 0 20px rgba(0, 255, 136, 0.4);
        }
        .feedback-type.service { 
            background: var(--neon-orange);
            color: white;
            box-shadow: 0 0 20px rgba(253, 203, 110, 0.4);
        }
        .feedback-type.general { 
            background: var(--neon-purple);
            color: white;
            box-shadow: 0 0 20px rgba(162, 155, 254, 0.4);
        }
        
        .feedback-body {
            padding: 2rem;
            color: white;
        }
        
        .feedback-meta {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 1.5rem;
            font-size: 0.9rem;
            color: rgba(255, 255, 255, 0.8);
        }
        
        .user-name {
            font-weight: 700;
            color: white;
            text-shadow: 0 1px 5px rgba(0, 0, 0, 0.3);
        }
        
        .feedback-text {
            background: rgba(0, 0, 0, 0.2);
            padding: 1.5rem;
            border-radius: 15px;
            margin: 1.5rem 0;
            border-left: 4px solid rgba(0, 212, 255, 0.8);
            font-style: italic;
            line-height: 1.6;
            box-shadow: inset 0 0 20px rgba(0, 0, 0, 0.2);
        }
        
        .admin-response {
            background: rgba(0, 255, 136, 0.1);
            border: 2px solid rgba(0, 255, 136, 0.3);
            border-radius: 15px;
            padding: 1.5rem;
            margin-top: 1.5rem;
            box-shadow: 0 0 20px rgba(0, 255, 136, 0.2);
        }
        
        .admin-response-header {
            font-weight: 700;
            color: #00ff88;
            margin-bottom: 1rem;
            text-shadow: 0 0 10px rgba(0, 255, 136, 0.6);
            display: flex;
            align-items: center;
            gap: 0.5rem;
        }
        
        .feedback-actions {
            display: flex;
            gap: 1rem;
            margin-top: 2rem;
        }
        
        .btn-respond, .btn-resolve, .btn-delete {
            padding: 1rem 2rem;
            border: 2px solid;
            border-radius: 15px;
            cursor: pointer;
            font-weight: 700;
            font-size: 0.9rem;
            transition: all 0.4s cubic-bezier(0.4, 0, 0.2, 1);
            position: relative;
            overflow: hidden;
            text-transform: uppercase;
            letter-spacing: 0.5px;
            display: flex;
            align-items: center;
            gap: 0.5rem;
        }
        
        .btn-respond::before, .btn-resolve::before, .btn-delete::before {
            content: '';
            position: absolute;
            top: 0; left: -100%; width: 100%; height: 100%;
            background: linear-gradient(90deg, transparent, rgba(255, 255, 255, 0.2), transparent);
            transition: all 0.5s ease;
        }
        
        .btn-respond:hover::before, .btn-resolve:hover::before, .btn-delete:hover::before {
            left: 100%;
        }
        
        .btn-respond {
            background: rgba(0, 128, 255, 0.2);
            color: #0080ff;
            border-color: #0080ff;
            box-shadow: 0 0 20px rgba(0, 128, 255, 0.3);
        }
        
        .btn-resolve {
            background: rgba(0, 255, 136, 0.2);
            color: #00ff88;
            border-color: #00ff88;
            box-shadow: 0 0 20px rgba(0, 255, 136, 0.3);
        }
        
        .btn-delete {
            background: rgba(255, 8, 68, 0.2);
            color: #ff0844;
            border-color: #ff0844;
            box-shadow: 0 0 20px rgba(255, 8, 68, 0.3);
        }
        
        .btn-respond:hover, .btn-resolve:hover, .btn-delete:hover {
            transform: translateY(-3px) scale(1.05);
            box-shadow: 0 15px 40px currentColor;
        }
        
        .status-badge {
            padding: 0.6rem 1.2rem;
            border-radius: 20px;
            font-size: 0.8rem;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 0.5px;
            margin-top: 1.5rem;
            display: inline-block;
            border: 2px solid;
            text-shadow: 0 1px 5px rgba(0, 0, 0, 0.3);
        }
        
        .status-pending { 
            background: rgba(253, 203, 110, 0.2);
            color: #fdcb6e;
            border-color: #fdcb6e;
            box-shadow: 0 0 20px rgba(253, 203, 110, 0.3);
        }
        .status-reviewed { 
            background: rgba(0, 128, 255, 0.2);
            color: #0080ff;
            border-color: #0080ff;
            box-shadow: 0 0 20px rgba(0, 128, 255, 0.3);
        }
        .status-resolved { 
            background: rgba(0, 255, 136, 0.2);
            color: #00ff88;
            border-color: #00ff88;
            box-shadow: 0 0 20px rgba(0, 255, 136, 0.3);
        }
        
        .loading-container, .no-data {
            text-align: center;
            padding: 4rem;
            color: white;
            background: var(--glass-bg);
            backdrop-filter: blur(30px);
            border: 1px solid var(--glass-border);
            border-radius: 25px;
            box-shadow: 
                0 25px 80px rgba(0, 0, 0, 0.2),
                inset 0 1px 0 rgba(255, 255, 255, 0.1);
            font-weight: 600;
            text-shadow: 0 2px 10px rgba(0, 0, 0, 0.3);
        }
        
        .loading-spinner {
            font-size: 3rem;
            animation: spin 2s linear infinite;
            margin-bottom: 1rem;
            background: var(--cosmic-gradient);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            background-clip: text;
            filter: drop-shadow(0 0 20px rgba(0, 212, 255, 0.6));
        }
        
        @keyframes spin {
            from { transform: rotate(0deg); }
            to { transform: rotate(360deg); }
        }
        
        @media (max-width: 1024px) {
            .sidebar { width: 280px; }
            .main-content { margin-left: 280px; }
        }
        
        .harmful-content {
            border: 2px solid #ff0844 !important;
            box-shadow: 0 0 20px rgba(255, 8, 68, 0.4) !important;
        }
        
        .harmful-warning {
            background: rgba(255, 8, 68, 0.2);
            border: 1px solid rgba(255, 8, 68, 0.4);
            border-radius: 10px;
            padding: 1rem;
            margin: 1rem 0;
            color: #ff0844;
            font-weight: 600;
            display: flex;
            align-items: center;
            gap: 0.5rem;
        }
        
        @media (max-width: 768px) {
            .sidebar { width: 100%; position: relative; height: auto; }
            .main-content { margin-left: 0; padding: 1rem; }
            .header { flex-direction: column; gap: 1rem; text-align: center; }
            .feedback-grid { grid-template-columns: 1fr; }
            .filter-bar { flex-direction: column; }
        }
    </style>
</head>
<body>
    <div class="dashboard">
        <div class="sidebar">
            <div class="sidebar-header">
                <h2><i class="fas fa-rocket"></i> Command Center</h2>
            </div>
            <ul>
                <li><a href="${pageContext.request.contextPath}/jsp/admin-dashboard.jsp"><i class="fas fa-chart-pie"></i> Dashboard</a></li>
                <li><a href="${pageContext.request.contextPath}/jsp/user-management.jsp"><i class="fas fa-users-cog"></i> User Management</a></li>
                <li><a href="${pageContext.request.contextPath}/jsp/bus-info.jsp"><i class="fas fa-bus-alt"></i> Fleet Management</a></li>
                <li><a href="${pageContext.request.contextPath}/jsp/schedule-management.jsp"><i class="fas fa-route"></i> Route Planning</a></li>
                <li><a href="${pageContext.request.contextPath}/jsp/admin-feedback.jsp" class="active"><i class="fas fa-comment-dots"></i> Feedback Center</a></li>
                <li><a href="${pageContext.request.contextPath}/jsp/booking.jsp"><i class="fas fa-clipboard-list"></i> Booking Analytics</a></li>
                <li><a href="${pageContext.request.contextPath}/jsp/reports-insights.jsp"><i class="fas fa-chart-line"></i> Reports & Insights</a></li>
                <li><a href="${pageContext.request.contextPath}/jsp/system-settings.jsp"><i class="fas fa-cog"></i> System Settings</a></li>
            </ul>
        </div>
        
        <div class="main-content">
            <div class="header">
                <h1><i class="fas fa-headset"></i> Feedback Center</h1>
                <div class="user-info">
                    <div class="user-avatar">
                        <%= session.getAttribute("userFullName") != null ? session.getAttribute("userFullName").toString().charAt(0) : "A" %>
                    </div>
                    <div class="user-details">
                        <span>Welcome, <%= session.getAttribute("userFullName") %></span>
                        <span class="role-badge">Administrator</span>
                    </div>
                </div>
            </div>
            
            <div class="filter-bar">
                <button class="filter-btn active" data-filter="all">
                    <i class="fas fa-globe"></i> All Feedback
                </button>
                <button class="filter-btn" data-filter="pending">
                    <i class="fas fa-clock"></i> Pending
                </button>
                <button class="filter-btn" data-filter="reviewed">
                    <i class="fas fa-eye"></i> Reviewed
                </button>
                <button class="filter-btn" data-filter="resolved">
                    <i class="fas fa-check-circle"></i> Resolved
                </button>
            </div>
            
            <div class="feedback-grid" id="feedbackGrid">
                <div class="loading-container">
                    <i class="fas fa-satellite loading-spinner"></i>
                    <p>Loading customer feedback...</p>
                </div>
            </div>
        </div>
    </div>

<script>
    let allFeedback = [];
    let currentFilter = 'all';
    
    document.addEventListener('DOMContentLoaded', function() {
        loadFeedback();
        
        document.querySelectorAll('.filter-btn').forEach(btn => {
            btn.addEventListener('click', function() {
                document.querySelectorAll('.filter-btn').forEach(b => b.classList.remove('active'));
                this.classList.add('active');
                currentFilter = this.dataset.filter;
                filterFeedback();
            });
        });
    });
    
    function loadFeedback() {
        console.log('Loading feedback...');
        fetch('${pageContext.request.contextPath}/get-feedback')
            .then(response => {
                console.log('Response status:', response.status);
                return response.json();
            })
            .then(data => {
                console.log('Received data:', data);
                allFeedback = data.feedback || [];
                console.log('Total feedback items:', allFeedback.length);
                filterFeedback();
            })
            .catch(error => {
                console.error('Error:', error);
                document.getElementById('feedbackGrid').innerHTML = 
                    '<div class="no-data"><i class="fas fa-exclamation-triangle"></i><p>Failed to load feedback data</p></div>';
            });
    }
    
    function filterFeedback() {
        let filteredFeedback = allFeedback;
        if (currentFilter !== 'all') {
            filteredFeedback = allFeedback.filter(feedback => feedback.status === currentFilter);
        }
        displayFeedback(filteredFeedback);
    }
    
    function displayFeedback(feedback) {
        const feedbackGrid = document.getElementById('feedbackGrid');
        
        if (!feedback || feedback.length === 0) {
            feedbackGrid.innerHTML = '<div class="no-data"><i class="fas fa-inbox"></i><p>No feedback found</p></div>';
            return;
        }
        
        let html = '';
        feedback.forEach(item => {
            const stars = '★'.repeat(item.rating) + '☆'.repeat(5 - item.rating);
            const date = new Date(item.createdAt).toLocaleDateString();
            const bookingInfo = (item.bookingId && item.bookingId > 0) ? 
                '<p><strong>Booking ID:</strong> #' + item.bookingId + '</p>' : '';
            
            const isHarmful = item.isHarmful || false;
            const harmfulReason = item.harmfulReason || '';
            const harmfulWarning = isHarmful ? 
                '<div class="harmful-warning"><i class="fas fa-exclamation-triangle"></i> <strong>Potentially Harmful Content:</strong> ' + harmfulReason + '</div>' : '';
            
            html += '<div class="feedback-card' + (isHarmful ? ' harmful-content' : '') + '">' +
                '<div class="feedback-header">' +
                    '<div class="rating-display">' +
                        '<span class="stars">' + stars + '</span>' +
                        '<span class="rating-number">' + item.rating + '/5</span>' +
                    '</div>' +
                    '<span class="feedback-type ' + (item.feedbackType || 'general').toLowerCase() + '">' + (item.feedbackType || 'General') + '</span>' +
                '</div>' +
                '<div class="feedback-body">' +
                    '<div class="feedback-meta">' +
                        '<div class="user-name">👤 ' + (item.userName || 'Anonymous') + '</div>' +
                        '<div>📅 ' + date + '</div>' +
                    '</div>' +
                    bookingInfo +
                    '<div class="feedback-text">' + (item.feedbackText || 'No feedback text') + '</div>' +
                    harmfulWarning +
                    (item.adminResponse ? 
                        '<div class="admin-response">' +
                            '<div class="admin-response-header"><i class="fas fa-user-shield"></i> Admin Response</div>' +
                            '<div>' + item.adminResponse + '</div>' +
                            '<small>Response Date: ' + (item.responseDate ? new Date(item.responseDate).toLocaleDateString() : 'N/A') + '</small>' +
                        '</div>' : '') +
                    '<div class="feedback-actions">' +
                        '<button onclick="respondToFeedback(' + item.id + ')" class="btn-respond">' +
                            '<i class="fas fa-reply"></i> Respond' +
                        '</button>' +
                        '<button onclick="markAsResolved(' + item.id + ')" class="btn-resolve">' +
                            '<i class="fas fa-check"></i> Resolve' +
                        '</button>' +
                        '<button onclick="deleteFeedback(' + item.id + ')" class="btn-delete">' +
                            '<i class="fas fa-trash"></i> Delete' +
                        '</button>' +
                    '</div>' +
                    '<div class="status-badge status-' + (item.status || 'pending') + '">' + (item.status || 'pending').toUpperCase() + '</div>' +
                '</div>' +
            '</div>';
        });
        
        feedbackGrid.innerHTML = html;
    }
    
    function respondToFeedback(feedbackId) {
        const response = prompt("Enter your response:");
        if (response && response.trim()) {
            fetch('${pageContext.request.contextPath}/respond-feedback', {
                method: 'POST',
                headers: {'Content-Type': 'application/x-www-form-urlencoded'},
                body: 'action=respond&feedbackId=' + feedbackId + '&adminResponse=' + encodeURIComponent(response)
            })
            .then(response => response.json())
            .then(data => {
                if (data.success) {
                    alert('✅ Response sent successfully!');
                    location.reload();
                } else {
                    alert('❌ Failed to send response: ' + (data.message || 'Unknown error'));
                }
            })
            .catch(error => {
                console.error('Error:', error);
                alert('❌ Failed to send response');
            });
        }
    }
    
    function markAsResolved(feedbackId) {
        if (confirm('Mark this feedback as resolved?')) {
            fetch('${pageContext.request.contextPath}/respond-feedback', {
                method: 'POST',
                headers: {'Content-Type': 'application/x-www-form-urlencoded'},
                body: 'action=resolve&feedbackId=' + feedbackId
            })
            .then(response => response.json())
            .then(data => {
                if (data.success) {
                    alert('✅ Feedback marked as resolved!');
                    location.reload();
                } else {
                    alert('❌ Failed to mark as resolved: ' + (data.message || 'Unknown error'));
                }
            })
            .catch(error => {
                console.error('Error:', error);
                alert('❌ Failed to mark as resolved');
            });
        }
    }
    
    function deleteFeedback(feedbackId) {
        if (confirm('Are you sure you want to delete this feedback?\n\nThis action cannot be undone and should only be used for harmful or inappropriate content.')) {
            fetch('${pageContext.request.contextPath}/respond-feedback', {
                method: 'POST',
                headers: {'Content-Type': 'application/x-www-form-urlencoded'},
                body: 'action=delete&feedbackId=' + feedbackId
            })
            .then(response => response.json())
            .then(data => {
                if (data.success) {
                    alert('✅ Harmful feedback deleted successfully!');
                    location.reload();
                } else {
                    alert('❌ Failed to delete feedback: ' + (data.message || 'Unknown error'));
                }
            })
            .catch(error => {
                console.error('Error:', error);
                alert('❌ Failed to delete feedback');
            });
        }
    }
</script>
</body>
</html>