import java.io.IOException;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@WebServlet("/PublishServlet")
public class PublishServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String dbUrl = "jdbc:mysql://localhost:3306/collegetimetable";
        String dbUser = "root";
        String dbPass = "20Sept@2003";  // Set your MySQL password

        String department = request.getParameter("department");
        String semester = request.getParameter("semester");
        String timetable = request.getParameter("timetable");
        String timeSlots = request.getParameter("timeSlots");

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection conn = DriverManager.getConnection(dbUrl, dbUser, dbPass);

            String sql = "INSERT INTO published_timetables (department, semester, timetable, timeSlots) VALUES (?, ?, ?, ?)";
            PreparedStatement stmt = conn.prepareStatement(sql);
            stmt.setString(1, department);
            stmt.setString(2, semester);
            stmt.setString(3, timetable);
            stmt.setString(4, timeSlots);

            stmt.executeUpdate();

            response.sendRedirect("adminDashboard.jsp");

            stmt.close();
            conn.close();

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("error.jsp");
        }
    }
}