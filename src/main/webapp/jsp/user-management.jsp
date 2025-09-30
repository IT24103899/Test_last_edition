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
    <title>User Operations Center - Premium Travel</title>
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
        }
        * { margin: 0; padding: 0; box-sizing: border-box; }

        body {
            font-family: 'Inter', -apple-system, BlinkMacSystemFont, sans-serif;
            background-image: url('https://images.unsplash.com/photo-1560472354-b33ff0c44a43?ixlib=rb-4.0.3&auto=format&fit=crop&w=2126&q=80');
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
            background: linear-gradient(135deg, rgba(102, 126, 234, 0.9), rgba(118, 75, 162, 0.85), rgba(240, 147, 251, 0.8));
            z-index: -1;
            animation: cosmicFlow 12s ease-in-out infinite;
        }
        
        @keyframes cosmicFlow {
            0%, 100% { background: linear-gradient(135deg, rgba(102, 126, 234, 0.9), rgba(118, 75, 162, 0.85)); }
            25% { background: linear-gradient(135deg, rgba(240, 147, 251, 0.85), rgba(245, 87, 108, 0.9)); }
            50% { background: linear-gradient(135deg, rgba(79, 172, 254, 0.85), rgba(0, 242, 254, 0.9)); }
            75% { background: linear-gradient(135deg, rgba(0, 255, 136, 0.85), rgba(0, 180, 219, 0.9)); }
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
            background: var(--glass-bg);
            backdrop-filter: blur(30px);
            border-radius: 20px;
            padding: 2rem;
            box-shadow: 
                0 25px 80px rgba(0, 0, 0, 0.2),
                inset 0 1px 0 rgba(255, 255, 255, 0.1);
            border: 1px solid var(--glass-border);
            text-align: center;
            position: relative;
            overflow: hidden;
            transition: all 0.4s ease;
            cursor: pointer;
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
            background: var(--glass-bg);
            backdrop-filter: blur(30px);
            border-radius: 25px;
            padding: 2.5rem;
            box-shadow: 
                0 25px 80px rgba(0, 0, 0, 0.2),
                inset 0 1px 0 rgba(255, 255, 255, 0.1);
            border: 1px solid var(--glass-border);
            margin-bottom: 2rem;
            position: relative;
            overflow: hidden;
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
            color: white;
            font-size: 1.8rem;
            font-weight: 800;
            text-shadow: 0 2px 15px rgba(0, 0, 0, 0.3);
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
            background: var(--neon-blue);
            color: white;
            border: none;
            padding: 1rem 2rem;
            border-radius: 25px;
            font-weight: 700;
            cursor: pointer;
            transition: all 0.3s ease;
            display: flex;
            align-items: center;
            gap: 0.75rem;
            font-size: 1rem;
            box-shadow: 0 0 25px rgba(0, 212, 255, 0.4);
            border: 1px solid rgba(255, 255, 255, 0.2);
        }

        .add-user-btn:hover {
            transform: translateY(-3px) scale(1.05);
            box-shadow: 0 15px 40px rgba(0, 212, 255, 0.6);
            background: var(--neon-green);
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
            background: linear-gradient(145deg, rgba(255, 255, 255, 0.08), rgba(255, 255, 255, 0.02));
            backdrop-filter: blur(40px);
            border-radius: 18px;
            padding: 1rem;
            border: 2px solid transparent;
            background-clip: padding-box;
            position: relative;
            overflow: hidden;
            transition: all 0.6s cubic-bezier(0.23, 1, 0.32, 1);
            cursor: pointer;
            box-shadow: 
                0 10px 30px rgba(0, 0, 0, 0.15),
                inset 0 1px 0 rgba(255, 255, 255, 0.1),
                0 0 0 1px rgba(255, 255, 255, 0.05);
        }
        
        .user-card::before {
            content: '';
            position: absolute;
            top: 0; left: 0; right: 0; bottom: 0;
            background: conic-gradient(from 0deg, transparent, var(--neon-blue), transparent, var(--neon-pink), transparent);
            border-radius: 28px;
            padding: 2px;
            mask: linear-gradient(#fff 0 0) content-box, linear-gradient(#fff 0 0);
            mask-composite: xor;
            -webkit-mask-composite: xor;
            animation: holographicBorder 4s linear infinite;
            opacity: 0;
            transition: opacity 0.6s ease;
        }
        
        .user-card::after {
            content: '';
            position: absolute;
            top: -50%; left: -50%; width: 200%; height: 200%;
            background: radial-gradient(circle, rgba(255, 255, 255, 0.1) 0%, transparent 70%);
            transform: scale(0);
            transition: transform 0.6s ease;
            pointer-events: none;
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
            transform: translateY(-15px) rotateX(5deg) rotateY(5deg) scale(1.03);
            box-shadow: 
                0 40px 120px rgba(0, 0, 0, 0.25),
                0 0 80px rgba(255, 255, 255, 0.1),
                inset 0 1px 0 rgba(255, 255, 255, 0.2);
            background: linear-gradient(145deg, rgba(255, 255, 255, 0.15), rgba(255, 255, 255, 0.05));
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
            width: 50px;
            height: 50px;
            border-radius: 50%;
            background: var(--neon-blue);
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.3rem;
            color: white;
            margin: 0 auto 1rem;
            border: 2px solid transparent;
            background-clip: padding-box;
            position: relative;
            overflow: hidden;
            transition: all 0.6s cubic-bezier(0.23, 1, 0.32, 1);
        }
        
        .user-avatar::before {
            content: '';
            position: absolute;
            top: -4px; left: -4px; right: -4px; bottom: -4px;
            background: conic-gradient(from 0deg, var(--neon-blue), var(--neon-pink), var(--neon-green), var(--neon-blue));
            border-radius: 50%;
            z-index: -1;
            animation: avatarRotate 3s linear infinite;
        }
        
        .user-avatar::after {
            content: '';
            position: absolute;
            top: 50%; left: 50%;
            width: 120%; height: 120%;
            background: radial-gradient(circle, rgba(255, 255, 255, 0.2) 0%, transparent 70%);
            transform: translate(-50%, -50%) scale(0);
            border-radius: 50%;
            transition: transform 0.4s ease;
            pointer-events: none;
        }
        
        .user-avatar.admin {
            background: linear-gradient(145deg, #ff0844, #ff6b9d);
            box-shadow: 
                0 0 40px rgba(255, 8, 68, 0.6),
                inset 0 2px 10px rgba(255, 255, 255, 0.2);
        }
        
        .user-avatar.passenger {
            background: linear-gradient(145deg, #00d4ff, #4facfe);
            box-shadow: 
                0 0 40px rgba(0, 212, 255, 0.6),
                inset 0 2px 10px rgba(255, 255, 255, 0.2);
        }
        
        .user-avatar.staff {
            background: linear-gradient(145deg, #00ff88, #00d4aa);
            box-shadow: 
                0 0 40px rgba(0, 255, 136, 0.6),
                inset 0 2px 10px rgba(255, 255, 255, 0.2);
        }
        
        .user-card:hover .user-avatar {
            transform: scale(1.1) rotateY(15deg);
        }
        
        .user-card:hover .user-avatar::after {
            transform: translate(-50%, -50%) scale(1);
        }
        
        @keyframes avatarRotate {
            0% { transform: rotate(0deg); }
            100% { transform: rotate(360deg); }
        }
        
        .user-info {
            text-align: center;
            margin-bottom: 1rem;
            position: relative;
        }
        
        .user-name {
            font-size: 0.95rem;
            font-weight: 700;
            background: linear-gradient(145deg, #ffffff, #e0e0e0);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            background-clip: text;
            margin-bottom: 0.4rem;
            text-shadow: 0 2px 10px rgba(0, 0, 0, 0.3);
            letter-spacing: 0.2px;
            position: relative;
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
            color: rgba(255, 255, 255, 0.9);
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
            background: rgba(255, 255, 255, 0.05);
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
            color: rgba(255, 255, 255, 0.8);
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
            color: rgba(255, 255, 255, 0.8);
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
            background: linear-gradient(145deg, rgba(255, 8, 68, 0.3), rgba(255, 107, 157, 0.2));
            color: #ff6b9d;
            border-color: rgba(255, 8, 68, 0.4);
            box-shadow: 
                0 0 25px rgba(255, 8, 68, 0.4),
                inset 0 1px 0 rgba(255, 255, 255, 0.2);
        }
        .role-passenger { 
            background: linear-gradient(145deg, rgba(0, 212, 255, 0.3), rgba(79, 172, 254, 0.2));
            color: #4facfe;
            border-color: rgba(0, 212, 255, 0.4);
            box-shadow: 
                0 0 25px rgba(0, 212, 255, 0.4),
                inset 0 1px 0 rgba(255, 255, 255, 0.2);
        }
        .role-staff { 
            background: linear-gradient(145deg, rgba(0, 255, 136, 0.3), rgba(0, 212, 170, 0.2));
            color: #00d4aa;
            border-color: rgba(0, 255, 136, 0.4);
            box-shadow: 
                0 0 25px rgba(0, 255, 136, 0.4),
                inset 0 1px 0 rgba(255, 255, 255, 0.2);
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
            background: linear-gradient(145deg, rgba(0, 212, 255, 0.8), rgba(79, 172, 254, 0.6));
            color: white;
            border-color: rgba(0, 212, 255, 0.3);
            box-shadow: 
                0 0 30px rgba(0, 212, 255, 0.4),
                inset 0 1px 0 rgba(255, 255, 255, 0.2);
        }

        .btn-edit:hover {
            transform: translateY(-3px) scale(1.05) rotateX(5deg);
            box-shadow: 
                0 10px 30px rgba(0, 212, 255, 0.6),
                0 0 40px rgba(0, 255, 136, 0.3),
                inset 0 1px 0 rgba(255, 255, 255, 0.3);
            background: linear-gradient(145deg, rgba(0, 255, 136, 0.8), rgba(0, 212, 219, 0.6));
        }

        .btn-delete {
            background: linear-gradient(145deg, rgba(255, 8, 68, 0.8), rgba(255, 107, 157, 0.6));
            color: white;
            border-color: rgba(255, 8, 68, 0.3);
            box-shadow: 
                0 0 30px rgba(255, 8, 68, 0.4),
                inset 0 1px 0 rgba(255, 255, 255, 0.2);
        }

        .btn-delete:hover {
            transform: translateY(-3px) scale(1.05) rotateX(5deg);
            box-shadow: 
                0 10px 30px rgba(255, 8, 68, 0.6),
                0 0 40px rgba(253, 203, 110, 0.3),
                inset 0 1px 0 rgba(255, 255, 255, 0.3);
            background: linear-gradient(145deg, rgba(253, 203, 110, 0.8), rgba(225, 112, 85, 0.6));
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
            background: rgba(0, 0, 0, 0.8);
            backdrop-filter: blur(10px);
        }
        
        .modal-content {
            background: var(--glass-bg);
            backdrop-filter: blur(30px);
            margin: 5% auto;
            padding: 2.5rem;
            border: 1px solid var(--glass-border);
            border-radius: 25px;
            width: 90%;
            max-width: 500px;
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
            color: white;
            font-weight: 600;
            margin-bottom: 0.5rem;
        }
        
        .form-group input,
        .form-group select {
            width: 100%;
            padding: 1rem;
            border: 2px solid rgba(255, 255, 255, 0.3);
            border-radius: 15px;
            background: rgba(255, 255, 255, 0.1);
            backdrop-filter: blur(10px);
            color: white;
            font-size: 1rem;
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
            background: var(--neon-green);
            color: white;
        }
        
        .btn-cancel {
            background: rgba(255, 255, 255, 0.1);
            color: white;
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
    <div class="dashboard">
        <div class="sidebar">
            <div class="sidebar-header">
                <h2><i class="fas fa-users-gear"></i> User Operations</h2>
            </div>
            <ul>
                <li><a href="${pageContext.request.contextPath}/jsp/admin-dashboard.jsp"><i class="fas fa-chart-pie"></i> Dashboard</a></li>
                <li><a href="${pageContext.request.contextPath}/jsp/user-management.jsp" class="active"><i class="fas fa-users-cog"></i> User Management</a></li>
                <li><a href="${pageContext.request.contextPath}/jsp/bus-info.jsp"><i class="fas fa-bus-alt"></i> Fleet Management</a></li>
                <li><a href="${pageContext.request.contextPath}/schedule-management"><i class="fas fa-route"></i> Route Planning</a></li>
                <li><a href="${pageContext.request.contextPath}/jsp/admin-feedback.jsp"><i class="fas fa-comment-dots"></i> Feedback Center</a></li>
                <li><a href="${pageContext.request.contextPath}/jsp/booking.jsp"><i class="fas fa-clipboard-list"></i> Booking Analytics</a></li>
                <li><a href="${pageContext.request.contextPath}/jsp/reports-insights.jsp"><i class="fas fa-chart-line"></i> Reports & Insights</a></li>
                <li><a href="${pageContext.request.contextPath}/jsp/system-settings.jsp"><i class="fas fa-cog"></i> System Settings</a></li>
            </ul>
        </div>

        <div class="main-content">
            <div class="header">
                <h1><i class="fas fa-users-gear"></i> User Operations Center</h1>
                <div class="user-info">
                    <div class="user-avatar">
                        <i class="fas fa-user-astronaut"></i>
                    </div>
                    <div class="user-details">
                        <span>Welcome, <%= session.getAttribute("userFullName") %></span>
                        <span class="role-badge">System Administrator</span>
                    </div>
                    <a href="${pageContext.request.contextPath}/logout" class="logout-btn">
                        <i class="fas fa-power-off"></i> Logout
                    </a>
                </div>
            </div>

            <div class="stats-section">
                <div class="stat-card total">
                    <div class="stat-number"><%= users.size() %></div>
                    <div class="stat-label">Total Users</div>
                </div>
                <div class="stat-card admin">
                    <div class="stat-number"><%= users.stream().mapToInt(u -> "admin".equals(u.getRole()) ? 1 : 0).sum() %></div>
                    <div class="stat-label">Administrators</div>
                </div>
                <div class="stat-card passenger">
                    <div class="stat-number"><%= users.stream().mapToInt(u -> "passenger".equals(u.getRole()) ? 1 : 0).sum() %></div>
                    <div class="stat-label">Passengers</div>
                </div>
                <div class="stat-card staff">
                    <div class="stat-number"><%= users.stream().mapToInt(u -> "staff".equals(u.getRole()) ? 1 : 0).sum() %></div>
                    <div class="stat-label">Staff Members</div>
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
</body>
</html>