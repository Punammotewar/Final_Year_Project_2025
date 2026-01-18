import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/ChangePasswordServlet")
public class ChangePasswordServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession(false);

        if (session == null || session.getAttribute("userId") == null) {
            // Redirect to login page if session is invalid
            response.sendRedirect("login.jsp?error=sessionExpired");
            return;
        }

        String userId = (String) session.getAttribute("userId");
        String newPassword = request.getParameter("newPassword");

        try (Connection con = DBConnection.getConnection()) { // Use DBConnection class to get a connection
            // Update the user's password and set isFirstLogin to false
            String sql = "UPDATE Users SET password = ?, isFirstLogin = ? WHERE userId = ?";
            try (PreparedStatement pst = con.prepareStatement(sql)) {
                pst.setString(1, newPassword);
                pst.setBoolean(2, false);
                pst.setString(3, userId);

                int rowsAffected = pst.executeUpdate();

                if (rowsAffected > 0) {
                    // Invalidate the first login attribute
                    session.setAttribute("isFirstLogin", false);
                    // Redirect to the user's dashboard based on role
                    String role = (String) session.getAttribute("role");

                    if ("teacher".equalsIgnoreCase(role)) {
                        response.sendRedirect("teacherDashboard.jsp?message=passwordChanged");
                    } else if ("student".equalsIgnoreCase(role)) {
                        response.sendRedirect("studentDashboard.jsp?message=passwordChanged");
                    } else if ("admin".equalsIgnoreCase(role)) {
                        response.sendRedirect("adminDashboard.jsp?message=passwordChanged");
                    }
                } else {
                    response.sendRedirect("login.jsp?error=passwordUpdateFailed");
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("login.jsp?error=errorOccurred");
        }
    }
}
