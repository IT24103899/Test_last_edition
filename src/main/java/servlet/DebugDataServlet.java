package servlet;

import dao.UserDAO;
import model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.io.PrintWriter;
import java.util.List;

public class DebugDataServlet extends HttpServlet {
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        response.setContentType("text/html");
        PrintWriter out = response.getWriter();
        
        out.println("<!DOCTYPE html>");
        out.println("<html><head><title>Debug Data Comparison</title>");
        out.println("<style>table{border-collapse:collapse;width:100%;margin:20px 0;}th,td{border:1px solid #ddd;padding:8px;text-align:left;}th{background:#f2f2f2;}.section{margin:30px 0;}</style>");
        out.println("</head><body>");
        
        try {
            UserDAO userDAO = new UserDAO();
            List<User> users = userDAO.getAllUsers();
            
            // 1. Backend Database Data
            out.println("<div class='section'>");
            out.println("<h2>1. Backend Database Data (Raw from DAO)</h2>");
            out.println("<table>");
            out.println("<tr><th>ID</th><th>Username</th><th>Full Name</th><th>Email</th><th>Role</th><th>Created At</th></tr>");
            
            for (User user : users) {
                out.println("<tr>");
                out.println("<td>" + user.getId() + "</td>");
                out.println("<td>" + (user.getUsername() != null ? user.getUsername() : "NULL") + "</td>");
                out.println("<td>" + (user.getFullName() != null ? user.getFullName() : "NULL") + "</td>");
                out.println("<td>" + (user.getEmail() != null ? user.getEmail() : "NULL") + "</td>");
                out.println("<td>" + (user.getRole() != null ? user.getRole() : "NULL") + "</td>");
                out.println("<td>" + (user.getCreatedAt() != null ? user.getCreatedAt() : "NULL") + "</td>");
                out.println("</tr>");
            }
            out.println("</table>");
            out.println("</div>");
            
            // 2. Backend JSON Output
            out.println("<div class='section'>");
            out.println("<h2>2. Backend JSON Output (What Servlet Returns)</h2>");
            out.println("<pre id='jsonOutput'>Loading...</pre>");
            out.println("</div>");
            
            // 3. Frontend Received Data
            out.println("<div class='section'>");
            out.println("<h2>3. Frontend Received Data (What JavaScript Gets)</h2>");
            out.println("<table id='frontendTable'>");
            out.println("<tr><th>ID</th><th>Username</th><th>Full Name</th><th>Email</th><th>Role</th><th>Created At</th></tr>");
            out.println("<tbody id='frontendData'>Loading...</tbody>");
            out.println("</table>");
            out.println("</div>");
            
        } catch (Exception e) {
            out.println("<h2 style='color:red'>Error: " + e.getMessage() + "</h2>");
            e.printStackTrace();
        }
        
        // JavaScript to fetch and display JSON data
        out.println("<script>");
        out.println("fetch('/Test/user-data')");
        out.println(".then(response => response.json())");
        out.println(".then(data => {");
        out.println("  document.getElementById('jsonOutput').textContent = JSON.stringify(data, null, 2);");
        out.println("  const tbody = document.getElementById('frontendData');");
        out.println("  tbody.innerHTML = '';");
        out.println("  data.users.forEach(user => {");
        out.println("    const row = document.createElement('tr');");
        out.println("    row.innerHTML = `");
        out.println("      <td>${user.id || 'NULL'}</td>");
        out.println("      <td>${user.username || 'NULL'}</td>");
        out.println("      <td>${user.fullName || 'NULL'}</td>");
        out.println("      <td>${user.email || 'NULL'}</td>");
        out.println("      <td>${user.role || 'NULL'}</td>");
        out.println("      <td>${user.createdAt || 'NULL'}</td>");
        out.println("    `;");
        out.println("    tbody.appendChild(row);");
        out.println("  });");
        out.println("})");
        out.println(".catch(error => {");
        out.println("  document.getElementById('jsonOutput').textContent = 'Error: ' + error.message;");
        out.println("  document.getElementById('frontendData').innerHTML = '<tr><td colspan=\"6\">Error loading data</td></tr>';");
        out.println("});");
        out.println("</script>");
        
        out.println("</body></html>");
    }
}