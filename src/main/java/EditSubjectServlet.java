import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/editSubjectServlet")
public class EditSubjectServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        // Get parameters from the request
        String originalSubjectCode = request.getParameter("originalSubjectCode"); // Original subject code (primary key)
        String subjectCode = request.getParameter("subjectCode"); // Updated subject code
        String subjectName = request.getParameter("subjectName"); // Updated subject name
        String department = request.getParameter("department"); // Updated department
        int semester = Integer.parseInt(request.getParameter("semester")); // Updated semester
        String faculty = request.getParameter("faculty"); // Updated faculty

        // Validate input
        if (originalSubjectCode == null || subjectCode == null || subjectName == null || department == null || faculty == null || semester <= 0) {
            response.getWriter().write("Invalid input. Please provide valid subject details.");
            return;
        }

        try (Connection conn = DBConnection.getConnection()) {
            // SQL query to update subject details
            String sql = "UPDATE subjects SET subjectCode = ?, subjectName = ?, department = ?, semester = ?, faculty = ? WHERE subjectCode = ?";
            try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
                pstmt.setString(1, subjectCode);      // Updated subject code
                pstmt.setString(2, subjectName);      // Updated subject name
                pstmt.setString(3, department);       // Updated department
                pstmt.setInt(4, semester);            // Updated semester
                pstmt.setString(5, faculty);          // Updated faculty
                pstmt.setString(6, originalSubjectCode); // Use original subject code for WHERE clause

                // Execute the update
                int rowsUpdated = pstmt.executeUpdate();

                if (rowsUpdated > 0) {
                    // If update is successful, redirect to manage subjects page
                    response.sendRedirect("manageSubject.jsp");
                } else {
                    // If no rows were updated (e.g., invalid subject code)
                    response.getWriter().write("Error: Subject not found.");
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
            response.getWriter().write("Error: " + e.getMessage());
        }
    }
}
