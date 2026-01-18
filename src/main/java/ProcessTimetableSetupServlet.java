import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.*;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/ProcessTimetableSetupServlet")
public class ProcessTimetableSetupServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession();

        String department = request.getParameter("department");
        String sessionType = request.getParameter("session");
        String yearStr = request.getParameter("year");

        if (department == null || department.isEmpty() || sessionType == null || sessionType.isEmpty() || yearStr == null || yearStr.isEmpty()) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Department, session type, and year are required.");
            return;
        }

        int year;
        try {
            year = Integer.parseInt(yearStr);
        } catch (NumberFormatException e) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid year format.");
            return;
        }

        List<Integer> validSemesters = new ArrayList<>();
        if ("Winter".equals(sessionType)) {
            validSemesters = Arrays.asList(3, 5, 7);
        } else if ("Summer".equals(sessionType)) {
            validSemesters = Arrays.asList(4, 6, 8);
        }

        try (Connection conn = DBConnection.getConnection()) {
            for (Integer semester : validSemesters) {
                Set<String> validSubjects = getValidSubjects(conn, department, semester);
                Set<String> validPracticals = getValidPracticals(conn, department, semester);
                Map<String, String> practicalNamesMap = getPracticalNames(conn, department, semester);

                // Process subjects
                String subjectNamesParam = request.getParameter("subjectNames_" + semester);
                if (subjectNamesParam != null && !subjectNamesParam.isEmpty()) {
                    String[] subjects = subjectNamesParam.split(",");
                    if (subjects.length > 0) {
                        for (String subject : subjects) {
                            if (!validSubjects.contains(subject)) {
                                response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid subject name: " + subject);
                                return;
                            }
                            try {
                                String slotsStr = request.getParameter("slots_" + subject + "_" + semester);
                                if (slotsStr == null || slotsStr.isEmpty()) {
                                    throw new NumberFormatException("Slots value is missing for subject: " + subject);
                                }
                                int slots = Integer.parseInt(slotsStr);
                                String type = request.getParameter("type_" + subject + "_" + semester);
                                String record = null;

                                if ("Professional Elective".equals(type)) {
                                    record = request.getParameter("record_" + subject + "_" + semester);
                                    if (record == null || record.isEmpty()) {
                                        response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Record selection is required for Professional Elective: " + subject);
                                        return;
                                    }
                                }

                                try (PreparedStatement stmt = conn.prepareStatement(
                                    "INSERT INTO setupSubject (department, session_type, year, semester, subject_name, slots, type, record) VALUES (?, ?, ?, ?, ?, ?, ?, ?)"
                                )) {
                                    stmt.setString(1, department);
                                    stmt.setString(2, sessionType);
                                    stmt.setInt(3, year);
                                    stmt.setInt(4, semester);
                                    stmt.setString(5, subject);
                                    stmt.setInt(6, slots);
                                    stmt.setString(7, type);
                                    stmt.setString(8, record);
                                    stmt.executeUpdate();
                                }

                            } catch (NumberFormatException e) {
                                response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid slots format for subject: " + subject);
                                return;
                            } catch (SQLException e) {
                                response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "Database error for subject: " + subject);
                                e.printStackTrace();
                                return;
                            }
                        }
                    }
                }

                // Process practicals
                String practicalCodesParam = request.getParameter("practicalCodes_" + semester);
                if (practicalCodesParam != null && !practicalCodesParam.isEmpty()) {
                    String[] practicals = practicalCodesParam.split(",");
                    if (practicals.length > 0) {
                        for (String practical : practicals) {
                            if (!validPracticals.contains(practical)) {
                                response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid practical code: " + practical);
                                return;
                            }
                            
                            String practicalName = practicalNamesMap.get(practical);
                            if (practicalName == null) {
                                response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Practical name not found for code: " + practical);
                                return;
                            }

                            try {
                                String slotsStr = request.getParameter("slots_" + practical + "_" + semester);
                                if (slotsStr == null || slotsStr.isEmpty()) {
                                    throw new NumberFormatException("Slots value is missing for practical: " + practical);
                                }
                                int slots = Integer.parseInt(slotsStr);
                                String[] batchesArray = request.getParameterValues("batch_" + practical + "_" + semester);
                                String batches = String.join(",", batchesArray != null ? batchesArray : new String[]{});
                                String type = request.getParameter("type_" + practical + "_" + semester);
                                String lab = request.getParameter("lab_" + practical + "_" + semester);
                                String record = null;

                                if ("Professional Elective".equals(type)) {
                                    record = request.getParameter("record_" + practical + "_" + semester);
                                    if (record == null || record.isEmpty()) {
                                        response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Record selection is required for Professional Elective: " + practical);
                                        return;
                                    }
                                }

                                try (PreparedStatement stmt = conn.prepareStatement(
                                    "INSERT INTO setupPractical (department, session_type, year, semester, practical_code, practical_name, slots, batches, type, lab, record) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)"
                                )) {
                                    stmt.setString(1, department);
                                    stmt.setString(2, sessionType);
                                    stmt.setInt(3, year);
                                    stmt.setInt(4, semester);
                                    stmt.setString(5, practical);
                                    stmt.setString(6, practicalName); // Using the actual practical name here
                                    stmt.setInt(7, slots);
                                    stmt.setString(8, batches);
                                    stmt.setString(9, type);
                                    stmt.setString(10, lab);
                                    stmt.setString(11, record);
                                    stmt.executeUpdate();
                                }

                            } catch (NumberFormatException e) {
                                response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid format for practical: " + practical);
                                return;
                            } catch (SQLException e) {
                                response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "Database error for practical: " + practical);
                                e.printStackTrace();
                                return;
                            }
                        }
                    }
                }
            }

        } catch (SQLException e) {
            e.printStackTrace();
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "Database error.");
            return;
        }

        session.setAttribute("department", department);
        session.setAttribute("sessionType", sessionType);
        session.setAttribute("year", year);

        response.sendRedirect("GenerateTimetableServlet");
    }

    private Set<String> getValidSubjects(Connection conn, String department, int semester) throws SQLException {
        Set<String> validSubjects = new HashSet<>();
        try (PreparedStatement stmt = conn.prepareStatement("SELECT subjectName FROM subjects WHERE department = ? AND semester = ?")) {
            stmt.setString(1, department);
            stmt.setInt(2, semester);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    validSubjects.add(rs.getString("subjectName"));
                }
            }
        }
        return validSubjects;
    }

    private Set<String> getValidPracticals(Connection conn, String department, int semester) throws SQLException {
        Set<String> validPracticals = new HashSet<>();
        try (PreparedStatement stmt = conn.prepareStatement("SELECT practicalCode FROM practicals WHERE department = ? AND semester = ?")) {
            stmt.setString(1, department);
            stmt.setInt(2, semester);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    validPracticals.add(rs.getString("practicalCode"));
                }
            }
        }
        return validPracticals;
    }

    private Map<String, String> getPracticalNames(Connection conn, String department, int semester) throws SQLException {
        Map<String, String> practicalNames = new HashMap<>();
        try (PreparedStatement stmt = conn.prepareStatement(
                "SELECT practicalCode, practicalName FROM practicals WHERE department = ? AND semester = ?")) {
            stmt.setString(1, department);
            stmt.setInt(2, semester);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    practicalNames.put(rs.getString("practicalCode"), rs.getString("practicalName"));
                }
            }
        }
        return practicalNames;
    }
}