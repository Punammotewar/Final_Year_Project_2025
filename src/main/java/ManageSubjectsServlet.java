import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/ManageSubjectsServlet")
public class ManageSubjectsServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        // Retrieve form parameters
        String subjectCode = request.getParameter("subjectCode");
        String subjectName = request.getParameter("subjectName");
        String department = request.getParameter("department");
        String semester = request.getParameter("semester");
        String faculty = request.getParameter("faculty");

        // Declare Connection and PreparedStatement
        Connection conn = null;
        PreparedStatement pstmt = null;

        try {
            // Get connection from DBConnection class
            conn = DBConnection.getConnection();

            // SQL query to insert a new subject
            String sql = "INSERT INTO subjects (subjectCode, subjectName, department, semester, faculty) VALUES (?, ?, ?, ?, ?)";

            // Prepare statement
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, subjectCode);
            pstmt.setString(2, subjectName);
            pstmt.setString(3, department);
            pstmt.setInt(4, Integer.parseInt(semester)); // Convert semester to integer
            pstmt.setString(5, faculty);

            // Execute the query
            pstmt.executeUpdate();

            // Redirect to manageSubject.jsp after successful insertion
            response.sendRedirect("manageSubject.jsp");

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
