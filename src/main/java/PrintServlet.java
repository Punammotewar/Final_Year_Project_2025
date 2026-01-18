import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/PrintServlet")
public class PrintServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession();
        String department = request.getParameter("department");
        Integer semesterObj = Integer.parseInt(request.getParameter("semester"));
        String timetableStr = request.getParameter("timetable");
        String timeSlotsStr = request.getParameter("timeSlots");

        if (department == null || semesterObj == null || timetableStr == null || timeSlotsStr == null) {
            response.getWriter().write("Session attributes are missing.");
            return;
        }

        int semester = semesterObj;
        String[][] timetable = parseTimetableString(timetableStr);
        String[] timeSlots = parseTimeSlotsString(timeSlotsStr);

        // Ensure parsed timetable and time slots are not null
        if (timetable == null || timeSlots == null) {
            response.getWriter().write("Failed to parse timetable or time slots.");
            return;
        }

        // Set response content type to HTML
        response.setContentType("text/html;charset=UTF-8");

        // Generate HTML content for the timetable
        StringBuilder htmlContent = new StringBuilder();
        htmlContent.append("<html><head><title>Print Timetable</title>");
        htmlContent.append("<style>");
        htmlContent.append("body { font-family: 'Roboto', sans-serif; background-color: #f8f9fa; }");
        htmlContent.append("table { width: 100%; border-collapse: collapse; margin-bottom: 20px; }");
        htmlContent.append("th, td { border: 1px solid #dee2e6; padding: 10px; text-align: center; }");
        htmlContent.append("th { background-color: #e9ecef; color: #495057; }");
        htmlContent.append("h2 { color: #343a40; margin-bottom: 20px; text-align: center; }");
        htmlContent.append(".print-button { display: block; margin: 20px auto; padding: 10px 20px; background-color: #007bff; color: white; border: none; border-radius: 5px; cursor: pointer; font-size: 16px; }");
        htmlContent.append(".print-button:hover { background-color: #0056b3; }");
        htmlContent.append("@media print { .print-button { display: none; } }");
        htmlContent.append("</style>");
        htmlContent.append("</head><body>");
        htmlContent.append("<h2>Timetable for Department: ").append(department).append(", Semester: ").append(semester).append("</h2>");
        htmlContent.append("<table><thead><tr><th>Day / Slot</th>");

        for (String timeSlot : timeSlots) {
            htmlContent.append("<th>").append(timeSlot).append("</th>");
        }

        htmlContent.append("</tr></thead><tbody>");

        String[] days = {"Monday", "Tuesday", "Wednesday", "Thursday", "Friday"};
        for (int i = 0; i < timetable.length; i++) {
            htmlContent.append("<tr><td>").append(days[i]).append("</td>");
            for (int j = 0; j < timetable[i].length; j++) {
                if (timeSlots[j].contains("Break")) {
                    htmlContent.append("<td>Break</td>");
                } else {
                    htmlContent.append("<td>").append(timetable[i][j] != null ? timetable[i][j] : "Free").append("</td>");
                }
            }
            htmlContent.append("</tr>");
        }

        htmlContent.append("</tbody></table>");
        htmlContent.append("<button onclick='window.print()' class='print-button'>Print Timetable</button>");
        htmlContent.append("</body></html>");

        // Write the HTML content to the response
        response.getWriter().write(htmlContent.toString());
    }

    private String[][] parseTimetableString(String timetableStr) {
        // Remove the surrounding brackets and split the string into rows
        String[] rows = timetableStr.substring(1, timetableStr.length() - 1).split("], \\[");
        String[][] timetable = new String[rows.length][];

        for (int i = 0; i < rows.length; i++) {
            // Remove any remaining brackets and split the row into individual elements
            timetable[i] = rows[i].replace("[", "").replace("]", "").split(", ");
        }

        return timetable;
    }

    private String[] parseTimeSlotsString(String timeSlotsStr) {
        // Remove the surrounding brackets and split the string into individual elements
        return timeSlotsStr.substring(1, timeSlotsStr.length() - 1).split(", ");
    }
}