<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, java.util.ArrayList, java.util.List" %>
<%
    // Database connection variables
    Connection conn = null;
    PreparedStatement stmt = null;
    ResultSet rs = null;
    
    String dbUrl = "jdbc:mysql://localhost:3306/collegetimetable";
    String dbUser = "root";
    String dbPass = "20Sept@2003";
    
    // List to hold timetable data
    List<String[]> timetables = new ArrayList<>();
    
    try {
        // Load driver and establish connection
        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = DriverManager.getConnection(dbUrl, dbUser, dbPass);
        
        // Query to get all saved timetables
        String query = "SELECT id, department, session_type, year, semester FROM saved_timetable ORDER BY year DESC, semester DESC";
        stmt = conn.prepareStatement(query);
        rs = stmt.executeQuery();
        
        // Process results
        while (rs.next()) {
            String[] timetable = new String[5];
            timetable[0] = rs.getString("id");
            timetable[1] = rs.getString("department");
            timetable[2] = rs.getString("session_type");
            timetable[3] = rs.getString("year");
            timetable[4] = rs.getString("semester");
            timetables.add(timetable);
        }
        
    } catch (Exception e) {
        e.printStackTrace();
        request.setAttribute("error", "Error loading timetables: " + e.getMessage());
    } finally {
        // Close resources
        if (rs != null) try { rs.close(); } catch (SQLException e) {}
        if (stmt != null) try { stmt.close(); } catch (SQLException e) {}
        if (conn != null) try { conn.close(); } catch (SQLException e) {}
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Saved Timetables</title>
    <link rel="stylesheet" href="css/manageStyles.css">
    <style>
        .action-buttons {
            display: flex;
            gap: 10px;
        }
        .action-btn {
            padding: 5px 10px;
            border: none;
            border-radius: 4px;
            cursor: pointer;
            text-decoration: none;
            font-size: 14px;
            color: white;
        }
        .view-btn { background-color: #4CAF50; }
        .download-btn { background-color: #2196F3; }
        .delete-btn { background-color: #f44336; }
        .no-timetables {
            text-align: center;
            padding: 20px;
            font-style: italic;
            color: #666;
        }
        table {
            width: 100%;
            border-collapse: collapse;
        }
        th, td {
            padding: 12px;
            text-align: left;
            border-bottom: 1px solid #ddd;
        }
        th {
            background-color: #f8f9fa;
            font-weight: bold;
        }
        tr:hover {
            background-color: #f5f5f5;
        }
    </style>
</head>
<body>
    <div class="container">
        <nav class="sidebar">
            <ul>
                <li><a href="adminDashboard.jsp">Dashboard</a></li>
                <li><a href="manageRooms.jsp">Rooms & Labs</a></li>
                <li><a href="manageCourses.jsp">Courses</a></li>
                <li><a href="manageFaculty.jsp">Faculty</a></li>
                <li><a href="manageSubject.jsp">Subject</a></li>
                <li><a href="managePractical.jsp">Practical</a></li>
                <li><a href="savedTimetable.jsp" class="active">Saved Timetable</a></li>
                <li><a href="logout.jsp">Log Out</a></li>
            </ul>
        </nav>

        <main class="content">
            <header>
                <h2>Saved Timetables</h2>
                <% if (request.getAttribute("error") != null) { %>
                    <div class="error-message" style="color:red; margin-bottom:15px;">
                        <%= request.getAttribute("error") %>
                    </div>
                <% } %>
            </header>

            <section class="timetable-section">
                <% if (timetables.isEmpty()) { %>
                    <div class="no-timetables">
                        <p>No timetables have been saved yet.</p>
                    </div>
                <% } else { %>
                    <table>
                        <thead>
                            <tr>
                                <th>Year</th>
                                <th>Session</th>
                                <th>Department</th>
                                <th>Semester</th>
                                <th>Actions</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% for (String[] timetable : timetables) { %>
                                <tr>
                                    <td><%= timetable[3] %></td>
                                    <td><%= timetable[2] %></td>
                                    <td><%= timetable[1] %></td>
                                    <td><%= timetable[4] %></td>
                                    <td>
                                        <div class="action-buttons">
                                            <a href="viewTimetable.jsp?id=<%= timetable[0] %>" class="action-btn view-btn">View</a>
                                            <a href="downloadTimetable.jsp?id=<%= timetable[0] %>" class="action-btn download-btn">Download</a>
                                            <a href="deleteTimetable.jsp?id=<%= timetable[0] %>" 
                                               class="action-btn delete-btn"
                                               onclick="return confirm('Are you sure you want to delete this timetable?')">Delete</a>
                                        </div>
                                    </td>
                                </tr>
                            <% } %>
                        </tbody>
                    </table>
                <% } %>
            </section>
        </main>
    </div>
</body>
</html>