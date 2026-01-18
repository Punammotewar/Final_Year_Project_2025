<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.DriverManager" %>
<%@ page import="java.sql.PreparedStatement" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="java.sql.SQLException" %>
<html>
<head>
    <title>Student Dashboard</title>
    <style>
        body { font-family: 'Roboto', sans-serif; background-color: #f8f9fa; }
        table { width: 100%; border-collapse: collapse; margin-bottom: 20px; }
        th, td { border: 1px solid #dee2e6; padding: 10px; text-align: center; }
        th { background-color: #e9ecef; color: #495057; }
        h2 { color: #343a40; margin-bottom: 20px; text-align: center; }
    </style>
</head>
<body>
    <h2>Published Timetable</h2>
    <table>
        <thead>
            <tr>
                <th>Department</th>
                <th>Semester</th>
                <th>Day</th>
                <th>Time Slot</th>
                <th>Subject/Practical</th>
                <th>Faculty</th>
                <th>Room</th>
            </tr>
        </thead>
        <tbody>
            <%
                try (Connection connection = DriverManager.getConnection("jdbc:mysql://localhost:3306/collegetimetable", "root", "20Sept@2003")) {
                    String sql = "SELECT * FROM published_timetable";
                    try (PreparedStatement statement = connection.prepareStatement(sql); ResultSet resultSet = statement.executeQuery()) {
                        while (resultSet.next()) {
                            String department = resultSet.getString("department");
                            int semester = resultSet.getInt("semester");
                            String day = resultSet.getString("day");
                            String timeSlot = resultSet.getString("time_slot");
                            String subjectOrPractical = resultSet.getString("subject_or_practical");
                            String faculty = resultSet.getString("faculty");
                            String room = resultSet.getString("room");

                            out.println("<tr>");
                            out.println("<td>" + department + "</td>");
                            out.println("<td>" + semester + "</td>");
                            out.println("<td>" + day + "</td>");
                            out.println("<td>" + timeSlot + "</td>");
                            out.println("<td>" + subjectOrPractical + "</td>");
                            out.println("<td>" + faculty + "</td>");
                            out.println("<td>" + room + "</td>");
                            out.println("</tr>");
                        }
                    }
                } catch (SQLException e) {
                    e.printStackTrace();
                    out.println("<tr><td colspan='7'>Error: " + e.getMessage() + "</td></tr>");
                }
            %>
        </tbody>
    </table>
</body>
</html>