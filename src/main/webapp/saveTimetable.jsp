<%@ page import="java.sql.*" %>
<%@ page import="com.google.gson.Gson" %>
<%@ page import="java.util.*" %>
<%
    response.setContentType("text/plain");
    
    // Get session attributes
    String department = (String) session.getAttribute("department");
    String sessionType = (String) session.getAttribute("sessionType");
    Integer yearObj = (Integer) session.getAttribute("year");
    List<Integer> semesters = (List<Integer>) session.getAttribute("semesters");
    String[][] timetable = (String[][]) session.getAttribute("timetable");
    
    // Validate parameters
    if (department == null || sessionType == null || yearObj == null || semesters == null || timetable == null) {
        response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Missing required parameters in session");
        return;
    }
    
    int year = yearObj.intValue();
    Gson gson = new Gson();
    String timetableJson = gson.toJson(timetable);
    
    String dbUrl = "jdbc:mysql://localhost:3306/CollegeTimetable";
    String dbUser = "root";
    String dbPassword = "20Sept@2003";
    
    Connection conn = null;
    try {
        conn = DriverManager.getConnection(dbUrl, dbUser, dbPassword);
        conn.setAutoCommit(false); // Start transaction
        
        // Prepare upsert statement (insert or update)
        String upsertSql = "INSERT INTO Timetables " +
                         "(department, session_type, year, semester, timetable) " +
                         "VALUES (?, ?, ?, ?, ?) " +
                         "ON DUPLICATE KEY UPDATE timetable = VALUES(timetable)";
        
        PreparedStatement stmt = conn.prepareStatement(upsertSql);
        
        // Process each semester
        for (Integer semester : semesters) {
            stmt.setString(1, department);
            stmt.setString(2, sessionType);
            stmt.setInt(3, year);
            stmt.setInt(4, semester);
            stmt.setString(5, timetableJson);
            stmt.addBatch();
        }
        
        // Execute batch insert/update
        int[] results = stmt.executeBatch();
        conn.commit();
        
        out.print("Timetable saved successfully for all semesters!");
        
    } catch (SQLException e) {
        // Rollback transaction on error
        if (conn != null) {
            try {
                conn.rollback();
            } catch (SQLException ex) {
                // Ignore
            }
        }
        response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR, 
                         "Database error: " + e.getMessage());
        e.printStackTrace();
    } finally {
        // Clean up resources
        if (conn != null) {
            try {
                conn.close();
            } catch (SQLException e) {
                // Ignore
            }
        }
    }
%>