import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.LinkedHashMap;
import java.util.Map;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@WebServlet("/SavedTimetableServlet")
public class SavedTimetableServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        Map<String, Map<String, String>> timetable = new LinkedHashMap<>();
        String[] days = {"Monday", "Tuesday", "Wednesday", "Thursday", "Friday"};
        String[] timeSlots = {"9:00-10:00", "10:00-11:00", "11:00-12:00", "12:00-1:00", "2:00-3:00", "3:00-4:00"};

        try (Connection connection = DBConnection.getConnection()) {
            String sql = "SELECT day, time_slot, subject_or_practical FROM timetable";
            try (PreparedStatement statement = connection.prepareStatement(sql);
                 ResultSet resultSet = statement.executeQuery()) {
                while (resultSet.next()) {
                    String day = resultSet.getString("day");
                    String timeSlot = resultSet.getString("time_slot");
                    String subject = resultSet.getString("subject_or_practical");

                    timetable.putIfAbsent(day, new LinkedHashMap<>());
                    timetable.get(day).put(timeSlot, subject != null ? subject : "Free");
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
            request.setAttribute("error", "Database error: " + e.getMessage());
        }

        if (timetable.isEmpty()) {
            request.setAttribute("error", "No timetable data found.");
        }

        request.setAttribute("timetable", timetable);
        request.setAttribute("days", days);
        request.setAttribute("timeSlots", timeSlots);
        request.getRequestDispatcher("viewTimetable.jsp").forward(request, response);
    }
}