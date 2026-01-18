import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/deleteSubjectServlet")
public class DeleteSubjectServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String subjectCode = request.getParameter("subjectCode");

        if (subjectCode == null || subjectCode.trim().isEmpty()) {
            response.getWriter().write("Invalid subject code.");
            return;
        }

        try (Connection conn = DBConnection.getConnection()) {
            // Start transaction
            conn.setAutoCommit(false);

            // Step 1: Remove references in the practicals table
            try (PreparedStatement updatePracticalsStmt = conn.prepareStatement(
                    "UPDATE practicals SET faculty = NULL WHERE faculty IN (SELECT faculty FROM subjects WHERE subjectCode = ?)")) {
                updatePracticalsStmt.setString(1, subjectCode);
                updatePracticalsStmt.executeUpdate();
            }

            // Step 2: Delete the subject from the subjects table
            try (PreparedStatement deleteSubjectStmt = conn.prepareStatement(
                    "DELETE FROM subjects WHERE subjectCode = ?")) {
                deleteSubjectStmt.setString(1, subjectCode);
                int rowsDeleted = deleteSubjectStmt.executeUpdate();

                if (rowsDeleted == 0) {
                    response.getWriter().write("Subject not found: " + subjectCode);
                    conn.rollback();
                    return;
                }
            }

            // Commit transaction
            conn.commit();

            // Redirect to manage subjects page
            response.sendRedirect("manageSubject.jsp");

        } catch (Exception e) {
            e.printStackTrace();
            response.getWriter().write("An error occurred: " + e.getMessage());
        }
    }
}
