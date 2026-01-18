import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/editPracticalServlet")
public class EditPracticalServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        // Get parameters from the request
        String originalPracticalCode = request.getParameter("originalPracticalCode");
        String practicalCode = request.getParameter("practicalCode");
        String practicalName = request.getParameter("practicalName");
        String department = request.getParameter("department");
        int semester = Integer.parseInt(request.getParameter("semester"));
        String faculty = request.getParameter("faculty");

        if (originalPracticalCode == null || practicalCode == null || practicalName == null ||
            department == null || faculty == null || semester <= 0) {
            response.getWriter().write("Invalid input. Please provide valid practical details.");
            return;
        }

        try (Connection conn = DBConnection.getConnection()) {
            // SQL query to update practical details
            String sql = "UPDATE practicals SET practicalCode = ?, practicalName = ?, department = ?, semester = ?, faculty = ? WHERE practicalCode = ?";
            try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
                pstmt.setString(1, practicalCode); 
                pstmt.setString(2, practicalName); 
                pstmt.setString(3, department);
                pstmt.setInt(4, semester);
                pstmt.setString(5, faculty);
                pstmt.setString(6, originalPracticalCode);

                // Execute the update
                int rowsUpdated = pstmt.executeUpdate();

                if (rowsUpdated > 0) {
                    // If update is successful, redirect to manage practical page
                    response.sendRedirect("managePractical.jsp");
                } else {
                    // If no rows were updated (e.g., invalid practical code)
                    response.getWriter().write("Error: Practical code not found.");
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
            response.getWriter().write("Error: " + e.getMessage());
        }
    }
}
