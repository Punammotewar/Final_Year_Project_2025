import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/ManagePracticalServlet")
public class ManagePracticalServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        // Retrieve form parameters
        String practicalCode = request.getParameter("practicalCode");
        String practicalName = request.getParameter("practicalName");
        String department = request.getParameter("department");
        String semester = request.getParameter("semester");
        String faculty = request.getParameter("faculty");

        // Declare Connection and PreparedStatement
        Connection conn = null;
        PreparedStatement pstmt = null;

        try {
            // Get connection from DBConnection class
            conn = DBConnection.getConnection();

            // SQL query to insert a new practical
            String sql = "INSERT INTO practicals (practicalCode, practicalName, department, semester, faculty) VALUES (?, ?, ?, ?, ?)";

            // Prepare statement
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, practicalCode);
            pstmt.setString(2, practicalName);
            pstmt.setString(3, department);
            pstmt.setInt(4, Integer.parseInt(semester)); // Changed to parse to int
            pstmt.setString(5, faculty);

            // Execute the query
            pstmt.executeUpdate();

            // Redirect to managePractical.jsp after successful insertion
            response.sendRedirect("managePractical.jsp");

        } catch (Exception e) {
            e.printStackTrace();
            // Redirect to error page in case of failure (optional)
            response.sendRedirect("errorPage.jsp");
        } finally {
            // Close resources
            try { if (pstmt != null) pstmt.close(); } catch (Exception e) { }
            try { if (conn != null) conn.close(); } catch (Exception e) { }
        }
    }
}
