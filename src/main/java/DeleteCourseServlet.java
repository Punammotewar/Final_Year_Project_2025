import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/deleteCourseServlet")
public class DeleteCourseServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String courseName = request.getParameter("courseName");

        PreparedStatement deleteRoomsStmt = null;
        PreparedStatement deleteSubjectsStmt = null;
        PreparedStatement deletePracticalsStmt = null;
        PreparedStatement deleteFacultyStmt = null;
        PreparedStatement deleteCourseStmt = null;

        try (Connection conn = DBConnection.getConnection()) { // Use DBConnection class
            // Start transaction
            conn.setAutoCommit(false);

            // Delete related rows in the rooms table (where department = courseName)
            String deleteRoomsSql = "DELETE FROM rooms WHERE department = ?";
            deleteRoomsStmt = conn.prepareStatement(deleteRoomsSql);
            deleteRoomsStmt.setString(1, courseName);
            deleteRoomsStmt.executeUpdate();

            // Delete related rows in the subjects table (where department = courseName)
            String deleteSubjectsSql = "DELETE FROM subjects WHERE department = ?";
            deleteSubjectsStmt = conn.prepareStatement(deleteSubjectsSql);
            deleteSubjectsStmt.setString(1, courseName);
            deleteSubjectsStmt.executeUpdate();

            // Delete related rows in the practicals table (where department = courseName)
            String deletePracticalsSql = "DELETE FROM practicals WHERE department = ?";
            deletePracticalsStmt = conn.prepareStatement(deletePracticalsSql);
            deletePracticalsStmt.setString(1, courseName);
            deletePracticalsStmt.executeUpdate();

            // Delete related rows in the faculty table (where department = courseName)
            String deleteFacultySql = "DELETE FROM faculty WHERE department = ?";
            deleteFacultyStmt = conn.prepareStatement(deleteFacultySql);
            deleteFacultyStmt.setString(1, courseName);
            deleteFacultyStmt.executeUpdate();

            // Finally, delete the course from the courses table
            String deleteCourseSql = "DELETE FROM courses WHERE name = ?";
            deleteCourseStmt = conn.prepareStatement(deleteCourseSql);
            deleteCourseStmt.setString(1, courseName);
            deleteCourseStmt.executeUpdate();

            // Commit transaction
            conn.commit();

            // Redirect to manage courses page
            response.sendRedirect("manageCourses.jsp");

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
            try { if (deleteCourseStmt != null) deleteCourseStmt.close(); } catch (Exception e) { }
            try { if (deleteRoomsStmt != null) deleteRoomsStmt.close(); } catch (Exception e) { }
            try { if (deleteSubjectsStmt != null) deleteSubjectsStmt.close(); } catch (Exception e) { }
            try { if (deletePracticalsStmt != null) deletePracticalsStmt.close(); } catch (Exception e) { }
            try { if (deleteFacultyStmt != null) deleteFacultyStmt.close(); } catch (Exception e) { }
        }
    }
}
