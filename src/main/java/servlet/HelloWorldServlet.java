package servlet;

import jakarta.servlet.*;
import jakarta.servlet.http.*;
import java.io.*;

public class HelloWorldServlet extends HttpServlet {
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("text/html");
        PrintWriter out = response.getWriter();
        out.println("<h1>✅ HELLO WORLD - SERVLET WORKING!</h1>");
        out.println("<p>If you see this, your servlet mapping is CORRECT</p>");
    }
}