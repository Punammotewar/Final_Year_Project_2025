<%@ page import="java.sql.*,java.util.*, com.google.gson.*,com.google.gson.reflect.TypeToken, java.lang.reflect.Type" %>
<%
    // Database connection
    Connection conn = null;
    PreparedStatement stmt = null;
    ResultSet rs = null;
    
    String dbUrl = "jdbc:mysql://localhost:3306/collegetimetable";
    String dbUser = "root";
    String dbPass = "20Sept@2003";
    
    // Get timetable ID from request
    String id = request.getParameter("id");
    
    // Variables to store timetable data
    String department = "";
    String sessionType = "";
    int year = 0;
    int semester = 0;
    String[][] timetable = null;
    String error = null;
    
    // Hardcoded time slots
    String[] timeSlots = {
        "11:00 AM - 12:00 PM",
        "12:00 PM - 1:00 PM", 
        "1:00 PM - 1:15 PM (Break)",
        "1:15 PM - 2:15 PM",
        "2:15 PM - 3:15 PM",
        "3:15 PM - 3:45 PM (Break)",
        "3:45 PM - 4:45 PM",
        "4:45 PM - 5:45 PM"
    };
    
    Map<String, String> subjectTypes = new HashMap<>();
    
    try {
        // Load driver and connect
        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = DriverManager.getConnection(dbUrl, dbUser, dbPass);
        
        // Query to get the specific timetable
        String sql = "SELECT department, session_type, year, semester, timetable FROM saved_timetable WHERE id = ?";
        stmt = conn.prepareStatement(sql);
        stmt.setString(1, id);
        rs = stmt.executeQuery();
        
        if (rs.next()) {
            department = rs.getString("department");
            sessionType = rs.getString("session_type");
            year = rs.getInt("year");
            semester = rs.getInt("semester");
            
            // Parse JSON timetable data
            String timetableJson = rs.getString("timetable");
            Gson gson = new Gson();
            Type type = new TypeToken<String[][]>(){}.getType();
            timetable = gson.fromJson(timetableJson, type);
            
            // Fetch subject and practical types from database
            String subjectSql = "SELECT subjectName, 'subject' AS type FROM subjects UNION SELECT practicalName, 'practical' AS type FROM practicals";
            try (Statement subjectStmt = conn.createStatement();
                 ResultSet subjectRs = subjectStmt.executeQuery(subjectSql)) {
                while (subjectRs.next()) {
                    subjectTypes.put(subjectRs.getString("subjectName"), subjectRs.getString("type"));
                }
            }
        } else {
            error = "Timetable not found with ID: " + id;
        }
    } catch (Exception e) {
        error = "Error loading timetable: " + e.getMessage();
        e.printStackTrace();
    } finally {
        // Close resources
        if (rs != null) try { rs.close(); } catch (SQLException e) {}
        if (stmt != null) try { stmt.close(); } catch (SQLException e) {}
        if (conn != null) try { conn.close(); } catch (SQLException e) {}
    }
    
    // Days of the week
    String[] days = {"Monday", "Tuesday", "Wednesday", "Thursday", "Friday"};
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>View Timetable</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            background-color: #f4f4f4;
            margin: 0;
            padding: 0;
        }
        .container {
            width: 90%;
            margin: 20px auto;
            padding: 20px;
            background-color: #fff;
            box-shadow: 0 0 10px rgba(0, 0, 0, 0.1);
            border-radius: 10px;
        }
        h1, h2 {
            text-align: center;
            color: #333;
        }
        .info {
            text-align: center;
            margin-bottom: 20px;
        }
        .info span {
            display: inline-block;
            margin: 0 10px;
            font-weight: bold;
            color: #555;
        }
        .timetable {
            width: 100%;
            border-collapse: collapse;
            margin-top: 10px;
        }
        .timetable th, .timetable td {
            border: 1px solid #ddd;
            padding: 12px;
            text-align: center;
            vertical-align: middle;
            font-size: 14px;
        }
        .timetable th {
            background-color: #007bff;
            color: white;
            font-weight: bold;
        }
        .timetable td {
            background-color: #f9f9f9;
        }
        .timetable th:first-child, .timetable td:first-child {
            width: 120px;
            font-weight: bold;
        }
        .timetable th:not(:first-child), .timetable td:not(:first-child) {
            width: 180px;
        }
        .timetable .break {
            background-color: #e0e0e0;
            font-weight: bold;
            color: #333;
        }
        .timetable .timetable-entry {
            height: 60px;
            white-space: nowrap;
            overflow: hidden;
            text-overflow: ellipsis;
        }
        .timetable .timetable-entry div {
            line-height: 1.4;
        }
        .timetable .timetable-entry .subject {
            font-weight: bold;
        }
        .error {
            color: red;
            text-align: center;
            margin-top: 20px;
            font-weight: bold;
        }
        .actions {
            text-align: center;
            margin: 20px 0;
        }
        .actions button, .actions a {
            padding: 10px 20px;
            margin: 5px;
            font-size: 16px;
            cursor: pointer;
            border: none;
            border-radius: 5px;
            color: white;
            text-decoration: none;
            display: inline-block;
        }
        .edit-btn {
            background-color: #007bff;
        }
        .save-btn {
            background-color: #28a745;
        }
        .print-btn {
            background-color: #17a2b8;
        }
        .publish-btn {
            background-color: #ffc107;
        }
        .back-btn {
            background-color: #6c757d;
        }
        @media (max-width: 768px) {
            .info span {
                display: block;
                margin: 5px 0;
            }
        }
    </style>
    <script>
        function editTimetable() {
            alert("Edit functionality is not implemented yet.");
        }

        function saveTimetable() {
            var xhr = new XMLHttpRequest();
            xhr.open("POST", "saveTimetable.jsp", true);
            xhr.setRequestHeader("Content-Type", "application/x-www-form-urlencoded");
            xhr.onreadystatechange = function () {
                if (xhr.readyState === 4 && xhr.status === 200) {
                    alert(xhr.responseText);
                }
            };
            xhr.send();
        }

        function printTimetable() {
            window.print();
        }

        function publishTimetable() {
            alert("Publish functionality is not implemented yet.");
        }
    </script>
</head>
<body>
    <div class="container">
        <h1>Timetable View</h1>
        
        <% if (error != null) { %>
            <div class="error"><%= error %></div>
        <% } else { %>
            <div class="info">
                <span>Department: <%= department %></span>
                <span>Session: <%= sessionType %></span>
                <span>Year: <%= year %></span>
                <span>Semester: <%= semester %></span>
            </div>

            <table class="timetable">
                <thead>
                    <tr>
                        <th>Day/Time Slot</th>
                        <% for (String timeSlot : timeSlots) { %>
                            <th class="<%= timeSlot.contains("Break") ? "break" : "" %>"><%= timeSlot %></th>
                        <% } %>
                    </tr>
                </thead>
                <tbody>
                    <% for (int day = 0; day < days.length; day++) { %>
                        <tr>
                            <td><%= days[day] %></td>
                            <% for (int i = 0; i < timeSlots.length; i++) { 
                                if (timeSlots[i].contains("Break")) { %>
                                    <td class="break">Break</td>
                            <%  } else {
                                    String slotContent = timetable[day][i];
                                    if (slotContent == null || slotContent.equals("Free")) { %>
                                        <td class="timetable-entry">Free</td>
                            <%      } else {
                                        // Check if the slot contains grouped professional electives
                                        if (slotContent.contains(" / ")) {
                                            String[] electives = slotContent.split(" / "); %>
                                            <td class="timetable-entry">
                                                <% for (String elective : electives) {
                                                    String[] parts = elective.split(" by | in ");
                                                    String subject = parts.length > 0 ? parts[0] : "";
                                                    String teacher = parts.length > 1 ? parts[1] : "";
                                                    String room = parts.length > 2 ? parts[2] : ""; %>
                                                    <div class="subject"><%= subject %></div>
                                                    <div><%= teacher %></div>
                                                    <div><%= room %></div>
                                                    <% if (!elective.equals(electives[electives.length - 1])) { %>
                                                        <hr style="margin: 5px 0; border: 0.5px solid #ccc;">
                                                    <% } %>
                                                <% } %>
                                            </td>
                            <%          } else {
                                            // Handle single subject or practical
                                            String[] parts = slotContent.split(" by | in ");
                                            String subject = parts.length > 0 ? parts[0] : "";
                                            String teacher = parts.length > 1 ? parts[1] : "";
                                            String room = parts.length > 2 ? parts[2] : "";
                                            String subjectType = subjectTypes.get(subject);
                                            boolean isPractical = "practical".equalsIgnoreCase(subjectType);
                                            int colspan = isPractical ? 2 : 1; %>
                                            <td class="timetable-entry" colspan="<%= colspan %>">
                                                <div class="subject"><%= subject %></div>
                                                <div><%= teacher %></div>
                                                <div><%= room %></div>
                                            </td>
                            <%              if (isPractical) i++; // Skip the next slot as it is part of the practical
                                        }
                                    }
                                }
                            } %>
                        </tr>
                    <% } %>
                </tbody>
            </table>
            
            <div class="actions">
                <button class="edit-btn" onclick="editTimetable()">Edit</button>
                <button class="save-btn" onclick="saveTimetable()">Save</button>
                <button class="print-btn" onclick="printTimetable()">Print</button>
                <button class="publish-btn" onclick="publishTimetable()">Publish</button>
                <a href="savedTimetable.jsp" class="back-btn">Back to Timetables</a>
            </div>
        <% } %>
    </div>
</body>
</html>