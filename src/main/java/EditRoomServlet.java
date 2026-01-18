import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/editRoomServlet")
public class EditRoomServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        // Get parameters from the request
        String originalName = request.getParameter("originalName"); // Original room name
        String name = request.getParameter("name"); // Updated name (if user modifies it)
        String type = request.getParameter("type");
        int capacity = Integer.parseInt(request.getParameter("capacity"));
        String department = request.getParameter("department");

        // Validate input
        if (originalName == null || name == null || type == null || department == null || capacity <= 0) {
            response.getWriter().write("Invalid input. Please provide valid room details.");
            return;
        }

        try (Connection conn = DBConnection.getConnection()) {
            // SQL query to update room details
            String sql = "UPDATE rooms SET name = ?, type = ?, capacity = ?, department = ? WHERE name = ?";
            try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
                pstmt.setString(1, name);      // Updated room name
                pstmt.setString(2, type);      // Updated room type
                pstmt.setInt(3, capacity);     // Updated capacity
                pstmt.setString(4, department); // Updated department
                pstmt.setString(5, originalName); // Use original room name for WHERE clause

                // Execute the update
                int rowsUpdated = pstmt.executeUpdate();

                if (rowsUpdated > 0) {
                    // If update is successful, redirect to manage rooms page
                    response.sendRedirect("manageRooms.jsp");
                } else {
                    // If no rows were updated (e.g., invalid room name)
                    response.getWriter().write("Error: Room not found.");
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
            response.getWriter().write("Error: " + e.getMessage());
        }
    }
}
