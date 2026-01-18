import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/editCourseServlet")
public class EditCourseServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String originalName = request.getParameter("originalName");
        String name = request.getParameter("name");
        String creditsStr = request.getParameter("credits");

        if (originalName == null || name == null || creditsStr == null || originalName.trim().isEmpty() || name.trim().isEmpty()) {
            response.getWriter().write("Invalid input. Please provide valid course details.");
            return;
        }

        int credits;
        try {
            credits = Integer.parseInt(creditsStr);
        } catch (NumberFormatException e) {
            response.getWriter().write("Invalid credits value.");
            return;
        }

        try (Connection conn = DBConnection.getConnection()) {
            // Start transaction
            conn.setAutoCommit(false);

            // Update queries
            updateRooms(conn, originalName);
            updateCourses(conn, originalName, name, credits);
            updateSubjects(conn, originalName, name);
            updatePracticals(conn, originalName, name);

            // Commit transaction
            conn.commit();

            // Redirect to manage courses page
            response.sendRedirect("manageCourses.jsp");

        } catch (Exception e) {
            e.printStackTrace();
            response.getWriter().write("An error occurred: " + e.getMessage());
        }
    }

    private void updateRooms(Connection conn, String originalName) throws Exception {
        String sql = "UPDATE rooms SET department = NULL WHERE department = ?";
        try (PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, originalName);
            stmt.executeUpdate();
        }
    }

    private void updateCourses(Connection conn, String originalName, String name, int credits) throws Exception {
        String sql = "UPDATE courses SET name = ?, credits = ? WHERE name = ?";
        try (PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, name);
            stmt.setInt(2, credits);
            stmt.setString(3, originalName);
            stmt.executeUpdate();
        }
    }

    private void updateSubjects(Connection conn, String originalName, String name) throws Exception {
        String sql = "UPDATE subjects SET department = ? WHERE department = ?";
        try (PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, name);
            stmt.setString(2, originalName);
            stmt.executeUpdate();
        }
    }

    private void updatePracticals(Connection conn, String originalName, String name) throws Exception {
        String sql = "UPDATE practicals SET department = ? WHERE department = ?";
        try (PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, name);
            stmt.setString(2, originalName);
            stmt.executeUpdate();
        }
    }
}
