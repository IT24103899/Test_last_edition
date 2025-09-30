package servlet;

import jakarta.servlet.*;
import jakarta.servlet.http.*;
import java.io.*;

public class TestServlet extends HttpServlet {
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("text/html");
        PrintWriter out = response.getWriter();
        out.println("<h1>✅ SERVLET MAPPING WORKS!</h1>");
        out.println("<p>Servlet class: " + getClass().getName() + "</p>");
        out.println("<p>Context path: " + request.getContextPath() + "</p>");
    }
}