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
    int timetableCount = 0;
    
    try {
        // Load driver and establish connection
        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = DriverManager.getConnection(dbUrl, dbUser, dbPass);
        
        // Query to get count of published timetables
        String countQuery = "SELECT COUNT(*) FROM publish_Timetable";
        stmt = conn.prepareStatement(countQuery);
        rs = stmt.executeQuery();
        if (rs.next()) timetableCount = rs.getInt(1);
        stmt.close();
        
        // Query to get published timetables with additional details
        String query = "SELECT pt.id, pt.department, pt.session_type, pt.year, pt.semester, " +
                     "pt.published_date, pt.version " +
                     "FROM publish_Timetable pt " +
                     "ORDER BY pt.year DESC, pt.semester DESC, pt.version DESC";
        
        stmt = conn.prepareStatement(query);
        rs = stmt.executeQuery();
        
        // Process results
        while (rs.next()) {
            String[] timetable = new String[7];
            timetable[0] = rs.getString("id");
            timetable[1] = rs.getString("department");
            timetable[2] = rs.getString("session_type");
            timetable[3] = rs.getString("year");
            timetable[4] = rs.getString("semester");
            timetable[5] = rs.getString("published_date");
            timetable[6] = rs.getString("version");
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
    <title>Teacher Dashboard</title>
    <link rel="stylesheet" href="css/adminStyles.css">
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
        .no-timetables {
            text-align: center;
            padding: 20px;
            font-style: italic;
            color: #666;
        }
        table {
            width: 100%;
            border-collapse: collapse;
            margin-top: 20px;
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
        .card {
            background: #fff;
            border-radius: 8px;
            padding: 20px;
            box-shadow: 0 2px 4px rgba(0,0,0,0.1);
            margin-bottom: 20px;
            text-align: center;
        }
        .card h4 {
            margin-top: 0;
            color: #333;
        }
        .card p {
            font-size: 24px;
            font-weight: bold;
            color: #007bff;
            margin: 10px 0 0;
        }
        .version-badge {
            background-color: #6c757d;
            color: white;
            padding: 3px 6px;
            border-radius: 10px;
            font-size: 12px;
        }
        .publish-date {
            font-size: 13px;
            color: #6c757d;
        }
    </style>
</head>
<body>
    <div class="container">
        <nav class="sidebar">
            <ul>
                <li><a href="teacherDashboard.jsp" class="active">Dashboard</a></li>
                <li><a href="feedback.jsp">Feedback</a></li>
                <li><a href="logout.jsp">Log Out</a></li>
            </ul>
        </nav>

        <main class="content">
            <header>
                <h2>Teacher Dashboard</h2>
                <h3>Welcome, Teacher!</h3>
                <% if (request.getAttribute("error") != null) { %>
                    <div class="error-message" style="color:red; margin-bottom:15px;">
                        <%= request.getAttribute("error") %>
                    </div>
                <% } %>
            </header>

            <section class="cards">
                <div class="card">
                    <a href="viewPublishedTimetable.jsp" style="text-decoration: none; color: inherit;">
                        <h4>Published Timetables</h4>
                        <p><%= timetableCount %></p>
                    </a>
                </div>
            </section>

            <section class="timetable-section">
                <h4>Published Timetables</h4>
                <% if (timetables.isEmpty()) { %>
                    <div class="no-timetables">
                        <p>No timetables have been published yet.</p>
                    </div>
                <% } else { %>
                    <table>
                        <thead>
                            <tr>
                                <th>Year</th>
                                <th>Session</th>
                                <th>Department</th>
                                <th>Semester</th>
                                <th>Version</th>
                                <th>Published Date</th>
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
                                    <td><span class="version-badge">v<%= timetable[6] %></span></td>
                                    <td class="publish-date"><%= timetable[5] %></td>
                                    <td>
                                        <div class="action-buttons">
                                            <a href="viewPublishedTimetable.jsp?id=<%= timetable[0] %>" class="action-btn view-btn">View</a>
                                            <a href="downloadTimetable.jsp?id=<%= timetable[0] %>" class="action-btn download-btn">Download</a>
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