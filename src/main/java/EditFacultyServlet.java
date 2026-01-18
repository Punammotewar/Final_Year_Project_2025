import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/editFacultyServlet")
public class EditFacultyServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String originalName = request.getParameter("originalName");
        String name = request.getParameter("name");
        String email = request.getParameter("email");
        String department = request.getParameter("department");

        if (originalName == null || name == null || email == null || department == null || 
            originalName.trim().isEmpty() || name.trim().isEmpty() || email.trim().isEmpty() || department.trim().isEmpty()) {
            response.getWriter().write("Invalid input. Please provide valid faculty details.");
            return;
        }

        try (Connection conn = DBConnection.getConnection()) {
            // Start transaction
            conn.setAutoCommit(false);

            // Update the faculty table first
            updateFaculty(conn, originalName, name, email, department);

            // Update the subjects table
            updateSubjects(conn, originalName, name);

            // Update the practicals table
            updatePracticals(conn, originalName, name);

            // Commit transaction
            conn.commit();

            // Redirect to manage faculty page
            response.sendRedirect("manageFaculty.jsp");

        } catch (Exception e) {
            e.printStackTrace();
            response.getWriter().write("An error occurred: " + e.getMessage());
        }
    }

    private void updateFaculty(Connection conn, String originalName, String name, String email, String department) throws Exception {
        String sql = "UPDATE faculty SET name = ?, email = ?, department = ? WHERE name = ?";
        try (PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, name);
            stmt.setString(2, email);
            stmt.setString(3, department);
            stmt.setString(4, originalName);
            stmt.executeUpdate();
        }
    }

    private void updateSubjects(Connection conn, String originalName, String name) throws Exception {
        String sql = "UPDATE subjects SET faculty = ? WHERE faculty = ?";
        try (PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, name);
            stmt.setString(2, originalName);
            stmt.executeUpdate();
        }
    }

    private void updatePracticals(Connection conn, String originalName, String name) throws Exception {
        String sql = "UPDATE practicals SET faculty = ? WHERE faculty = ?";
        try (PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, name);
            stmt.setString(2, originalName);
            stmt.executeUpdate();
        }
    }
}
