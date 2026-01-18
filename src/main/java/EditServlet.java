import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;

@WebServlet("/EditServlet")
public class EditServlet extends HttpServlet {
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession();

        String department = request.getParameter("department");
        String semester = request.getParameter("semester");
        String[][] timetable = (String[][]) session.getAttribute("timetable");
        String[] timeSlots = (String[]) session.getAttribute("timeSlots");

        if (timeSlots == null) {
            response.getWriter().write("Time slots not set in session.");
            return;
        }

        try {
            DataRetriever dataRetriever = new DataRetriever();
            List<String> subjects = dataRetriever.getSubjects(department, Integer.parseInt(semester));
            List<String> practicals = dataRetriever.getPracticalNames(department, Integer.parseInt(semester));
            List<String> rooms = dataRetriever.getRooms();
            List<String> labs = dataRetriever.getLabs();
            List<String> faculty = dataRetriever.getFaculty(); // Assuming this method exists to get faculty list

            request.setAttribute("department", department);
            request.setAttribute("semester", semester);
            request.setAttribute("timetable", timetable);
            request.setAttribute("timeSlots", timeSlots);
            request.setAttribute("subjects", subjects);
            request.setAttribute("practicals", practicals);
            request.setAttribute("rooms", rooms);
            request.setAttribute("labs", labs);
            request.setAttribute("faculty", faculty); // Adding faculty to attributes

            // Forward to editTimetable.jsp
            request.getRequestDispatcher("editTimetable.jsp").forward(request, response);
        } catch (Exception e) {
            e.printStackTrace();
            response.getWriter().write("Error: " + e.getMessage());
        }
    }
}