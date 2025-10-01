<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="dao.BusDAO, model.Bus, java.util.List" %>
<%
    String userRole = (String) session.getAttribute("userRole");
    if (session.getAttribute("loggedInUser") == null || !"admin".equals(userRole)) {
        response.sendRedirect(request.getContextPath() + "/jsp/login.jsp");
        return;
    }

    // Load buses directly from DAO
    BusDAO busDAO = new BusDAO();
    List<Bus> buses = busDAO.getAllBuses();
%>
<!DOCTYPE html>
<html>
<head>
    <title>Fleet Operations Center - Premium Travel</title>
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
            background-image: url('https://images.unsplash.com/photo-1544620347-c4fd4a3d5957?ixlib=rb-4.0.3&auto=format&fit=crop&w=2069&q=80');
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
            background: var(--neon-green);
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
            background: var(--neon-green);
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
                0 15px 40px rgba(0, 255, 136, 0.4),
                0 0 30px rgba(0, 255, 136, 0.3);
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
            animation: busIcon 4s ease-in-out infinite;
        }
        
        @keyframes busIcon {
            0%, 100% { transform: rotate(0deg) scale(1); }
            50% { transform: rotate(5deg) scale(1.1); }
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
            background: var(--neon-green);
            display: flex;
            align-items: center;
            justify-content: center;
            color: white;
            font-size: 1.3rem;
            border: 2px solid rgba(255, 255, 255, 0.3);
            box-shadow: 0 0 20px rgba(0, 255, 136, 0.4);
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
            background: var(--neon-green);
            box-shadow: 0 0 15px rgba(0, 255, 136, 0.6);
        }
        .stat-card.active::before { 
            background: var(--neon-blue);
            box-shadow: 0 0 15px rgba(0, 212, 255, 0.6);
        }
        .stat-card.maintenance::before { 
            background: var(--neon-orange);
            box-shadow: 0 0 15px rgba(253, 203, 110, 0.6);
        }
        .stat-card.routes::before { 
            background: var(--neon-purple);
            box-shadow: 0 0 15px rgba(162, 155, 254, 0.6);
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

        .add-bus-btn {
            background: var(--neon-green);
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
            box-shadow: 0 0 25px rgba(0, 255, 136, 0.4);
            border: 1px solid rgba(255, 255, 255, 0.2);
        }

        .add-bus-btn:hover {
            transform: translateY(-3px) scale(1.05);
            box-shadow: 0 15px 40px rgba(0, 255, 136, 0.6);
            background: var(--neon-blue);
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
            border-color: #00ff88;
            background: rgba(255, 255, 255, 0.15);
            box-shadow: 0 0 25px rgba(0, 255, 136, 0.4);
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
            border-color: #00ff88;
            background: rgba(255, 255, 255, 0.15);
            box-shadow: 0 0 25px rgba(0, 255, 136, 0.4);
            transform: translateY(-2px);
        }

        .buses-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(220px, 1fr));
            gap: 1rem;
            padding: 0;
        }
        
        .bus-card {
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
        
        .bus-card::before {
            content: '';
            position: absolute;
            top: 0; left: 0; right: 0; bottom: 0;
            background: conic-gradient(from 0deg, transparent, var(--neon-green), transparent, var(--neon-blue), transparent);
            border-radius: 18px;
            padding: 2px;
            mask: linear-gradient(#fff 0 0) content-box, linear-gradient(#fff 0 0);
            mask-composite: xor;
            -webkit-mask-composite: xor;
            animation: holographicBorder 4s linear infinite;
            opacity: 0;
            transition: opacity 0.6s ease;
        }
        
        .bus-card::after {
            content: '';
            position: absolute;
            top: -50%; left: -50%; width: 200%; height: 200%;
            background: radial-gradient(circle, rgba(255, 255, 255, 0.1) 0%, transparent 70%);
            transform: scale(0);
            transition: transform 0.6s ease;
            pointer-events: none;
        }
        
        .bus-card.active {
            border-image: linear-gradient(145deg, rgba(0, 255, 136, 0.3), rgba(0, 180, 219, 0.2)) 1;
        }
        
        .bus-card.maintenance {
            border-image: linear-gradient(145deg, rgba(253, 203, 110, 0.3), rgba(225, 112, 85, 0.2)) 1;
        }
        
        .bus-card.inactive {
            border-image: linear-gradient(145deg, rgba(255, 8, 68, 0.3), rgba(255, 177, 153, 0.2)) 1;
        }
        
        .bus-card:hover {
            transform: translateY(-10px) rotateX(3deg) rotateY(3deg) scale(1.02);
            box-shadow: 
                0 25px 80px rgba(0, 0, 0, 0.25),
                0 0 60px rgba(255, 255, 255, 0.1),
                inset 0 1px 0 rgba(255, 255, 255, 0.2);
            background: linear-gradient(145deg, rgba(255, 255, 255, 0.15), rgba(255, 255, 255, 0.05));
        }
        
        .bus-card:hover::before {
            opacity: 1;
        }
        
        .bus-card:hover::after {
            transform: scale(1);
        }
        
        @keyframes holographicBorder {
            0% { transform: rotate(0deg); }
            100% { transform: rotate(360deg); }
        }
        
        .bus-icon {
            width: 50px;
            height: 50px;
            border-radius: 50%;
            background: var(--neon-green);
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
        
        .bus-icon::before {
            content: '';
            position: absolute;
            top: -2px; left: -2px; right: -2px; bottom: -2px;
            background: conic-gradient(from 0deg, var(--neon-green), var(--neon-blue), var(--neon-purple), var(--neon-green));
            border-radius: 50%;
            z-index: -1;
            animation: iconRotate 3s linear infinite;
        }
        
        .bus-icon.active {
            background: linear-gradient(145deg, #00ff88, #00d4aa);
            box-shadow: 
                0 0 40px rgba(0, 255, 136, 0.6),
                inset 0 2px 10px rgba(255, 255, 255, 0.2);
        }
        
        .bus-icon.maintenance {
            background: linear-gradient(145deg, #fdcb6e, #e17055);
            box-shadow: 
                0 0 40px rgba(253, 203, 110, 0.6),
                inset 0 2px 10px rgba(255, 255, 255, 0.2);
        }
        
        .bus-icon.inactive {
            background: linear-gradient(145deg, #ff0844, #ff6b9d);
            box-shadow: 
                0 0 40px rgba(255, 8, 68, 0.6),
                inset 0 2px 10px rgba(255, 255, 255, 0.2);
        }
        
        .bus-card:hover .bus-icon {
            transform: scale(1.08) rotateY(10deg);
        }
        
        @keyframes iconRotate {
            0% { transform: rotate(0deg); }
            100% { transform: rotate(360deg); }
        }
        
        .bus-info {
            text-align: center;
            margin-bottom: 1rem;
            position: relative;
        }
        
        .bus-number {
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
        
        .bus-number::after {
            content: '';
            position: absolute;
            bottom: -4px; left: 50%;
            width: 0; height: 2px;
            background: var(--cosmic-gradient);
            transform: translateX(-50%);
            transition: width 0.4s ease;
            border-radius: 2px;
        }
        
        .bus-card:hover .bus-number::after {
            width: 100%;
        }
        
        .bus-route {
            font-size: 0.75rem;
            color: rgba(255, 255, 255, 0.9);
            margin-bottom: 0.75rem;
            font-weight: 500;
            letter-spacing: 0.1px;
            white-space: nowrap;
            overflow: hidden;
            text-overflow: ellipsis;
        }
        
        .status-tag {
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
        
        .status-tag::before {
            content: '';
            position: absolute;
            top: 0; left: -100%; width: 100%; height: 100%;
            background: linear-gradient(90deg, transparent, rgba(255, 255, 255, 0.2), transparent);
            transition: left 0.6s ease;
        }
        
        .bus-card:hover .status-tag::before {
            left: 100%;
        }

        .status-active { 
            background: linear-gradient(145deg, rgba(0, 255, 136, 0.3), rgba(0, 212, 170, 0.2));
            color: #00d4aa;
            border-color: rgba(0, 255, 136, 0.4);
            box-shadow: 
                0 0 25px rgba(0, 255, 136, 0.4),
                inset 0 1px 0 rgba(255, 255, 255, 0.2);
        }
        .status-maintenance { 
            background: linear-gradient(145deg, rgba(253, 203, 110, 0.3), rgba(225, 112, 85, 0.2));
            color: #fdcb6e;
            border-color: rgba(253, 203, 110, 0.4);
            box-shadow: 
                0 0 25px rgba(253, 203, 110, 0.4),
                inset 0 1px 0 rgba(255, 255, 255, 0.2);
        }
        .status-inactive { 
            background: linear-gradient(145deg, rgba(255, 8, 68, 0.3), rgba(255, 107, 157, 0.2));
            color: #ff6b9d;
            border-color: rgba(255, 8, 68, 0.4);
            box-shadow: 
                0 0 25px rgba(255, 8, 68, 0.4),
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
            background: linear-gradient(145deg, rgba(0, 255, 136, 0.8), rgba(0, 212, 219, 0.6));
            color: white;
            border-color: rgba(0, 255, 136, 0.3);
            box-shadow: 
                0 0 30px rgba(0, 255, 136, 0.4),
                inset 0 1px 0 rgba(255, 255, 255, 0.2);
        }

        .btn-edit:hover {
            transform: translateY(-3px) scale(1.05) rotateX(5deg);
            box-shadow: 
                0 10px 30px rgba(0, 255, 136, 0.6),
                0 0 40px rgba(0, 212, 255, 0.3),
                inset 0 1px 0 rgba(255, 255, 255, 0.3);
            background: linear-gradient(145deg, rgba(0, 212, 255, 0.8), rgba(79, 172, 254, 0.6));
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
            25% { background: var(--neon-green); -webkit-background-clip: text; -webkit-text-fill-color: transparent; }
            50% { background: var(--neon-blue); -webkit-background-clip: text; -webkit-text-fill-color: transparent; }
            75% { background: var(--neon-purple); -webkit-background-clip: text; -webkit-text-fill-color: transparent; }
        }
        
        @keyframes cardGlow {
            0%, 100% { opacity: 1; }
            50% { opacity: 0.7; }
        }
        
        @keyframes numberPulse {
            0%, 100% { transform: scale(1); }
            50% { transform: scale(1.05); }
        }
        
        /* Modal Styles */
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
            border-color: #00ff88;
            background: rgba(255, 255, 255, 0.15);
            box-shadow: 0 0 25px rgba(0, 255, 136, 0.4);
        }
        
        .form-group select option {
            background: rgba(0, 0, 0, 0.9);
            color: white;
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
    </style>
</head>
<body>
    <div class="dashboard">
        <div class="sidebar">
            <div class="sidebar-header">
                <h2><i class="fas fa-bus-alt"></i> Fleet Operations</h2>
            </div>
            <ul>
                <li><a href="${pageContext.request.contextPath}/jsp/admin-dashboard.jsp"><i class="fas fa-chart-pie"></i> Dashboard</a></li>
                <li><a href="${pageContext.request.contextPath}/jsp/user-management.jsp"><i class="fas fa-users-cog"></i> User Management</a></li>
                <li><a href="${pageContext.request.contextPath}/jsp/bus-info.jsp" class="active"><i class="fas fa-bus-alt"></i> Fleet Management</a></li>
                <li><a href="${pageContext.request.contextPath}/schedule-management"><i class="fas fa-route"></i> Route Planning</a></li>
                <li><a href="${pageContext.request.contextPath}/jsp/admin-feedback.jsp"><i class="fas fa-comment-dots"></i> Feedback Center</a></li>
                <li><a href="${pageContext.request.contextPath}/jsp/booking.jsp"><i class="fas fa-clipboard-list"></i> Booking Analytics</a></li>
                <li><a href="${pageContext.request.contextPath}/reports"><i class="fas fa-chart-line"></i> Reports & Insights</a></li>
                <li><a href="${pageContext.request.contextPath}/settings"><i class="fas fa-cog"></i> System Settings</a></li>
            </ul>
        </div>

        <div class="main-content">
            <div class="header">
                <h1><i class="fas fa-bus-alt"></i> Fleet Operations Center</h1>
                <div class="user-info">
                    <div class="user-avatar">
                        <i class="fas fa-user-astronaut"></i>
                    </div>
                    <div class="user-details">
                        <span>Welcome, <%= session.getAttribute("userFullName") %></span>
                        <span class="role-badge">Fleet Administrator</span>
                    </div>
                    <a href="${pageContext.request.contextPath}/logout" class="logout-btn">
                        <i class="fas fa-power-off"></i> Logout
                    </a>
                </div>
            </div>

            <div class="stats-section">
                <div class="stat-card total">
                    <div class="stat-number"><%= buses.size() %></div>
                    <div class="stat-label">Total Fleet</div>
                </div>
                <div class="stat-card active">
                    <div class="stat-number"><%= buses.stream().mapToInt(b -> "available".equalsIgnoreCase(b.getStatus()) ? 1 : 0).sum() %></div>
                    <div class="stat-label">Available Buses</div>
                </div>
                <div class="stat-card maintenance">
                    <div class="stat-number"><%= buses.stream().mapToInt(b -> "maintenance".equalsIgnoreCase(b.getStatus()) ? 1 : 0).sum() %></div>
                    <div class="stat-label">In Maintenance</div>
                </div>
                <div class="stat-card routes">
                    <div class="stat-number"><%= buses.stream().mapToInt(b -> "inactive".equalsIgnoreCase(b.getStatus()) ? 1 : 0).sum() %></div>
                    <div class="stat-label">Inactive Buses</div>
                </div>
            </div>

            <div class="actions-section">
                <div class="actions-header">
                    <h2><i class="fas fa-bus-alt"></i> Fleet Operations</h2>
                    <button class="add-bus-btn" id="addBusBtn">
                        <i class="fas fa-plus"></i> Deploy New Bus
                    </button>
                    <button onclick="testServlet()" style="padding: 1rem; background: #ff6b6b; color: white; border: none; border-radius: 15px; margin-left: 1rem;">
                        Test Servlet
                    </button>
                </div>

                <div class="search-filter">
                    <div class="search-box">
                        <i class="fas fa-search"></i>
                        <input type="text" id="searchInput" placeholder="Search fleet by bus number or route...">
                    </div>
                    <select class="filter-select" id="statusFilter">
                        <option value="">All Status</option>
                        <option value="available">Available</option>
                        <option value="maintenance">Maintenance</option>
                        <option value="inactive">Inactive</option>
                    </select>
                </div>
            </div>

            <div class="buses-grid" id="busesGrid">
                <% for (Bus bus : buses) { %>
                <div class="bus-card <%= bus.getStatus() != null ? bus.getStatus().toLowerCase() : "active" %>" 
                     data-bus-id="<%= bus.getId() %>" 
                     data-bus-number="<%= bus.getBusId() != null ? bus.getBusId() : (bus.getBusNumber() != null ? bus.getBusNumber() : "Unknown") %>" 
                     data-route="<%= bus.getRoute() != null ? bus.getRoute() : "No Route" %>" 
                     data-status="<%= bus.getStatus() != null ? bus.getStatus() : "Active" %>"
                     data-model="<%= bus.getModel() != null ? bus.getModel() : "" %>"
                     data-capacity="<%= bus.getCapacity() %>">
                    <div class="bus-icon <%= bus.getStatus() != null ? bus.getStatus().toLowerCase() : "active" %>">
                        <i class="fas fa-bus"></i>
                    </div>
                    
                    <div class="bus-info">
                        <div class="bus-number"><%= bus.getBusId() != null ? bus.getBusId() : (bus.getBusNumber() != null ? bus.getBusNumber() : "Unknown") %></div>
                        <div class="bus-route"><%= bus.getRoute() != null ? bus.getRoute() : "No Route Assigned" %></div>
                        
                        <span class="status-tag status-<%= bus.getStatus() != null ? bus.getStatus().toLowerCase() : "active" %>">
                            <%= bus.getStatus() != null ? bus.getStatus().toUpperCase() : "ACTIVE" %>
                        </span>
                    </div>
                    
                    <div class="card-actions">
                        <button class="btn-edit" data-bus-id="<%= bus.getId() %>">
                            <i class="fas fa-edit"></i> Modify
                        </button>
                        <button class="btn-delete" data-bus-id="<%= bus.getId() %>">
                            <i class="fas fa-trash"></i> Remove
                        </button>
                    </div>
                </div>
                <% } %>
            </div>
            
            <!-- Add Bus Modal -->
            <div id="addModal" class="modal">
                <div class="modal-content">
                    <div class="modal-header">
                        <h2 class="modal-title"><i class="fas fa-plus"></i> Deploy New Bus</h2>
                        <button class="close-btn" onclick="closeModal('addModal')">&times;</button>
                    </div>
                    
                    <form id="addBusForm">
                        <div class="form-group">
                            <label for="addBusId">Bus ID</label>
                            <input type="text" id="addBusId" name="busId" placeholder="e.g., SL-005" required>
                        </div>
                        
                        <div class="form-group">
                            <label for="addModel">Model</label>
                            <input type="text" id="addModel" name="model" placeholder="e.g., Volvo B7R Premium" required>
                        </div>
                        
                        <div class="form-group">
                            <label for="addCapacity">Capacity</label>
                            <input type="number" id="addCapacity" name="capacity" min="1" max="100" value="40" required>
                        </div>
                        
                        <div class="form-group">
                            <label for="addRoute">Route</label>
                            <input type="text" id="addRoute" name="route" placeholder="e.g., Colombo - Kandy">
                        </div>
                        
                        <div class="form-group">
                            <label for="addStatus">Status</label>
                            <select id="addStatus" name="status" required>
                                <option value="available" selected>Available</option>
                                <option value="maintenance">Maintenance</option>
                                <option value="inactive">Inactive</option>
                            </select>
                        </div>
                        
                        <div class="modal-actions">
                            <button type="button" class="btn-cancel" onclick="closeModal('addModal')">Cancel</button>
                            <button type="submit" class="btn-save">Deploy Bus</button>
                        </div>
                    </form>
                </div>
            </div>
            
            <!-- Edit Bus Modal -->
            <div id="editModal" class="modal">
                <div class="modal-content">
                    <div class="modal-header">
                        <h2 class="modal-title"><i class="fas fa-bus"></i> Modify Bus Details</h2>
                        <button class="close-btn" onclick="closeModal('editModal')">&times;</button>
                    </div>
                    
                    <form id="editBusForm">
                        <input type="hidden" id="editBusId" name="busId">
                        
                        <div class="form-group">
                            <label for="editBusNumber">Bus ID</label>
                            <input type="text" id="editBusNumber" name="busId" required>
                        </div>
                        
                        <div class="form-group">
                            <label for="editModel">Model</label>
                            <input type="text" id="editModel" name="model">
                        </div>
                        
                        <div class="form-group">
                            <label for="editCapacity">Capacity</label>
                            <input type="number" id="editCapacity" name="capacity" min="1" max="100">
                        </div>
                        
                        <div class="form-group">
                            <label for="editRoute">Route</label>
                            <input type="text" id="editRoute" name="route">
                        </div>
                        
                        <div class="form-group">
                            <label for="editStatus">Status</label>
                            <select id="editStatus" name="status" required>
                                <option value="available">Available</option>
                                <option value="maintenance">Maintenance</option>
                                <option value="inactive">Inactive</option>
                            </select>
                        </div>
                        
                        <div class="modal-actions">
                            <button type="button" class="btn-cancel" onclick="closeModal('editModal')">Cancel</button>
                            <button type="submit" class="btn-save">Save Changes</button>
                        </div>
                    </form>
                </div>
            </div>
        </div>
    </div>

    <script>
        // Search and filter functionality
        document.getElementById('searchInput').addEventListener('input', filterBuses);
        document.getElementById('statusFilter').addEventListener('change', filterBuses);

        function filterBuses() {
            const searchTerm = document.getElementById('searchInput').value.toLowerCase();
            const statusFilter = document.getElementById('statusFilter').value;
            const cards = document.querySelectorAll('.bus-card');

            cards.forEach(card => {
                const busNumber = card.dataset.busNumber.toLowerCase();
                const route = card.dataset.route.toLowerCase();
                const status = card.dataset.status.toLowerCase();

                const matchesSearch = !searchTerm ||
                    busNumber.includes(searchTerm) ||
                    route.includes(searchTerm);

                const matchesStatus = !statusFilter || status === statusFilter.toLowerCase();

                card.style.display = matchesSearch && matchesStatus ? 'block' : 'none';
            });
        }

        // Add bus functionality
        document.getElementById('addBusBtn').addEventListener('click', function() {
            document.getElementById('addModal').style.display = 'block';
        });
        
        // Handle add form submission
        document.getElementById('addBusForm').addEventListener('submit', function(e) {
            e.preventDefault();
            console.log('📤 Add bus form submitted');
            
            const formData = new FormData(this);
            const params = new URLSearchParams();
            
            for (let [key, value] of formData.entries()) {
                params.append(key, value);
                console.log(`   ${key}: ${value}`);
            }
            
            console.log('🌐 Sending request to: ${pageContext.request.contextPath}/add-bus');
            
            fetch('${pageContext.request.contextPath}/add-bus', {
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
                    alert('✅ Bus deployed successfully!');
                    closeModal('addModal');
                    window.location.reload();
                } else {
                    alert('❌ Error: ' + (data.message || data.error || 'Failed to deploy bus'));
                }
            })
            .catch(error => {
                console.error('❌ Fetch error:', error);
                alert('❌ System error: Failed to deploy bus');
            });
        });
        
        // Debug function to test servlet connectivity
        function testServlet() {
            console.log('Testing servlet connectivity...');
            fetch('${pageContext.request.contextPath}/update-bus', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/x-www-form-urlencoded'
                },
                body: 'busId=1&busNumber=TEST&status=Active'
            })
            .then(response => {
                console.log('Response status:', response.status);
                return response.text();
            })
            .then(data => {
                console.log('Response data:', data);
                alert('Servlet test result: ' + data);
            })
            .catch(error => {
                console.error('Error:', error);
                alert('Error: ' + error.message);
            });
        }

        // Edit and delete functionality
        document.querySelectorAll('.btn-edit').forEach(button => {
            button.addEventListener('click', function(e) {
                const busId = this.getAttribute('data-bus-id');
                console.log('🔧 Edit button clicked for bus ID:', busId);
                window.currentEvent = e;
                editBus(busId);
            });
        });

        document.querySelectorAll('.btn-delete').forEach(button => {
            button.addEventListener('click', function() {
                const busId = this.getAttribute('data-bus-id');
                if (confirm('⚠️ Are you sure you want to remove this bus from the fleet?')) {
                    deleteBus(busId);
                }
            });
        });
        
        function editBus(id) {
            console.log('🔧 Edit bus function called with ID:', id);
            
            const button = window.currentEvent ? window.currentEvent.target.closest('.btn-edit') : null;
            const busCard = button ? button.closest('.bus-card') : null;
            
            if (!busCard) {
                console.error('❌ Bus card not found for ID:', id);
                alert('Error: Bus card not found. Please refresh the page and try again.');
                return;
            }
            
            console.log('📋 Found bus card:', busCard);
            
            const busData = {
                id: busCard.getAttribute('data-bus-id'),
                busNumber: busCard.getAttribute('data-bus-number'),
                route: busCard.getAttribute('data-route'),
                status: busCard.getAttribute('data-status'),
                model: busCard.getAttribute('data-model'),
                capacity: busCard.getAttribute('data-capacity')
            };
            
            console.log('📋 Bus data:', busData);
            
            document.getElementById('editBusId').value = busData.id || id;
            document.getElementById('editBusNumber').value = busData.busNumber || '';
            document.getElementById('editModel').value = busData.model || '';
            document.getElementById('editCapacity').value = busData.capacity || '';
            document.getElementById('editRoute').value = busData.route || '';
            document.getElementById('editStatus').value = busData.status || 'available';
            
            document.getElementById('editModal').style.display = 'block';
            console.log('✅ Edit modal opened');
        }
        
        function deleteBus(id) {
            console.log('🗑️ Delete bus function called with ID:', id);
            
            fetch('${pageContext.request.contextPath}/delete-bus', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/x-www-form-urlencoded'
                },
                body: 'busId=' + id
            })
            .then(response => response.json())
            .then(data => {
                if (data.success) {
                    const busCard = document.querySelector(`[data-bus-id="${id}"]`);
                    if (busCard) {
                        busCard.remove();
                    }
                    alert('✅ Bus removed successfully');
                } else {
                    alert('❌ Error: ' + (data.message || 'Failed to remove bus'));
                }
            })
            .catch(error => {
                console.error('❌ Delete error:', error);
                alert('❌ System error: Failed to remove bus');
            });
        }
        
        function closeModal(modalId) {
            document.getElementById(modalId).style.display = 'none';
        }
        
        // Handle edit form submission
        document.getElementById('editBusForm').addEventListener('submit', function(e) {
            e.preventDefault();
            console.log('📤 Edit form submitted');
            
            const formData = new FormData(this);
            const params = new URLSearchParams();
            
            for (let [key, value] of formData.entries()) {
                params.append(key, value);
                console.log(`   ${key}: ${value}`);
            }
            
            console.log('🌐 Sending request to: ${pageContext.request.contextPath}/update-bus');
            
            fetch('${pageContext.request.contextPath}/update-bus', {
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
                    alert('✅ Bus updated successfully');
                    closeModal('editModal');
                    window.location.reload();
                } else {
                    alert('❌ Error: ' + (data.message || data.error || 'Failed to update bus'));
                }
            })
            .catch(error => {
                console.error('❌ Fetch error:', error);
                alert('❌ System error: Failed to update bus');
            });
        });
        
        // Close modal when clicking outside
        window.onclick = function(event) {
            const addModal = document.getElementById('addModal');
            const editModal = document.getElementById('editModal');
            if (event.target === addModal) {
                closeModal('addModal');
            }
            if (event.target === editModal) {
                closeModal('editModal');
            }
        }
    </script>
</body>
</html>