import java.io.IOException;
import java.lang.reflect.Type;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.*;
import java.util.stream.Collectors;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import com.google.gson.Gson;
import com.google.gson.reflect.TypeToken;

@WebServlet("/GenerateTimetableServlet")
public class GenerateTimetableServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        doPost(request, response);
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession();
        String department = (String) session.getAttribute("department");
        String sessionType = (String) session.getAttribute("sessionType");
        Integer year = (Integer) session.getAttribute("year");

        if (department == null || sessionType == null || year == null) {
            response.getWriter().write("Department, session type, or year not set in session.");
            return;
        }

        List<Integer> validSemesters = getValidSemesters(sessionType);
        if (validSemesters == null) {
            response.getWriter().write("Invalid session type.");
            return;
        }

        try {
            DataRetriever dataRetriever = new DataRetriever();
            List<String> timeSlots = Arrays.asList(Timetable.TIME_SLOTS);
            Map<Integer, String> semesterErrors = new HashMap<>();
            Map<Integer, String> generationLogs = new HashMap<>();

            for (Integer semester : validSemesters) {
                System.out.println("\n=== Generating timetable for Department: " + department + 
                                 ", Semester: " + semester + ", Year: " + year + " ===");
                
                try {
                    // Retrieve all necessary data
                    TimetableData data = retrieveTimetableData(department, sessionType, year, semester, dataRetriever);
                    
                    // Enhance and validate batch data
                    validateAndEnhanceBatchData(data, semester);
                    
                    if (!validateTimetableData(data, semester)) {
                        String error = "Insufficient data for timetable generation";
                        semesterErrors.put(semester, error);
                        generationLogs.put(semester, error);
                        continue;
                    }

                    // Generate timetable
                    Timetable timetable = generateTimetableWithGA(data, department, sessionType, year, semester);
                    
                    if (timetable == null) {
                        String error = "Failed to generate timetable";
                        semesterErrors.put(semester, error);
                        generationLogs.put(semester, error);
                        continue;
                    }

                    // Store the generated timetable
                    storeTimetableInDatabase(department, sessionType, year, semester, timetable);
                    String successMsg = "Successfully generated timetable with " + 
                                       data.practicals.size() + " practicals (" + 
                                       getBatchAssignmentSummary(data.practicalBatches) + ") and " + 
                                       data.subjects.size() + " subjects";
                    generationLogs.put(semester, successMsg);
                    
                    System.out.println(successMsg);
                    timetable.printTimetable();

                } catch (Exception e) {
                    String error = "Error generating timetable: " + e.getMessage();
                    semesterErrors.put(semester, error);
                    generationLogs.put(semester, error);
                    e.printStackTrace();
                }
            }

            // Set session attributes
            setSessionAttributes(session, department, sessionType, year, validSemesters, timeSlots);
            
            // Add debug information
            request.setAttribute("generationLogs", generationLogs);
            if (!semesterErrors.isEmpty()) {
                request.setAttribute("generationErrors", semesterErrors);
            }
            
            // Forward to display page
            request.getRequestDispatcher("showTimetable.jsp").forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();
            response.getWriter().write("Error: " + e.getMessage());
        }
    }

    private String getBatchAssignmentSummary(Map<String, List<String>> practicalBatches) {
        int withBatches = 0;
        int withAll = 0;
        
        for (Map.Entry<String, List<String>> entry : practicalBatches.entrySet()) {
            if (entry.getValue().size() == 1 && entry.getValue().get(0).equals("A")) {
                withAll++;
            } else {
                withBatches++;
            }
        }
        
        return withBatches + " with specific batches, " + withAll + " using 'A'";
    }

    private void validateAndEnhanceBatchData(TimetableData data, int semester) {
        // Ensure all practicals have batch definitions
        List<String> missingBatchPracticals = new ArrayList<>();
        List<String> emptyBatchPracticals = new ArrayList<>();
        
        for (String practical : data.practicals) {
            if (!data.practicalBatches.containsKey(practical)) {
                missingBatchPracticals.add(practical);
                data.practicalBatches.put(practical, Collections.singletonList("A")); // Default to "A" instead of "All"
            } else {
                List<String> batches = data.practicalBatches.get(practical);
                if (batches == null || batches.isEmpty()) {
                    emptyBatchPracticals.add(practical);
                    data.practicalBatches.put(practical, Collections.singletonList("A")); // Default to "A" instead of "All"
                } else {
                    // Replace any "All" with "A" in existing batch lists
                    List<String> updatedBatches = new ArrayList<>();
                    for (String batch : batches) {
                        updatedBatches.add(batch.equals("All") ? "A" : batch);
                    }
                    data.practicalBatches.put(practical, updatedBatches);
                }
            }
        }

        // Log batch configuration issues
        if (!missingBatchPracticals.isEmpty()) {
            System.out.println("WARNING: No batches configured for these practicals (using 'A'): " + 
                              String.join(", ", missingBatchPracticals));
        }
        if (!emptyBatchPracticals.isEmpty()) {
            System.out.println("WARNING: Empty batches list for these practicals (using 'A'): " + 
                              String.join(", ", emptyBatchPracticals));
        }

        // Log final batch configuration
        System.out.println("Final practical batches configuration for semester " + semester + ":");
        data.practicalBatches.forEach((prac, batches) -> 
            System.out.println("  " + prac + ": " + batches));
    }

    private Map<String, List<String>> getPracticalBatches(String department, String sessionType, 
            int year, int semester) throws SQLException {
        Map<String, List<String>> practicalBatches = new HashMap<>();
        try (Connection conn = DBConnection.getConnection()) {
            PreparedStatement stmt = conn.prepareStatement(
                "SELECT practical_name, COALESCE(batches, '') as batches FROM setupPractical WHERE department = ? " +
                "AND session_type = ? AND year = ? AND semester = ?");
            setQueryParameters(stmt, department, sessionType, year, semester);
            ResultSet rs = stmt.executeQuery();
            
            while (rs.next()) {
                String practicalName = rs.getString("practical_name");
                String batchesStr = rs.getString("batches");
                List<String> batchesList;
                
                if (batchesStr == null || batchesStr.trim().isEmpty()) {
                    batchesList = Collections.singletonList("A"); // Default to "A" instead of "All"
                } else {
                    batchesList = Arrays.stream(batchesStr.split(","))
                        .map(String::trim)
                        .map(b -> b.equals("All") ? "A" : b) // Replace "All" with "A"
                        .filter(s -> !s.isEmpty())
                        .collect(Collectors.toList());
                    
                    if (batchesList.isEmpty()) {
                        batchesList = Collections.singletonList("A"); // Default to "A" instead of "All"
                    }
                }
                
                practicalBatches.put(practicalName, batchesList);
            }
        }
        return practicalBatches;
    }

    private Timetable generateTimetableWithGA(TimetableData data, String department, 
            String sessionType, int year, int semester) throws SQLException {
        // Generate subject and practical arrays based on required slots
        List<String> subjectArray = generateSlotArray(data.subjectSlots);
        List<String> practicalArray = generateSlotArray(data.practicalSlots);
        
        System.out.println("Generating timetable with:");
        System.out.println("Subjects: " + data.subjects);
        System.out.println("Practicals: " + data.practicals);
        System.out.println("Practical batches: " + data.practicalBatches);
        
        // Generate timetable using GeneticAlgorithm
        Timetable timetable = GeneticAlgorithm.generateTimetable(
            data.subjects, data.practicals, data.subjectSlots, data.practicalSlots, 
            data.practicalBatches, data.subjectTypes, data.practicalTypes, data.faculty,
            data.rooms, data.labs, data.subjectCredits, 
            data.roomCapacities, data.assignedFaculty, data.assignedPracticalFaculty,
            department, sessionType, year, semester, 
            data.previousTimetable1, data.previousTimetable2
        );

        if (timetable == null) {
            throw new RuntimeException("Genetic algorithm failed to generate timetable");
        }

        // Add special constraints
        if (semester == 5 || semester == 6) {
            timetable.assignOpenElectiveSlots();
        }
        timetable.addBreakSlots();
        
        return timetable;
    }

    private List<Integer> getValidSemesters(String sessionType) {
        if ("Winter".equals(sessionType)) {
            return List.of(3, 5, 7);
        } else if ("Summer".equals(sessionType)) {
            return List.of(4, 6, 8);
        }
        return null;
    }

    private TimetableData retrieveTimetableData(String department, String sessionType, int year, 
            int semester, DataRetriever dataRetriever) throws SQLException {
        TimetableData data = new TimetableData();
        
        // Retrieve subject data
        data.subjectSlots = getSubjectSlots(department, sessionType, year, semester);
        data.subjectTypes = getSubjectTypes(department, sessionType, year, semester);
        
        // Retrieve practical data
        data.practicalSlots = getPracticalSlots(department, sessionType, year, semester);
        data.practicalBatches = getPracticalBatches(department, sessionType, year, semester);
        data.practicalTypes = getPracticalTypes(department, sessionType, year, semester);
        
        // Retrieve additional data from DataRetriever
        data.subjects = dataRetriever.getSubjects(department, semester);
        data.practicals = dataRetriever.getPracticalNames(department, semester);
        data.rooms = dataRetriever.getRooms();
        data.labs = dataRetriever.getLabs();
        data.faculty = dataRetriever.getFaculty();
        data.subjectCredits = dataRetriever.getSubjectCredits();
        data.roomCapacities = dataRetriever.getRoomCapacities();
        data.assignedFaculty = dataRetriever.getAssignedFaculty();
        data.assignedPracticalFaculty = dataRetriever.getAssignedPracticalFaculty();
        
        // Retrieve previous timetables if applicable
        if (semester == 5 || semester == 6) {
            int previousSemester = (semester == 5) ? 3 : 4;
            data.previousTimetable1 = retrieveTimetableFromDatabase(department, sessionType, year, previousSemester);
        } else if (semester == 7 || semester == 8) {
            int previousSemester1 = (semester == 7) ? 3 : 4;
            int previousSemester2 = (semester == 7) ? 5 : 6;
            data.previousTimetable1 = retrieveTimetableFromDatabase(department, sessionType, year, previousSemester1);
            data.previousTimetable2 = retrieveTimetableFromDatabase(department, sessionType, year, previousSemester2);
        }
        
        return data;
    }

    private boolean validateTimetableData(TimetableData data, int semester) {
        if (data.subjectSlots.isEmpty() || data.subjectTypes.isEmpty() || 
            data.practicalSlots.isEmpty() || data.practicalBatches.isEmpty() || 
            data.practicalTypes.isEmpty()) {
            System.out.println("Skipping semester " + semester + " due to missing setup data.");
            return false;
        }
        
        if (data.subjects.size() < 2) {
            System.out.println("Skipping semester " + semester + " due to insufficient subjects (" + 
                             data.subjects.size() + " available)");
            return false;
        }
        
        if (data.practicals.isEmpty() || data.rooms.isEmpty() || 
            data.labs.isEmpty() || data.faculty.isEmpty()) {
            System.out.println("Skipping semester " + semester + " due to missing resource data.");
            return false;
        }
        
        return true;
    }

    private List<String> generateSlotArray(Map<String, Integer> slotMap) {
        List<String> slotArray = new ArrayList<>();
        for (Map.Entry<String, Integer> entry : slotMap.entrySet()) {
            for (int i = 0; i < entry.getValue(); i++) {
                slotArray.add(entry.getKey());
            }
        }
        return slotArray;
    }

    private void setSessionAttributes(HttpSession session, String department, String sessionType, 
            Integer year, List<Integer> semesters, List<String> timeSlots) {
        session.setAttribute("timeSlots", timeSlots);
        session.setAttribute("department", department);
        session.setAttribute("sessionType", sessionType);
        session.setAttribute("year", year);
        session.setAttribute("semesters", semesters);
    }

    private void storeTimetableInDatabase(String department, String sessionType, int year, int semester, Timetable timetable) throws SQLException {
        try (Connection conn = DBConnection.getConnection()) {
            String sql = "INSERT INTO Timetables (department, session_type, year, semester, timetable) " +
                         "VALUES (?, ?, ?, ?, ?) ON DUPLICATE KEY UPDATE timetable = VALUES(timetable)";
            PreparedStatement stmt = conn.prepareStatement(sql);
            stmt.setString(1, department);
            stmt.setString(2, sessionType);
            stmt.setInt(3, year);
            stmt.setInt(4, semester);
            stmt.setString(5, timetable.toJson());
            stmt.executeUpdate();
        }
    }

    private Map<String, Integer> getSubjectSlots(String department, String sessionType, int year, int semester) throws SQLException {
        Map<String, Integer> subjectSlots = new HashMap<>();
        try (Connection conn = DBConnection.getConnection()) {
            PreparedStatement stmt = conn.prepareStatement(
                "SELECT subject_name, slots FROM setupSubject WHERE department = ? " +
                "AND session_type = ? AND year = ? AND semester = ?");
            setQueryParameters(stmt, department, sessionType, year, semester);
            ResultSet rs = stmt.executeQuery();
            while (rs.next()) {
                subjectSlots.put(rs.getString("subject_name"), rs.getInt("slots"));
            }
        }
        return subjectSlots;
    }

    private Map<String, String> getSubjectTypes(String department, String sessionType, int year, int semester) throws SQLException {
        Map<String, String> subjectTypes = new HashMap<>();
        try (Connection conn = DBConnection.getConnection()) {
            PreparedStatement stmt = conn.prepareStatement(
                "SELECT subject_name, type FROM setupSubject WHERE department = ? " +
                "AND session_type = ? AND year = ? AND semester = ?");
            setQueryParameters(stmt, department, sessionType, year, semester);
            ResultSet rs = stmt.executeQuery();
            while (rs.next()) {
                subjectTypes.put(rs.getString("subject_name"), rs.getString("type"));
            }
        }
        return subjectTypes;
    }

    private Map<String, Integer> getPracticalSlots(String department, String sessionType, int year, int semester) throws SQLException {
        Map<String, Integer> practicalSlots = new HashMap<>();
        try (Connection conn = DBConnection.getConnection()) {
            PreparedStatement stmt = conn.prepareStatement(
                "SELECT practical_code, slots FROM setupPractical WHERE department = ? " +
                "AND session_type = ? AND year = ? AND semester = ?");
            setQueryParameters(stmt, department, sessionType, year, semester);
            ResultSet rs = stmt.executeQuery();
            while (rs.next()) {
                practicalSlots.put(rs.getString("practical_code"), rs.getInt("slots"));
            }
        }
        return practicalSlots;
    }

    private Map<String, String> getPracticalTypes(String department, String sessionType, int year, int semester) throws SQLException {
        Map<String, String> practicalTypes = new HashMap<>();
        try (Connection conn = DBConnection.getConnection()) {
            PreparedStatement stmt = conn.prepareStatement(
                "SELECT practical_code, type FROM setupPractical WHERE department = ? " +
                "AND session_type = ? AND year = ? AND semester = ?");
            setQueryParameters(stmt, department, sessionType, year, semester);
            ResultSet rs = stmt.executeQuery();
            while (rs.next()) {
                practicalTypes.put(rs.getString("practical_code"), rs.getString("type"));
            }
        }
        return practicalTypes;
    }

    private String[][] retrieveTimetableFromDatabase(String department, String sessionType, int year, int semester) throws SQLException {
        String[][] retrievedSlots = new String[5][8];
        try (Connection conn = DBConnection.getConnection()) {
            PreparedStatement stmt = conn.prepareStatement(
                "SELECT timetable FROM Timetables WHERE department = ? " +
                "AND session_type = ? AND year = ? AND semester = ?");
            setQueryParameters(stmt, department, sessionType, year, semester);
            ResultSet rs = stmt.executeQuery();
            if (rs.next()) {
                String timetableJson = rs.getString("timetable");
                Gson gson = new Gson();
                Type timetableType = new TypeToken<String[][]>() {}.getType();
                retrievedSlots = gson.fromJson(timetableJson, timetableType);
            }
        }
        return retrievedSlots;
    }

    private void setQueryParameters(PreparedStatement stmt, String department, 
            String sessionType, int year, int semester) throws SQLException {
        stmt.setString(1, department);
        stmt.setString(2, sessionType);
        stmt.setInt(3, year);
        stmt.setInt(4, semester);
    }

    private static class TimetableData {
        Map<String, Integer> subjectSlots;
        Map<String, String> subjectTypes;
        Map<String, Integer> practicalSlots;
        Map<String, List<String>> practicalBatches;
        Map<String, String> practicalTypes;
        List<String> subjects;
        List<String> practicals;
        List<String> rooms;
        List<String> labs;
        List<String> faculty;
        Map<String, Integer> subjectCredits;
        Map<String, Integer> roomCapacities;
        Map<String, String> assignedFaculty;
        Map<String, String> assignedPracticalFaculty;
        String[][] previousTimetable1;
        String[][] previousTimetable2;
    }
}