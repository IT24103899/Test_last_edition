package filter;

import jakarta.servlet.*;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;

public class SecurityFilter implements Filter {
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        
        HttpServletRequest httpRequest = (HttpServletRequest) request;
        HttpServletResponse httpResponse = (HttpServletResponse) response;
        HttpSession session = httpRequest.getSession(false);
        
        String loginURL = httpRequest.getContextPath() + "/jsp/login.jsp";
        
        boolean loggedIn = (session != null && session.getAttribute("loggedInUser") != null);
        boolean isLoginRequest = httpRequest.getRequestURI().endsWith("loginServlet");
        boolean isLoginPage = httpRequest.getRequestURI().endsWith("login.jsp");
        
        if (loggedIn || isLoginRequest || isLoginPage) {
            // User is logged in or trying to log in
            chain.doFilter(request, response);
        } else {
            // Redirect to login page
            httpResponse.sendRedirect(loginURL);
        }
    }
    
    public void init(FilterConfig config) throws ServletException {
        // No initialization needed
    }
    
    public void destroy() {
        // No cleanup needed
    }
}