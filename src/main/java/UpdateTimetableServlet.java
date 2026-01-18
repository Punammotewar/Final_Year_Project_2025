import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;

@WebServlet("/UpdateTimetableServlet")
public class UpdateTimetableServlet extends HttpServlet {
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession();

        String department = request.getParameter("department");
        String semester = request.getParameter("semester");
        String[][] timetable = (String[][]) session.getAttribute("timetable");
        String[] timeSlots = (String[]) session.getAttribute("timeSlots");

        // Update the timetable with new values from the form
        for (int i = 0; i < timetable.length; i++) {
            for (int j = 0; j < timetable[i].length; j++) {
                String newSubjectOrPractical = request.getParameter("timetable[" + i + "][" + j + "]");
                String newTeacher = request.getParameter("faculty[" + i + "][" + j + "]");
                String newRoomOrLab = request.getParameter("room[" + i + "][" + j + "]");
                
                // Combine the values in the desired format
                timetable[i][j] = newSubjectOrPractical + " by " + newTeacher + " in " + newRoomOrLab;
            }
        }

        // Save the updated timetable back to the session
        session.setAttribute("timetable", timetable);

        // Redirect back to the generated timetable page
        response.sendRedirect("showTimetable.jsp");
    }
}