import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.HashMap;
import java.util.Map;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/ViewTimetableServlet")
public class ViewTimetableServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String department = request.getParameter("department");
        int semester = Integer.parseInt(request.getParameter("semester"));

        try (Connection connection = DBConnection.getConnection()) {
            String sql = "SELECT day, time_slot, subject_or_practical, faculty, room FROM timetable WHERE department = ? AND semester = ?";
            try (PreparedStatement statement = connection.prepareStatement(sql)) {
                statement.setString(1, department);
                statement.setInt(2, semester);
                try (ResultSet resultSet = statement.executeQuery()) {

                    Map<String, Map<String, String>> timetable = new HashMap<>();
                    while (resultSet.next()) {
                        String day = resultSet.getString("day");
                        String timeSlot = resultSet.getString("time_slot");
                        String subjectOrPractical = resultSet.getString("subject_or_practical");
                        String faculty = resultSet.getString("faculty");
                        String room = resultSet.getString("room");

                        timetable.computeIfAbsent(day, k -> new HashMap<>()).put(timeSlot, subjectOrPractical + " by " + faculty + " in " + room);
                    }
                    // Convert the timetable map to a 2D array
                    String[] days = {"Monday", "Tuesday", "Wednesday", "Thursday", "Friday"};
                    String[][] timetableArray = new String[days.length][];
                    for (int i = 0; i < days.length; i++) {
                        Map<String, String> dayTimetable = timetable.get(days[i]);
                        if (dayTimetable != null) {
                            timetableArray[i] = dayTimetable.values().toArray(new String[0]);
                        } else {
                            timetableArray[i] = new String[0]; // or fill with "Free" if necessary
                        }
                    }

                    // Get the time slots from the first day's timetable
                    String[] timeSlots = timetable.values().iterator().next().keySet().toArray(new String[0]);

                    HttpSession session = request.getSession();
                    session.setAttribute("timetable", timetableArray);
                    session.setAttribute("timeSlots", timeSlots);
                    session.setAttribute("department", department);
                    session.setAttribute("semester", semester);

                    response.sendRedirect("viewTimetable.jsp");
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
            response.getWriter().write("Error: " + e.getMessage());
        }
    }
}