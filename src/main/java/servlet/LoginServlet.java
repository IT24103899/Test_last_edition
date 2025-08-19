import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;

@WebServlet("/loginServlet")
public class LoginServlet extends HttpServlet {
    private static final String[][] USERS = {
            {"user1", "pass1"},
            {"admin", "admin123"}
    };

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String username = request.getParameter("username");
        String password = request.getParameter("password");
        System.out.println("Login attempt - Username: " + username + ", Password: " + password);

        boolean isValidUser = false;
        for (String[] user : USERS) {
            if (user[0].equalsIgnoreCase(username.trim()) && user[1].equalsIgnoreCase(password.trim())) {
                isValidUser = true;
                break;
            }
        }

        if (isValidUser) {
            HttpSession session = request.getSession();
            session.setAttribute("loggedInUser", username);
            System.out.println("Redirecting to: " + request.getContextPath() + "/jsp/dashboard.jsp");
            response.sendRedirect(request.getContextPath() + "/jsp/dashboard.jsp");
        } else {
            request.setAttribute("errorMessage", "Invalid username or password");
            request.getRequestDispatcher("/jsp/login.jsp").forward(request, response);
        }
    }
}