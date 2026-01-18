import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/addCourseServlet")
public class ManageCourseServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        // Retrieve form parameters
        String name = request.getParameter("name");
        int credits = Integer.parseInt(request.getParameter("credits"));
        
        // Declare Connection and PreparedStatement
        Connection conn = null;
        PreparedStatement pstmt = null;
        
        try {
            // Get connection from DBConnection class
            conn = DBConnection.getConnection();
            
            // SQL query to insert a new course
            String sql = "INSERT INTO courses (name, credits) VALUES (?, ?)";
            
            // Prepare statement
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, name);
            pstmt.setInt(2, credits);
            
            // Execute the query
            pstmt.executeUpdate();
            
            // Redirect to manageCourses.jsp after successful insertion
            response.sendRedirect("manageCourses.jsp");
            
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
