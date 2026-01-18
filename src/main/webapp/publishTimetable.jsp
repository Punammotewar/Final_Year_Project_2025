<%@ page import="java.sql.*, java.util.*" %>
<%@ page import="com.google.gson.Gson" %>
<%
    response.setContentType("text/plain");
    
    // Get session attributes
    String department = (String) session.getAttribute("department");
    String sessionType = (String) session.getAttribute("sessionType");
    Integer yearObj = (Integer) session.getAttribute("year");
    List<Integer> semesters = (List<Integer>) session.getAttribute("semesters");
    
    // Validate parameters
    if (department == null || sessionType == null || yearObj == null || semesters == null) {
        response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Missing required parameters in session");
        return;
    }
    
    int year = yearObj.intValue();
    
    String dbUrl = "jdbc:mysql://localhost:3306/CollegeTimetable";
    String dbUser = "root";
    String dbPassword = "20Sept@2003";
    
    Connection conn = null;
    try {
        conn = DriverManager.getConnection(dbUrl, dbUser, dbPassword);
        conn.setAutoCommit(false); // Start transaction
        
        // Prepare insert statement for new published timetables
        String insertSql = "INSERT INTO publish_Timetable " +
                         "(department, session_type, year, semester, timetable, version) " +
                         "SELECT t.department, t.session_type, t.year, t.semester, t.timetable, " +
                         "COALESCE((SELECT MAX(p.version) FROM publish_Timetable p " +
                         "WHERE p.department = t.department AND p.session_type = t.session_type " +
                         "AND p.year = t.year AND p.semester = t.semester), 0) + 1 " +
                         "FROM Timetables t " +
                         "WHERE t.department = ? AND t.session_type = ? AND t.year = ? AND t.semester = ?";
        
        PreparedStatement insertStmt = conn.prepareStatement(insertSql);
        
        // Process each semester
        for (Integer semester : semesters) {
            insertStmt.setString(1, department);
            insertStmt.setString(2, sessionType);
            insertStmt.setInt(3, year);
            insertStmt.setInt(4, semester);
            insertStmt.addBatch();
        }
        
        // Execute batch insert
        int[] results = insertStmt.executeBatch();
        conn.commit();
        
        // Verify all semesters were processed
        boolean allSuccess = true;
        for (int result : results) {
            if (result != 1) {
                allSuccess = false;
                break;
            }
        }
        
        if (allSuccess) {
            out.print("Timetable published successfully for all semesters!");
        } else {
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR, 
                             "Some semesters failed to publish");
        }
        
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