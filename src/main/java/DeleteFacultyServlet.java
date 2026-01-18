import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/deleteFacultyServlet")
public class DeleteFacultyServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String facultyName = request.getParameter("name");

        PreparedStatement deleteFacultyStmt = null;
        PreparedStatement deleteSubjectsStmt = null;
        PreparedStatement deletePracticalsStmt = null;

        try (Connection conn = DBConnection.getConnection()) { // Use DBConnection class
            // Start transaction
            conn.setAutoCommit(false);

            // Remove references in the subjects table
            String updateSubjectsSql = "UPDATE subjects SET faculty = NULL WHERE faculty = ?";
            deleteSubjectsStmt = conn.prepareStatement(updateSubjectsSql);
            deleteSubjectsStmt.setString(1, facultyName);
            deleteSubjectsStmt.executeUpdate();

            // Remove references in the practicals table
            String updatePracticalsSql = "UPDATE practicals SET faculty = NULL WHERE faculty = ?";
            deletePracticalsStmt = conn.prepareStatement(updatePracticalsSql);
            deletePracticalsStmt.setString(1, facultyName);
            deletePracticalsStmt.executeUpdate();

            // Delete the faculty from the faculty table
            String deleteFacultySql = "DELETE FROM faculty WHERE name = ?";
            deleteFacultyStmt = conn.prepareStatement(deleteFacultySql);
            deleteFacultyStmt.setString(1, facultyName);
            deleteFacultyStmt.executeUpdate();

            // Commit transaction
            conn.commit();

            // Redirect to manage faculty page
            response.sendRedirect("manageFaculty.jsp");

        } catch (Exception e) {
            // Rollback transaction in case of error
            try {
                if (DBConnection.getConnection() != null) {
                    DBConnection.getConnection().rollback();
                }
            } catch (Exception rollbackEx) {
                rollbackEx.printStackTrace();
            }
            e.printStackTrace();
            response.getWriter().write("An error occurred: " + e.getMessage());
        } finally {
            // Close prepared statements
            try { if (deleteFacultyStmt != null) deleteFacultyStmt.close(); } catch (Exception e) { }
            try { if (deleteSubjectsStmt != null) deleteSubjectsStmt.close(); } catch (Exception e) { }
            try { if (deletePracticalsStmt != null) deletePracticalsStmt.close(); } catch (Exception e) { }
        }
    }
}
