<%@ page import="java.util.*, java.util.stream.Collectors" %>
<%@ page import="com.google.gson.Gson" %>
<%@ page import="com.google.gson.reflect.TypeToken" %>
<%@ page import="java.lang.reflect.Type" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.io.*" %>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Generated Timetables</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            background-color: #f4f4f4;
            margin: 0;
            padding: 0;
        }
        .subject {
            font-weight: bold;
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

        h2 {
            margin-top: 40px;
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

        .semester-timetable {
            margin-bottom: 40px;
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

        /* Adjust column width to fit faculty names properly */
        .timetable th:first-child, .timetable td:first-child {
            width: 120px; /* Adjust day column width */
            font-weight: bold;
        }

        .timetable th:not(:first-child), .timetable td:not(:first-child) {
            width: 180px; /* Adjust slot width */
        }

        /* Updated Break Slot Color */
        .timetable .break {
            background-color: #e0e0e0; /* Soft gray */
            font-weight: bold;
            color: #333;
        }

        /* Timetable Entry Styling */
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

        /* Error Message */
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

        .actions button {
            padding: 10px 20px;
            margin: 5px;
            font-size: 16px;
            cursor: pointer;
            border: none;
            border-radius: 5px;
            color: white;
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
            if (confirm("Are you sure you want to publish this timetable? Once published, it will be visible to all students and faculty.")) {
                var xhr = new XMLHttpRequest();
                xhr.open("POST", "publishTimetable.jsp", true);
                xhr.setRequestHeader("Content-Type", "application/x-www-form-urlencoded");
                xhr.onreadystatechange = function () {
                    if (xhr.readyState === 4) {
                        if (xhr.status === 200) {
                            alert(xhr.responseText);
                            if (xhr.responseText.includes("successfully")) {
                                // Optional: Refresh the page or show a success message
                                window.location.reload();
                            }
                        } else {
                            alert("Error publishing timetable: " + xhr.statusText);
                        }
                    }
                };
                xhr.send();
            }
        }
    </script>
</head>
<body>
    <div class="container">
        <h1>Timetables</h1>
        
        <div class="info">
            <span>Department: <%= session.getAttribute("department") %></span>
            <span>Session: <%= session.getAttribute("sessionType") %></span>
            <span>Year: <%= session.getAttribute("year") %></span>
        </div>

        <h2>Timetable</h2>

        <%
            String errorMessage = (String) request.getAttribute("error");
            if (errorMessage != null) {
        %>
            <div class="error"><%= errorMessage %></div>
        <%
            } else {
                List<Integer> semesters = (List<Integer>) session.getAttribute("semesters");
                List<String> timeSlots = (List<String>) session.getAttribute("timeSlots");

                if (semesters != null && !semesters.isEmpty() && timeSlots != null && !timeSlots.isEmpty()) {
                    String dbUrl = "jdbc:mysql://localhost:3306/CollegeTimetable";
                    String dbUser = "root";
                    String dbPassword = "20Sept@2003";

                    try (Connection conn = DriverManager.getConnection(dbUrl, dbUser, dbPassword)) {
                        for (Integer semester : semesters) {
                            String sql = "SELECT timetable FROM Timetables WHERE department = ? AND session_type = ? AND year = ? AND semester = ?";
                            PreparedStatement stmt = conn.prepareStatement(sql);
                            stmt.setString(1, (String) session.getAttribute("department"));
                            stmt.setString(2, (String) session.getAttribute("sessionType"));
                            stmt.setInt(3, (Integer) session.getAttribute("year"));
                            stmt.setInt(4, semester);
                            ResultSet rs = stmt.executeQuery();
                            if (rs.next()) {
                                String timetableJson = rs.getString("timetable");
                                Type timetableType = new TypeToken<String[][]>() {}.getType();
                                String[][] timetable = new Gson().fromJson(timetableJson, timetableType);

                                // Fetch subject and practical types from database
                                Map<String, String> subjectTypes = new HashMap<>();
                                String subjectSql = "SELECT subjectName, 'subject' AS type FROM subjects UNION SELECT practicalName, 'practical' AS type FROM practicals";
                                try (Statement subjectStmt = conn.createStatement();
                                     ResultSet subjectRs = subjectStmt.executeQuery(subjectSql)) {
                                    while (subjectRs.next()) {
                                        subjectTypes.put(subjectRs.getString("subjectName"), subjectRs.getString("type"));
                                    }
                                }

        %>
                                <div class="semester-timetable">
                                    <h2>Semester <%= semester %> Timetable</h2>
                                    <table class="timetable">
                                        <thead>
                                            <tr>
                                                <th>Day/Time Slot</th>
                                                <%
                                                    for (String timeSlot : timeSlots) {
                                                %>
                                                    <th><%= timeSlot %></th>
                                                <%
                                                    }
                                                %>
                                            </tr>
                                        </thead>
                                        <tbody>
                                            <%
                                                String[] days = {"Monday", "Tuesday", "Wednesday", "Thursday", "Friday"};
                                                for (int day = 0; day < days.length; day++) {
                                            %>
                                                <tr>
                                                    <td><%= days[day] %></td>
                                                    <%
                                                        for (int i = 0; i < timeSlots.size(); i++) {
                                                            if (timeSlots.get(i).contains("Break")) {
                                                    %>
                                                                <td class="break">Break</td>
                                                    <%
                                                            } else {
                                                                String slotContent = timetable[day][i];
                                                                if (slotContent == null || slotContent.equals("Free")) {
                                                    %>
                                                                    <td class="timetable-entry">Free</td>
                                                    <%
                                                                } else {
                                                                    // Check if the slot contains grouped professional electives
                                                                    if (slotContent.contains(" / ")) {
                                                                        String[] electives = slotContent.split(" / ");
                                                    %>
                                                                        <td class="timetable-entry">
                                                                            <%
                                                                                for (String elective : electives) {
                                                                                    String[] parts = elective.split(" by | in ");
                                                                                    String subject = parts.length > 0 ? parts[0] : "";
                                                                                    String teacher = parts.length > 1 ? parts[1] : "";
                                                                                    String room = parts.length > 2 ? parts[2] : "";
                                                                            %>
                                                                                    <div class="subject"><%= subject %></div>
                                                                                    <div><%= teacher %></div>
                                                                                    <div><%= room %></div>
                                                                                    <%
                                                                                        if (!elective.equals(electives[electives.length - 1])) {
                                                                                    %>
                                                                                            <hr style="margin: 5px 0; border: 0.5px solid #ccc;">
                                                                                    <%
                                                                                        }
                                                                                    %>
                                                                            <%
                                                                                }
                                                                            %>
                                                                        </td>
                                                    <%
                                                                    } else {
                                                                        // Handle single subject or practical
                                                                        String[] parts = slotContent.split(" by | in ");
                                                                        String subject = parts.length > 0 ? parts[0] : "";
                                                                        String teacher = parts.length > 1 ? parts[1] : "";
                                                                        String room = parts.length > 2 ? parts[2] : "";
                                                                        String subjectType = subjectTypes.get(subject);
                                                                        boolean isPractical = "practical".equalsIgnoreCase(subjectType);
                                                                        int colspan = isPractical ? 2 : 1; // Set colspan to 2 if it is a practical slot
                                                    %>
                                                                        <td class="timetable-entry" colspan="<%= colspan %>">
                                                                            <div class="subject"><%= subject %></div>
                                                                            <div><%= teacher %></div>
                                                                            <div><%= room %></div>
                                                                        </td>
                                                    <%
                                                                        if (isPractical) {
                                                                            i++; // Skip the next slot as it is part of the practical
                                                                        }
                                                                    }
                                                                }
                                                            }
                                                        }
                                                    %>
                                                </tr>
                                            <%
                                                }
                                            %>
                                        </tbody>
                                    </table>
                                </div>
        <%
                            } else {
        %>
                                <div class="error">No timetable available for Semester <%= semester %>.</div>
        <%
                            }
                        }
                    } catch (SQLException e) {
                        e.printStackTrace();
        %>
                        <div class="error">Error retrieving timetables from the database.</div>
        <%
                    }
                } else {
        %>
                    <div class="error">No semesters or time slots available to display timetables.</div>
        <%
                }
            }
        %>

        <div class="actions">
            <button class="edit-btn" onclick="editTimetable()">Edit</button>
            <button class="save-btn" onclick="saveTimetable()">Save</button>
            <button class="print-btn" onclick="printTimetable()">Print</button>
            <button class="publish-btn" onclick="publishTimetable()">Publish</button>
        </div>
    </div>
</body>
</html>