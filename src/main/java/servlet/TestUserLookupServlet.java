package servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.*;

public class TestUserLookupServlet extends HttpServlet {
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        response.setContentType("text/html");
        response.setCharacterEncoding("UTF-8");
        
        StringBuilder html = new StringBuilder();
        html.append("<h2>Users in Database:</h2>");
        html.append("<table border='1'>");
        html.append("<tr><th>ID</th><th>Username</th><th>Full Name</th><th>Email</th></tr>");
        
        try (Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/bus_management", "root", "")) {
            String query = "SELECT id, username, full_name, email FROM users LIMIT 10";
            try (PreparedStatement stmt = conn.prepareStatement(query)) {
                ResultSet rs = stmt.executeQuery();
                while (rs.next()) {
                    html.append("<tr>");
                    html.append("<td>").append(rs.getInt("id")).append("</td>");
                    html.append("<td>").append(rs.getString("username")).append("</td>");
                    html.append("<td>").append(rs.getString("full_name")).append("</td>");
                    html.append("<td>").append(rs.getString("email")).append("</td>");
                    html.append("</tr>");
                }
            }
        } catch (SQLException e) {
            html.append("<tr><td colspan='4'>Error: ").append(e.getMessage()).append("</td></tr>");
        }
        
        html.append("</table>");
        response.getWriter().write(html.toString());
    }
}