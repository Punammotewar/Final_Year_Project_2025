import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/LoginServlet")
public class LoginServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String userId = request.getParameter("userId");
        String password = request.getParameter("password");

        Connection con = null;
        PreparedStatement pst = null;
        ResultSet rs = null;

        try {
            // Establish a connection to the database
            con = DBConnection.getConnection();

            // Prepare SQL query
            String sql = "SELECT password, role, isFirstLogin FROM Users WHERE userId = ?";
            pst = con.prepareStatement(sql);
            pst.setString(1, userId);

            // Execute the query
            rs = pst.executeQuery();

            if (rs.next()) {
                String dbPassword = rs.getString("password");
                String role = rs.getString("role");
                boolean isFirstLogin = rs.getBoolean("isFirstLogin");

                if (password.equals(dbPassword)) {
                    // Set session attributes
                    HttpSession session = request.getSession();
                    session.setAttribute("userId", userId);
                    session.setAttribute("role", role);
                    session.setAttribute("isFirstLogin", isFirstLogin);

                    // Redirect for first login (password change)
                    if (isFirstLogin) {
                        response.sendRedirect("login.jsp"); // Ensure this is called first
                    } else {
                        // Redirect based on role (only if it's not the first login)
                        switch (role.toLowerCase()) {
                            case "teacher":
                                response.sendRedirect("teacherDashboard.jsp");
                                break;
                            case "student":
                                response.sendRedirect("studentDashboard.jsp");
                                break;
                            case "admin":
                                response.sendRedirect("adminDashboard.jsp");
                                break;
                            default:
                                response.sendRedirect("login.jsp?error=roleNotFound");
                                break;
                        }
                    }
                } else {
                    response.sendRedirect("login.jsp?error=invalidCredentials");
                }
            } else {
                response.sendRedirect("login.jsp?error=userNotFound");
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("login.jsp?error=errorOccurred");
        } finally {
            // Close resources
            try { if (rs != null) rs.close(); } catch (Exception e) { }
            try { if (pst != null) pst.close(); } catch (Exception e) { }
            try { if (con != null) con.close(); } catch (Exception e) { }
        }
    }
}
