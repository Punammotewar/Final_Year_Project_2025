import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/deletePracticalServlet")
public class DeletePracticalServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String practicalCode = request.getParameter("practicalCode");

        if (practicalCode == null || practicalCode.trim().isEmpty()) {
            response.getWriter().write("Invalid practical code.");
            return;
        }

        try (Connection conn = DBConnection.getConnection()) {
            // Start transaction
            conn.setAutoCommit(false);

            // Step 1: Delete the practical from the practicals table
            String deletePracticalSql = "DELETE FROM practicals WHERE practicalCode = ?";
            try (PreparedStatement deletePracticalStmt = conn.prepareStatement(deletePracticalSql)) {
                deletePracticalStmt.setString(1, practicalCode);

                int rowsAffected = deletePracticalStmt.executeUpdate();

                if (rowsAffected == 0) {
                    response.getWriter().write("Practical not found with code: " + practicalCode);
                    conn.rollback(); // Rollback if no rows were deleted
                    return;
                }

                // Commit transaction
                conn.commit();
                response.sendRedirect("managePractical.jsp");
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.getWriter().write("An error occurred: " + e.getMessage());
        }
    }
}
