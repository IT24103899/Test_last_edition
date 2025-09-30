package servlet;

import dao.UserDAO;
import model.User;
import jakarta.servlet.*;
import jakarta.servlet.http.*;
import java.io.*;

public class SingleUserServlet extends HttpServlet {
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        String idParam = request.getParameter("id");
        if (idParam == null || idParam.isEmpty()) {
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            return;
        }
        
        try {
            int id = Integer.parseInt(idParam);
            UserDAO userDAO = new UserDAO();
            User user = userDAO.getUserById(id);
            
            if (user == null) {
                response.setStatus(HttpServletResponse.SC_NOT_FOUND);
                return;
            }
            
            // Return user as JSON
            response.setContentType("application/json");
            PrintWriter out = response.getWriter();
            
            out.println("{");
            out.println("\"id\": " + user.getId() + ",");
            out.println("\"fullName\": \"" + (user.getFullName() != null ? user.getFullName() : "") + "\",");
            out.println("\"email\": \"" + (user.getEmail() != null ? user.getEmail() : "") + "\",");
            out.println("\"username\": \"" + user.getUsername() + "\",");
            out.println("\"role\": \"" + user.getRole() + "\"");
            out.println("}");
            
        } catch (Exception e) {
            e.printStackTrace();
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
        }
    }
}