import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/ManageFacultyServlet")
public class ManageFacultyServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        // Retrieve form parameters
        String name = request.getParameter("name");
        String email = request.getParameter("email");
        String department = request.getParameter("department"); // Added to retrieve the department
        
        // Declare Connection and PreparedStatement
        Connection conn = null;
        PreparedStatement pstmt = null;

        try {
            // Get connection from DBConnection class
            conn = DBConnection.getConnection();

            // SQL query to insert a new faculty member
            String sql = "INSERT INTO faculty (name, email, department) VALUES (?, ?, ?)";

            // Prepare statement
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, name);
            pstmt.setString(2, email);
            pstmt.setString(3, department); // Set the department value

            // Execute the query
            pstmt.executeUpdate();

            // Redirect to manageFaculty.jsp after successful insertion
            response.sendRedirect("manageFaculty.jsp");

        } catch (Exception e) {
            e.printStackTrace();
            // In case of error, redirect to an error page (optional)
            response.sendRedirect("errorPage.jsp");
        } finally {
            // Close resources
            try { if (pstmt != null) pstmt.close(); } catch (Exception e) { }
            try { if (conn != null) conn.close(); } catch (Exception e) { }
        }
    }
}
