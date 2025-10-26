<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="dao.UserDAO, model.User, java.util.List" %>
<%
    String userRole = (String) session.getAttribute("userRole");
    if (session.getAttribute("loggedInUser") == null || !"admin".equals(userRole)) {
        response.sendRedirect(request.getContextPath() + "/jsp/login.jsp");
        return;
    }

    // Load users directly from DAO
    UserDAO userDAO = new UserDAO();
    List<User> users = userDAO.getAllUsers();
%>
<!DOCTYPE html>
<html>
<head>
    <title>User Management - Admin Dashboard</title>
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <%@ include file="includes/admin-styles.jsp" %>
    <style>
        :root {
            --primary: #4299e1;
            --primary-dark: #3182ce;
            --secondary: #718096;
            --success: #48bb78;
            --warning: #ed8936;
            --danger: #f56565;
            --white: #ffffff;
            --gray-50: #f7fafc;
            --gray-100: #edf2f7;
            --gray-200: #e2e8f0;
            --gray-300: #cbd5e0;
            --gray-600: #718096;
            --gray-800: #2d3748;
            --glass-bg: rgba(255, 255, 255, 0.9);
            --glass-border: rgba(255, 255, 255, 0.2);
        }
        * { margin: 0; padding: 0; box-sizing: border-box; }

        body {
            font-family: 'Inter', -apple-system, BlinkMacSystemFont, sans-serif;
            background: linear-gradient(rgba(0,0,0,0.5), rgba(0,0,0,0.7)), 
                        url('https://images.unsplash.com/photo-1486406146926-c627a92ad1ab?ixlib=rb-4.0.3&auto=format&fit=crop&w=2070&q=80') center/cover fixed;
            min-height: 100vh;
            color: #2d3748;
            position: relative;
        }
        
        body::before {
            content: '';
            position: fixed;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background: linear-gradient(45deg, rgba(74, 144, 226, 0.1) 0%, rgba(80, 200, 120, 0.1) 100%);
            pointer-events: none;
            z-index: 1;
        }
        
        /* Navbar Styles */
        .navbar {
            background: rgba(255, 255, 255, 0.95);
            backdrop-filter: blur(10px);
            border-bottom: 1px solid var(--gray-200);
            padding: 1rem 0;
            position: sticky;
            top: 0;
            z-index: 1000;
            box-shadow: 0 1px 3px rgba(0, 0, 0, 0.1);
        }
        
        .nav-container {
            max-width: 1400px;
            margin: 0 auto;
            padding: 0 2rem;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }
        
        .nav-brand {
            display: flex;
            align-items: center;
            gap: 0.75rem;
            font-size: 1.5rem;
            font-weight: 700;
            color: var(--primary);
            text-decoration: none;
        }
        
        .nav-menu {
            display: flex;
            list-style: none;
            gap: 1.5rem;
            align-items: center;
        }
        
        .nav-link {
            color: var(--gray-600);
            text-decoration: none;
            font-weight: 500;
            padding: 0.5rem 1rem;
            border-radius: 6px;
            transition: all 0.2s;
            font-size: 0.9rem;
        }
        
        .nav-link:hover, .nav-link.active {
            color: var(--primary);
            background: rgba(30, 64, 175, 0.1);
        }
        
        .user-menu {
            display: flex;
            align-items: center;
            gap: 1rem;
        }
        
        .user-avatar {
            width: 40px;
            height: 40px;
            border-radius: 50%;
            background: var(--primary);
            display: flex;
            align-items: center;
            justify-content: center;
            color: var(--white);
            font-weight: 600;
        }
        
        .user-info {
            display: flex;
            flex-direction: column;
        }
        
        .user-name {
            font-weight: 600;
            color: var(--gray-800);
        }
        
        .user-role {
            font-size: 0.75rem;
            color: var(--gray-600);
            text-transform: uppercase;
        }
        
        .btn {
            padding: 0.5rem 1rem;
            border: none;
            border-radius: 6px;
            cursor: pointer;
            font-weight: 500;
            text-decoration: none;
            display: inline-flex;
            align-items: center;
            gap: 0.5rem;
            transition: all 0.2s;
            font-size: 0.875rem;
            color: #0abde3;

        }
        
        .btn-sm {
            padding: 0.375rem 0.75rem;
            font-size: 0.75rem;
        }
        
        .btn-danger {
            background: var(--danger);
            color: white;
        }
        
        .btn-danger:hover {
            background: #dc2626;
        }
        
        .decorative-element {
            position: fixed;
            border-radius: 50%;
            background: linear-gradient(45deg, rgba(74, 144, 226, 0.15), rgba(80, 200, 120, 0.15));
            animation: float 8s ease-in-out infinite;
            pointer-events: none;
            z-index: 1;
        }
        
        .decorative-element:nth-child(1) {
            width: 120px;
            height: 120px;
            top: 15%;
            right: 10%;
            animation-delay: 0s;
        }
        
        .decorative-element:nth-child(2) {
            width: 80px;
            height: 80px;
            bottom: 25%;
            left: 8%;
            animation-delay: 3s;
        }
        
        .decorative-element:nth-child(3) {
            width: 100px;
            height: 100px;
            top: 60%;
            right: 5%;
            animation-delay: 6s;
        }
        
        @keyframes float {
            0%, 100% { transform: translateY(0px) rotate(0deg); opacity: 0.7; }
            50% { transform: translateY(-30px) rotate(180deg); opacity: 1; }
        }
        


        .dashboard {
            display: flex;
            min-height: 100vh;
            position: relative;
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
            width: 100%;
            max-width: 1400px;
            margin: 0 auto;
            padding: 2rem;
            min-height: 100vh;
            position: relative;
            z-index: 2;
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
        
        .header h1 i {
            font-size: 2.2rem;
            animation: userIcon 4s ease-in-out infinite;
        }
        
        @keyframes userIcon {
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
        }

        .logout-btn {
            background: var(--neon-orange);
            color: white;
            padding: 0.75rem 1.5rem;
            border-radius: 25px;
            text-decoration: none;
            font-weight: 600;
            transition: all 0.3s ease;
            border: 1px solid rgba(255, 255, 255, 0.2);
            box-shadow: 0 0 20px rgba(253, 203, 110, 0.3);
            display: flex;
            align-items: center;
            gap: 0.5rem;
        }

        .logout-btn:hover {
            transform: translateY(-3px) scale(1.05);
            box-shadow: 0 15px 40px rgba(253, 203, 110, 0.5);
            background: var(--neon-pink);
        }

        .stats-section {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
            gap: 1.5rem;
            margin-bottom: 2rem;
        }

        .stat-card {
            background: var(--white);
            border-radius: 12px;
            padding: 2rem;
            box-shadow: 0 4px 20px rgba(0, 0, 0, 0.08);
            border: 1px solid var(--gray-200);
            text-align: center;
            transition: all 0.3s ease;
        }
        
        .stat-card:hover {
            transform: translateY(-8px) scale(1.02);
            box-shadow: 
                0 35px 100px rgba(0, 0, 0, 0.3),
                0 0 40px rgba(255, 255, 255, 0.1);
            background: rgba(255, 255, 255, 0.12);
        }

        .stat-card::before {
            content: '';
            position: absolute;
            top: 0; left: 0; right: 0;
            height: 4px;
            border-radius: 20px 20px 0 0;
            animation: cardGlow 4s ease-in-out infinite;
        }

        .stat-card.total::before { 
            background: var(--neon-blue);
            box-shadow: 0 0 15px rgba(0, 212, 255, 0.6);
        }
        .stat-card.admin::before { 
            background: var(--neon-pink);
            box-shadow: 0 0 15px rgba(255, 8, 68, 0.6);
        }
        .stat-card.passenger::before { 
            background: var(--neon-green);
            box-shadow: 0 0 15px rgba(0, 255, 136, 0.6);
        }
        .stat-card.staff::before { 
            background: var(--neon-orange);
            box-shadow: 0 0 15px rgba(253, 203, 110, 0.6);
        }

        .stat-number {
            font-size: 2.5rem;
            font-weight: 900;
            color: white;
            margin: 1rem 0;
            text-shadow: 0 2px 20px rgba(0, 0, 0, 0.5);
            background: var(--cosmic-gradient);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            background-clip: text;
            animation: numberPulse 3s ease-in-out infinite;
        }

        .stat-label {
            color: rgba(255, 255, 255, 0.9);
            font-weight: 700;
            font-size: 0.85rem;
            text-transform: uppercase;
            letter-spacing: 1px;
            text-shadow: 0 1px 10px rgba(0, 0, 0, 0.3);
        }

        .actions-section {
            background: rgba(255, 255, 255, 0.95);
            backdrop-filter: blur(15px);
            border-radius: 15px;
            padding: 2rem;
            box-shadow: 0 8px 30px rgba(0, 0, 0, 0.15);
            border: 1px solid rgba(255, 255, 255, 0.3);
            margin-bottom: 2rem;
            position: relative;
            overflow: hidden;
        }
        
        .actions-section::before {
            content: '';
            position: absolute;
            top: 0;
            left: -100%;
            width: 100%;
            height: 100%;
            background: linear-gradient(90deg, transparent, rgba(74, 144, 226, 0.05), transparent);
            transition: left 0.8s;
        }
        
        .actions-section:hover::before {
            left: 100%;
        }

        .actions-section::before {
            content: '';
            position: absolute;
            top: 0; left: 0; right: 0;
            height: 4px;
            background: var(--cosmic-gradient);
            border-radius: 25px 25px 0 0;
        }

        .actions-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 2rem;
        }

        .actions-header h2 {
            color: var(--gray-800);
            font-size: 1.8rem;
            font-weight: 800;
            display: flex;
            align-items: center;
            gap: 0.75rem;
        }
        
        .actions-header h2 i {
            background: var(--neon-green);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            background-clip: text;
        }

        .add-user-btn {
            background: var(--primary);
            color: white;
            border: none;
            padding: 1rem 2rem;
            border-radius: 8px;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s ease;
            display: flex;
            align-items: center;
            gap: 0.75rem;
            font-size: 1rem;
        }

        .add-user-btn:hover {
            background: var(--primary-dark);
            transform: translateY(-2px);
        }

        .search-filter {
            display: flex;
            gap: 1.5rem;
            margin-bottom: 2rem;
            flex-wrap: wrap;
        }

        .search-box {
            flex: 1;
            min-width: 300px;
            position: relative;
        }

        .search-box input {
            width: 100%;
            padding: 1rem 1.5rem 1rem 3.5rem;
            border: 2px solid rgba(255, 255, 255, 0.3);
            border-radius: 25px;
            font-size: 1rem;
            background: rgba(255, 255, 255, 0.1);
            backdrop-filter: blur(15px);
            color: white;
            transition: all 0.3s ease;
        }
        
        .search-box input::placeholder {
            color: rgba(255, 255, 255, 0.7);
        }

        .search-box input:focus {
            outline: none;
            border-color: #00d4ff;
            background: rgba(255, 255, 255, 0.15);
            box-shadow: 0 0 25px rgba(0, 212, 255, 0.4);
            transform: translateY(-2px);
        }

        .search-box i {
            position: absolute;
            left: 1.25rem;
            top: 50%;
            transform: translateY(-50%);
            color: rgba(255, 255, 255, 0.7);
            font-size: 1.1rem;
        }

        .filter-select {
            padding: 1rem 1.5rem;
            border: 2px solid rgba(255, 255, 255, 0.3);
            border-radius: 25px;
            font-size: 1rem;
            background: rgba(255, 255, 255, 0.1);
            backdrop-filter: blur(15px);
            color: white;
            cursor: pointer;
            transition: all 0.3s ease;
            min-width: 180px;
        }
        
        .filter-select option {
            background: rgba(0, 0, 0, 0.9);
            color: white;
        }

        .filter-select:focus {
            outline: none;
            border-color: #00d4ff;
            background: rgba(255, 255, 255, 0.15);
            box-shadow: 0 0 25px rgba(0, 212, 255, 0.4);
            transform: translateY(-2px);
        }

        .users-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(220px, 1fr));
            gap: 1rem;
            padding: 0;
        }
        
        .user-card {
            background: linear-gradient(135deg, #e3f0ff 0%, #f8faff 100%);
            border-radius: 16px;
            padding: 1.2rem 1rem 1rem 1rem;
            box-shadow: 0 6px 24px rgba(67, 97, 238, 0.08);
            border: 1px solid #e0e7ef;
            text-align: center;
            color: #222;
            transition: box-shadow 0.3s, transform 0.3s;
            position: relative;
            margin-bottom: 1.2rem;
            overflow: hidden;
        }
        
        .user-card::before {
            content: '';
            position: absolute;
            top: 0;
            left: -100%;
            width: 100%;
            height: 100%;
            background: linear-gradient(90deg, transparent, rgba(74, 144, 226, 0.1), transparent);
            transition: left 0.5s;
        }
        

        
        .user-card.admin {
            border-image: linear-gradient(145deg, rgba(255, 8, 68, 0.3), rgba(255, 177, 153, 0.2)) 1;
        }
        
        .user-card.passenger {
            border-image: linear-gradient(145deg, rgba(0, 212, 255, 0.3), rgba(9, 9, 121, 0.2)) 1;
        }
        
        .user-card.staff {
            border-image: linear-gradient(145deg, rgba(0, 255, 136, 0.3), rgba(0, 180, 219, 0.2)) 1;
        }
        
        .user-card:hover {
            box-shadow: 0 12px 32px rgba(67, 97, 238, 0.18);
            transform: translateY(-4px) scale(1.03);
        }
        
        .user-card:hover::before {
            left: 100%;
        }
        
        .user-card:hover::before {
            opacity: 1;
        }
        
        .user-card:hover::after {
            transform: scale(1);
        }
        
        @keyframes holographicBorder {
            0% { transform: rotate(0deg); }
            100% { transform: rotate(360deg); }
        }
        
        .user-avatar {
            width: 54px;
            height: 54px;
            border-radius: 50%;
            background: linear-gradient(135deg, #4299e1 0%, #3182ce 100%);
            color: #fff;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 2rem;
            margin: 0 auto 0.7rem auto;
            box-shadow: 0 2px 8px rgba(67, 97, 238, 0.12);
        }
        
        .user-avatar.admin {
            background: gold;
        }
        
        .user-avatar.passenger {
            background: var(--primary);
        }
        
        .user-avatar.staff {
            background: var(--success);
        }
        
        .user-card:hover .user-avatar {
            transform: scale(1.1);
        }
        
        @keyframes avatarRotate {
            0% { transform: rotate(0deg); }
            100% { transform: rotate(360deg); }
        }
        
        .user-info {
            margin-bottom: 0.5rem;
            position: relative;
        }
        
        .user-name {
            font-size: 0.95rem;
            font-weight: 700;
            color: var(--gray-800);
            margin-bottom: 0.4rem;
            letter-spacing: 0.2px;
            white-space: nowrap;
            overflow: hidden;
            text-overflow: ellipsis;
        }
        
        .user-name::after {
            content: '';
            position: absolute;
            bottom: -4px; left: 50%;
            width: 0; height: 2px;
            background: var(--cosmic-gradient);
            transform: translateX(-50%);
            transition: width 0.4s ease;
            border-radius: 2px;
        }
        
        .user-card:hover .user-name::after {
            width: 100%;
        }
        
        .user-username {
            font-size: 0.75rem;
            color: black;
            margin-bottom: 0.4rem;
            font-weight: 500;
            letter-spacing: 0.1px;
            white-space: nowrap;
            overflow: hidden;
            text-overflow: ellipsis;
        }
        
        .user-email {
            font-size: 0.65rem;
            color: rgba(255, 255, 255, 0.8);
            margin-bottom: 0.75rem;
            font-weight: 400;
            padding: 0.3rem 0.5rem;
            background: black;
            border-radius: 10px;
            backdrop-filter: blur(10px);
            border: 1px solid rgba(255, 255, 255, 0.1);
            white-space: nowrap;
            overflow: hidden;
            text-overflow: ellipsis;
        }
        
        .user-details {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 2rem;
            padding: 1.25rem;
            background: linear-gradient(145deg, rgba(255, 255, 255, 0.08), rgba(255, 255, 255, 0.02));
            border-radius: 20px;
            backdrop-filter: blur(15px);
            border: 1px solid rgba(255, 255, 255, 0.1);
            position: relative;
            overflow: hidden;
        }
        
        .user-details::before {
            content: '';
            position: absolute;
            top: 0; left: -100%; width: 100%; height: 100%;
            background: linear-gradient(90deg, transparent, rgba(255, 255, 255, 0.1), transparent);
            transition: left 0.6s ease;
        }
        
        .user-card:hover .user-details::before {
            left: 100%;
        }
        
        .user-id {
            font-size: 0.85rem;
            color: black;
            text-transform: uppercase;
            letter-spacing: 1px;
            font-weight: 600;
            padding: 0.25rem 0.75rem;
            background: rgba(255, 255, 255, 0.1);
            border-radius: 12px;
            border: 1px solid rgba(255, 255, 255, 0.15);
        }
        
        .user-date {
            font-size: 0.85rem;
            color: black;
            font-weight: 500;
            padding: 0.25rem 0.75rem;
            background: rgba(255, 255, 255, 0.1);
            border-radius: 12px;
            border: 1px solid rgba(255, 255, 255, 0.15);
        }

        .role-tag {
            padding: 0.3rem 0.75rem;
            border-radius: 15px;
            font-size: 0.6rem;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 0.5px;
            border: 2px solid transparent;
            backdrop-filter: blur(15px);
            display: inline-block;
            margin-bottom: 0.75rem;
            position: relative;
            overflow: hidden;
            transition: all 0.4s ease;
        }
        
        .role-tag::before {
            content: '';
            position: absolute;
            top: 0; left: -100%; width: 100%; height: 100%;
            background: linear-gradient(90deg, transparent, rgba(255, 255, 255, 0.2), transparent);
            transition: left 0.6s ease;
        }
        
        .user-card:hover .role-tag::before {
            left: 100%;
        }

        .role-admin { 
            background: rgba(245, 101, 101, 0.1);
            color: yellowgreen;
            border-color: gold;
        }
        .role-passenger { 
            background: rgba(66, 153, 225, 0.1);
            color: var(--primary);
            border-color: var(--primary);
        }
        .role-staff { 
            background: rgba(72, 187, 120, 0.1);
            color: var(--success);
            border-color: var(--success);
        }

        .card-actions {
            display: flex;
            gap: 0.5rem;
            justify-content: center;
            margin-top: 0.5rem;
        }

        .btn-edit, .btn-delete {
            flex: 1;
            padding: 0.5rem 0.75rem;
            border: 2px solid transparent;
            border-radius: 12px;
            cursor: pointer;
            font-size: 0.65rem;
            font-weight: 700;
            transition: all 0.5s cubic-bezier(0.23, 1, 0.32, 1);
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 0.4rem;
            backdrop-filter: blur(20px);
            position: relative;
            overflow: hidden;
            text-transform: uppercase;
            letter-spacing: 0.2px;
        }
        
        .btn-edit::before, .btn-delete::before {
            content: '';
            position: absolute;
            top: 0; left: -100%; width: 100%; height: 100%;
            background: linear-gradient(90deg, transparent, rgba(255, 255, 255, 0.2), transparent);
            transition: left 0.6s ease;
        }
        
        .btn-edit:hover::before, .btn-delete:hover::before {
            left: 100%;
        }

        .btn-edit {
            background: var(--primary);
            color: white;
            border-color: var(--primary);
        }

        .btn-edit:hover {
            background: var(--primary-dark);
            transform: translateY(-2px);
        }

        .btn-delete {
            background: var(--danger);
            color: white;
            border-color: var(--danger);
        }

        .btn-delete:hover {
            background: #e53e3e;
            transform: translateY(-2px);
        }
        
        /* Edit Modal Styles */
        .modal {
            display: none;
            position: fixed;
            z-index: 2000;
            left: 0;
            top: 0;
            width: 100%;
            height: 100%;
            background:
        ;
            backdrop-filter: blur(10px);
        }
        
        .modal-content {
            background: var(--glass-bg);
            backdrop-filter: blur(30px);
            margin: 5% auto;
            padding: 1.2rem 1.5rem;
            border: 1px solid var(--glass-border);
            border-radius: 16px;
            width: 100%;
            max-width: 340px;
            position: relative;
            animation: modalSlideIn 0.3s ease-out;
        }
        
        @keyframes modalSlideIn {
            from {
                opacity: 0;
                transform: translateY(-50px) scale(0.9);
            }
            to {
                opacity: 1;
                transform: translateY(0) scale(1);
            }
        }
        
        .modal-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 2rem;
            padding-bottom: 1rem;
            border-bottom: 1px solid var(--glass-border);
        }
        
        .modal-title {
            color: white;
            font-size: 1.5rem;
            font-weight: 700;
        }
        
        .close-btn {
            background: none;
            border: none;
            color: rgba(255, 255, 255, 0.7);
            font-size: 1.5rem;
            cursor: pointer;
            padding: 0.5rem;
            border-radius: 50%;
            transition: all 0.3s ease;
        }
        
        .close-btn:hover {
            background: rgba(255, 255, 255, 0.1);
            color: white;
        }
        
        .form-group {
            margin-bottom: 1.5rem;
        }
        
        .form-group label {
            display: block;
            color: black;
            font-weight: 600;
            margin-bottom: 0.5rem;
        }
        
        .form-group input,
        .form-group select {
            width: 100%;
            padding: 0.5rem 0.8rem;
            border: 2px solid rgba(255, 255, 255, 0.3);
            border-radius: 10px;
            background: rgba(255, 255, 255, 0.1);
            backdrop-filter: blur(10px);
            color: black;
            font-size: 0.95rem;
            transition: all 0.3s ease;
        }
        
        .form-group input:focus,
        .form-group select:focus {
            outline: none;
            border-color: #00d4ff;
            background: rgba(255, 255, 255, 0.15);
            box-shadow: 0 0 25px rgba(0, 212, 255, 0.4);
        }
        
        .modal-actions {
            display: flex;
            gap: 1rem;
            justify-content: flex-end;
            margin-top: 2rem;
        }
        
        .btn-save, .btn-cancel {
            padding: 1rem 2rem;
            border: none;
            border-radius: 15px;
            cursor: pointer;
            font-weight: 600;
            transition: all 0.3s ease;
        }
        
        .btn-save {
            background: greenyellow;
            color: rebeccapurple;
        }
        
        .btn-cancel {
            background: rgba(255, 255, 255, 0.1);
            color: ;
            border: 1px solid var(--glass-border);
        }

        @keyframes headerGlow {
            0%, 100% { opacity: 1; }
            50% { opacity: 0.7; }
        }
        
        @keyframes iconPulse {
            0%, 100% { transform: scale(1); }
            50% { transform: scale(1.1); }
        }
        
        @keyframes titleShimmer {
            0%, 100% { background: var(--cosmic-gradient); -webkit-background-clip: text; -webkit-text-fill-color: transparent; }
            25% { background: var(--neon-blue); -webkit-background-clip: text; -webkit-text-fill-color: transparent; }
            50% { background: var(--neon-pink); -webkit-background-clip: text; -webkit-text-fill-color: transparent; }
            75% { background: var(--neon-green); -webkit-background-clip: text; -webkit-text-fill-color: transparent; }
        }
        
        @keyframes cardGlow {
            0%, 100% { opacity: 1; }
            50% { opacity: 0.7; }
        }
        
        @keyframes numberPulse {
            0%, 100% { transform: scale(1); }
            50% { transform: scale(1.05); }
        }
        
        @media (max-width: 1024px) {
            .sidebar {
                width: 280px;
            }
            
            .main-content {
                margin-left: 280px;
            }
        }
        
        @media (max-width: 768px) {
            .sidebar {
                width: 100%;
                position: relative;
                height: auto;
            }
            
            .main-content {
                margin-left: 0;
                padding: 1rem;
            }
            
            .header {
                flex-direction: column;
                gap: 1rem;
                text-align: center;
            }
            
            .stats-section {
                grid-template-columns: repeat(2, 1fr);
            }
            
            .search-filter {
                flex-direction: column;
            }
            
            .users-grid {
                grid-template-columns: 1fr;
            }
        }
        
        @media (max-width: 480px) {
            .stats-section {
                grid-template-columns: 1fr;
            }
        }
    </style>
</head>
<body>
    <div class="decorative-element"></div>
    <div class="decorative-element"></div>
    <div class="decorative-element"></div>
    
    <%@ include file="includes/admin-navbar.jsp" %>

    <main class="main-content">
        <div class="page-header">
            <h1 class="page-title">User Management</h1>
            <p class="page-subtitle">Manage system users and access permissions</p>
        </div>

        <div class="content-card">
            <div class="card-header">
                <h2 class="card-title">User Statistics</h2>
            </div>
            <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(200px, 1fr)); gap: 1rem; margin-bottom: 2rem;">
                <div style="text-align: center; padding: 1rem; background: var(--gray-50); border-radius: 8px;">
                    <div style="font-size: 2rem; font-weight: 700; color: var(--primary);"><%= users.size() %></div>
                    <div style="color: var(--gray-600); font-weight: 500;">Total Users</div>
                </div>
                <div style="text-align: center; padding: 1rem; background: var(--gray-50); border-radius: 8px;">
                    <div style="font-size: 2rem; font-weight: 700; color: var(--danger);"><%= users.stream().mapToInt(u -> "admin".equals(u.getRole()) ? 1 : 0).sum() %></div>
                    <div style="color: var(--gray-600); font-weight: 500;">Administrators</div>
                </div>
                <div style="text-align: center; padding: 1rem; background: var(--gray-50); border-radius: 8px;">
                    <div style="font-size: 2rem; font-weight: 700; color: var(--success);"><%= users.stream().mapToInt(u -> "passenger".equals(u.getRole()) ? 1 : 0).sum() %></div>
                    <div style="color: var(--gray-600); font-weight: 500;">Passengers</div>
                </div>
                <div style="text-align: center; padding: 1rem; background: var(--gray-50); border-radius: 8px;">
                    <div style="font-size: 2rem; font-weight: 700; color: var(--warning);"><%= users.stream().mapToInt(u -> "staff".equals(u.getRole()) ? 1 : 0).sum() %></div>
                    <div style="color: var(--gray-600); font-weight: 500;">Staff Members</div>
                </div>
            </div>
        </div>

        <div class="actions-section">
            <div class="actions-header">
                <h2><i class="fas fa-users-gear"></i> User Operations</h2>
                <div style="display: flex; gap: 1rem;">
                    <button class="add-user-btn" id="addUserBtn">
                        <i class="fas fa-user-plus"></i> Deploy New User
                    </button>
                    <button onclick="alert('JavaScript is working!')" style="padding: 1rem; background: #ff6b6b; color: white; border: none; border-radius: 15px;">
                        Test JS
                    </button>
                    <button onclick="debugCards()" style="padding: 1rem; background: #4ecdc4; color: white; border: none; border-radius: 15px;">
                        Debug Cards
                    </button>
                </div>
            </div>

            <div class="search-filter">
                <div class="search-box">
                    <i class="fas fa-satellite-dish"></i>
                    <input type="text" id="searchInput" placeholder="Scan user database by name, username, or email...">
                </div>
                <select class="filter-select" id="roleFilter">
                    <option value="">All Access Levels</option>
                    <option value="admin">System Administrator</option>
                    <option value="passenger">Passenger</option>
                    <option value="staff">Operations Staff</option>
                </select>
            </div>
        </div>

        <div class="users-grid" id="usersGrid">
            <% for (User user : users) { %>
            <div class="user-card <%= user.getRole() != null ? user.getRole() : "passenger" %>" 
                 data-user-id="<%= user.getId() %>" 
                 data-username="<%= user.getUsername() != null ? user.getUsername() : "unknown" %>" 
                 data-fullname="<%= user.getFullName() != null ? user.getFullName() : "Unknown User" %>" 
                 data-email="<%= user.getEmail() != null ? user.getEmail() : "no-email" %>" 
                 data-role="<%= user.getRole() != null ? user.getRole() : "passenger" %>">
                <div class="user-avatar <%= user.getRole() != null ? user.getRole() : "passenger" %>">
                    <i class="fas fa-<%= "admin".equals(user.getRole()) ? "user-shield" : "passenger".equals(user.getRole()) ? "user" : "user-tie" %>"></i>
                </div>
                
                <div class="user-info">
                    <div class="user-username">@<%= user.getUsername() != null ? user.getUsername() : "unknown" %></div>
                    
                    <span class="role-tag role-<%= user.getRole() != null ? user.getRole() : "passenger" %>">
                        <%= user.getRole() != null ? user.getRole().toUpperCase() : "PASSENGER" %>
                    </span>
                </div>
                
                <div class="user-details">
                    <div class="user-id">ID: <%= user.getId() %></div>
                    <div class="user-date"><%= user.getCreatedAt() != null ? user.getCreatedAt().toString().substring(0, 10) : "Unknown" %></div>
                </div>
                
                <div class="card-actions">
                    <button class="btn-edit" data-user-id="<%= user.getId() %>">
                        <i class="fas fa-user-edit"></i> Modify
                    </button>
                    <button class="btn-delete" data-user-id="<%= user.getId() %>">
                        <i class="fas fa-user-times"></i> Terminate
                    </button>
                </div>
            </div>
            <% } %>
        </div>
        
        <!-- Edit User Modal -->
        <div id="editModal" class="modal">
            <div class="modal-content">
                <div class="modal-header">
                    <h2 class="modal-title"><i class="fas fa-user-edit"></i> Modify User Profile</h2>
                    <button class="close-btn" onclick="closeModal('editModal')">&times;</button>
                </div>
                
                <form id="editUserForm">
                    <input type="hidden" id="editUserId" name="userId">
                    
                    <div class="form-group">
                        <label for="editUsername">Username</label>
                        <input type="text" id="editUsername" name="username" required>
                    </div>
                    
                    <div class="form-group">
                        <label for="editFullName">Full Name</label>
                        <input type="text" id="editFullName" name="fullName" required>
                    </div>
                    
                    <div class="form-group">
                        <label for="editEmail">Email Address</label>
                        <input type="email" id="editEmail" name="email" required>
                    </div>
                    
                    <div class="form-group">
                        <label for="editRole">Access Level</label>
                        <select id="editRole" name="role" required>
                            <option value="passenger">Passenger</option>
                            <option value="admin">System Administrator</option>
                            <option value="staff">Operations Staff</option>
                        </select>
                    </div>
                    
                    <div class="modal-actions">
                        <button type="button" class="btn-cancel" onclick="closeModal('editModal')">Cancel</button>
                        <button type="submit" class="btn-save">Save Changes</button>
                    </div>
                </form>
            </div>
        </div>
        
        <!-- Add User Modal -->
        <div id="addModal" class="modal">
            <div class="modal-content">
                <div class="modal-header">
                    <h2 class="modal-title"><i class="fas fa-user-plus"></i> Deploy New User</h2>
                    <button class="close-btn" onclick="closeModal('addModal')">&times;</button>
                </div>
                
                <form id="addUserForm">
                    <div class="form-group">
                        <label for="addUsername">Username</label>
                        <input type="text" id="addUsername" name="username" required>
                    </div>
                    
                    <div class="form-group">
                        <label for="addFullName">Full Name</label>
                        <input type="text" id="addFullName" name="fullName" required>
                    </div>
                    
                    <div class="form-group">
                        <label for="addEmail">Email Address</label>
                        <input type="email" id="addEmail" name="email" required>
                    </div>
                    
                    <div class="form-group">
                        <label for="addPassword">Password</label>
                        <input type="password" id="addPassword" name="password" required>
                    </div>
                    
                    <div class="form-group">
                        <label for="addRole">Access Level</label>
                        <select id="addRole" name="role" required>
                            <option value="passenger">Passenger</option>
                            <option value="admin">System Administrator</option>
                            <option value="staff">Operations Staff</option>
                        </select>
                    </div>
                    
                    <div class="modal-actions">
                        <button type="button" class="btn-cancel" onclick="closeModal('addModal')">Cancel</button>
                        <button type="submit" class="btn-save">Deploy User</button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <script>
        // Wait for DOM to be fully loaded
        document.addEventListener('DOMContentLoaded', function() {
            console.log('🚀 DOM loaded, initializing user management...');
            
            // Add event listener to add user button
            const addUserBtn = document.getElementById('addUserBtn');
            if (addUserBtn) {
                addUserBtn.addEventListener('click', function() {
                    console.log('➕ Add user button clicked');
                    addUser();
                });
            }
            
            // Add event listeners to all edit buttons
            document.querySelectorAll('.btn-edit').forEach(button => {
                button.addEventListener('click', function(e) {
                    const userId = this.getAttribute('data-user-id');
                    console.log('🔧 Edit button clicked for user ID:', userId);
                    // Store the event in window for the editUser function to access
                    window.currentEvent = e;
                    editUser(userId);
                });
            });
            
            // Add event listeners to all delete buttons
            document.querySelectorAll('.btn-delete').forEach(button => {
                button.addEventListener('click', function() {
                    const userId = this.getAttribute('data-user-id');
                    console.log('🗑️ Delete button clicked for user ID:', userId);
                    deleteUser(userId);
                });
            });
            
            console.log('✅ Event listeners attached:');
            console.log('  - Add button:', addUserBtn ? 'found' : 'not found');
            console.log('  - Edit buttons:', document.querySelectorAll('.btn-edit').length);
            console.log('  - Delete buttons:', document.querySelectorAll('.btn-delete').length);
        });
        
        function addUser() {
            console.log('➕ Opening add user modal');
            const modal = document.getElementById('addModal');
            if (modal) {
                modal.style.display = 'block';
                console.log('✅ Add modal opened');
            } else {
                console.error('❌ Add modal not found');
            }
        }
        
        function debugCards() {
            console.log('🔍=== DEBUG CARDS ===');
            const allCards = document.querySelectorAll('.user-card');
            console.log('Total cards found:', allCards.length);
            
            allCards.forEach((card, index) => {
                console.log(`Card ${index + 1}:`, {
                    element: card,
                    userId: card.getAttribute('data-user-id'),
                    username: card.getAttribute('data-username'),
                    fullname: card.getAttribute('data-fullname'),
                    email: card.getAttribute('data-email'),
                    role: card.getAttribute('data-role'),
                    classes: card.className
                });
            });
            
            const allEditButtons = document.querySelectorAll('.btn-edit');
            console.log('Total edit buttons found:', allEditButtons.length);
            
            allEditButtons.forEach((btn, index) => {
                console.log(`Edit Button ${index + 1}:`, {
                    element: btn,
                    userId: btn.getAttribute('data-user-id')
                });
            });
            
            alert('Debug info logged to console. Check F12 > Console tab.');
        }

        function editUser(id) {
            console.log('🔧 Edit user function called with ID:', id);
            
            // Find the button that was clicked and get its parent card
            const button = window.currentEvent ? window.currentEvent.target.closest('.btn-edit') : null;
            const userCard = button ? button.closest('.user-card') : null;
            
            if (!userCard) {
                console.error('❌ User card not found for ID:', id);
                alert('Error: User card not found. Please refresh the page and try again.');
                return;
            }
            
            console.log('📋 Found user card:', userCard);
            
            // Get data from the card
            const userData = {
                id: userCard.getAttribute('data-user-id'),
                username: userCard.getAttribute('data-username'),
                fullname: userCard.getAttribute('data-fullname'),
                email: userCard.getAttribute('data-email'),
                role: userCard.getAttribute('data-role')
            };
            
            console.log('📋 User data:', userData);
            
            // Populate modal with user data
            document.getElementById('editUserId').value = userData.id || id;
            document.getElementById('editUsername').value = userData.username || '';
            document.getElementById('editFullName').value = userData.fullname || '';
            document.getElementById('editEmail').value = userData.email || '';
            document.getElementById('editRole').value = userData.role || 'passenger';
            
            // Show modal
            document.getElementById('editModal').style.display = 'block';
            console.log('✅ Edit modal opened');
        }

        function deleteUser(id) {
            console.log('🗑️ Delete user function called with ID:', id);
            
            if (confirm('⚠️ CRITICAL OPERATION\n\nAre you sure you want to terminate this user account?\nThis action cannot be undone.')) {
                console.log('🔄 Sending delete request...');
                
                // Send delete request
                fetch('${pageContext.request.contextPath}/delete-user', {
                    method: 'POST',
                    headers: {
                        'Content-Type': 'application/x-www-form-urlencoded'
                    },
                    body: 'userId=' + id
                })
                .then(response => {
                    console.log('📥 Delete response status:', response.status);
                    return response.json();
                })
                .then(data => {
                    console.log('📋 Delete response data:', data);
                    if (data.success) {
                        // Remove user card from UI
                        const userCard = document.querySelector(`.user-card[data-user-id="${id}"]`);
                        if (userCard) {
                            userCard.style.animation = 'fadeOut 0.5s ease-out';
                            setTimeout(() => {
                                userCard.remove();
                                updateStats();
                            }, 500);
                        }
                        alert('✅ User account terminated successfully');
                    } else {
                        alert('❌ Error: ' + (data.message || 'Failed to terminate user account'));
                    }
                })
                .catch(error => {
                    console.error('❌ Delete error:', error);
                    alert('❌ System error: Failed to terminate user account');
                });
            }
        }
        
        function closeModal(modalId) {
            if (modalId) {
                document.getElementById(modalId).style.display = 'none';
            } else {
                document.getElementById('editModal').style.display = 'none';
                document.getElementById('addModal').style.display = 'none';
            }
        }
        
        // Handle edit form submission
        document.getElementById('editUserForm').addEventListener('submit', function(e) {
            e.preventDefault();
            console.log('📤 Edit form submitted');
            
            const formData = new FormData(this);
            const params = new URLSearchParams();
            
            for (let [key, value] of formData.entries()) {
                params.append(key, value);
                console.log(`   ${key}: ${value}`);
            }
            
            console.log('🌐 Sending request to: ${pageContext.request.contextPath}/update-user');
            console.log('📋 Request body:', params.toString());
            
            fetch('${pageContext.request.contextPath}/update-user', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/x-www-form-urlencoded'
                },
                body: params.toString()
            })
            .then(response => {
                console.log('📥 Response status:', response.status);
                return response.json();
            })
            .then(data => {
                console.log('📋 Response data:', data);
                if (data.success) {
                    alert('✅ User profile updated successfully');
                    closeModal('editModal');
                    // Refresh page to show updated data
                    window.location.reload();
                } else {
                    alert('❌ Error: ' + (data.message || 'Failed to update user profile'));
                }
            })
            .catch(error => {
                console.error('❌ Fetch error:', error);
                alert('❌ System error: Failed to update user profile');
            });
        });
        
        // Handle add form submission
        document.getElementById('addUserForm').addEventListener('submit', function(e) {
            e.preventDefault();
            
            const formData = new FormData(this);
            const params = new URLSearchParams();
            
            for (let [key, value] of formData.entries()) {
                params.append(key, value);
            }
            
            fetch('${pageContext.request.contextPath}/add-user', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/x-www-form-urlencoded'
                },
                body: params.toString()
            })
            .then(response => response.json())
            .then(data => {
                if (data.success) {
                    alert('✅ User deployed successfully');
                    closeModal('addModal');
                    // Refresh page to show new user
                    window.location.reload();
                } else {
                    alert('❌ Error: ' + (data.message || 'Failed to deploy user'));
                }
            })
            .catch(error => {
                console.error('Error:', error);
                alert('❌ System error: Failed to deploy user');
            });
        });
        
        // Close modal when clicking outside
        window.onclick = function(event) {
            const editModal = document.getElementById('editModal');
            const addModal = document.getElementById('addModal');
            if (event.target === editModal) {
                closeModal('editModal');
            } else if (event.target === addModal) {
                closeModal('addModal');
            }
        }

        // Search and filter functionality for cards
        document.getElementById('searchInput').addEventListener('input', filterUsers);
        document.getElementById('roleFilter').addEventListener('change', filterUsers);

        function filterUsers() {
            const searchTerm = document.getElementById('searchInput').value.toLowerCase();
            const roleFilter = document.getElementById('roleFilter').value;
            const cards = document.querySelectorAll('.user-card');

            cards.forEach(card => {
                const username = card.dataset.username.toLowerCase();
                const fullName = card.dataset.fullname.toLowerCase();
                const email = card.dataset.email.toLowerCase();
                const role = card.dataset.role.toLowerCase();

                const matchesSearch = !searchTerm ||
                    username.includes(searchTerm) ||
                    fullName.includes(searchTerm) ||
                    email.includes(searchTerm);

                const matchesRole = !roleFilter || role === roleFilter.toLowerCase();

                card.style.display = matchesSearch && matchesRole ? 'block' : 'none';
            });
        }
        
        function updateStats() {
            // Update statistics after user operations
            const cards = document.querySelectorAll('.user-card:not([style*="display: none"])');
            const totalUsers = cards.length;
            const adminCount = document.querySelectorAll('.user-card.admin:not([style*="display: none"])').length;
            const passengerCount = document.querySelectorAll('.user-card.passenger:not([style*="display: none"])').length;
            const staffCount = document.querySelectorAll('.user-card.staff:not([style*="display: none"])').length;
            
            // Update stat cards (if they exist)
            const statCards = document.querySelectorAll('.stat-card');
            if (statCards.length >= 4) {
                statCards[0].querySelector('.stat-number').textContent = totalUsers;
                statCards[1].querySelector('.stat-number').textContent = adminCount;
                statCards[2].querySelector('.stat-number').textContent = passengerCount;
                statCards[3].querySelector('.stat-number').textContent = staffCount;
            }
        }
        
        // Add fade out animation
        const style = document.createElement('style');
        style.textContent = `
            @keyframes fadeOut {
                from { opacity: 1; transform: scale(1); }
                to { opacity: 0; transform: scale(0.8); }
            }
        `;
        document.head.appendChild(style);
    </script>
    </div>
    <%@ include file="includes/footer.jsp" %>

</body>
</html>