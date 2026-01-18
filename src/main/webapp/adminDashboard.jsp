<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%@ page import="javax.servlet.http.*, javax.servlet.*" %>
<%
    // Database connection
    Connection conn = null;
    Statement stmt = null;
    ResultSet rs = null;
    
    String dbUrl = "jdbc:mysql://localhost:3306/collegetimetable";
    String dbUser = "root";
    String dbPass = "20Sept@2003";  // Set your MySQL password
    
    // Dummy values for counts
    int roomsCount = 0;
    int coursesCount = 0;
    int facultyCount = 0;
    int subjectCount = 0;
    int practicalsCount = 0;

    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = DriverManager.getConnection(dbUrl, dbUser, dbPass);
        stmt = conn.createStatement();

        rs = stmt.executeQuery("SELECT COUNT(*) FROM rooms");
        if (rs.next()) roomsCount = rs.getInt(1);

        rs = stmt.executeQuery("SELECT COUNT(*) FROM courses");
        if (rs.next()) coursesCount = rs.getInt(1);

        rs = stmt.executeQuery("SELECT COUNT(*) FROM faculty");
        if (rs.next()) facultyCount = rs.getInt(1);
        
        rs = stmt.executeQuery("SELECT COUNT(*) FROM subjects");
        if (rs.next()) subjectCount = rs.getInt(1);
        
        rs = stmt.executeQuery("SELECT COUNT(*) FROM practicals");
        if (rs.next()) practicalsCount = rs.getInt(1);

    } catch (Exception e) {
        e.printStackTrace();
    } finally {
        if (rs != null) rs.close();
        if (stmt != null) stmt.close();
        if (conn != null) conn.close();
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Admin Dashboard</title>
    <link rel="stylesheet" href="css/adminStyles.css">
</head>
<body>
    <div class="container">
        <nav class="sidebar">
            <ul>
                <li><a href="adminDashboard.jsp" class="active">Dashboard</a></li>
                <li><a href="manageRooms.jsp">Rooms & Labs</a></li>
                <li><a href="manageCourses.jsp">Courses</a></li>
                <li><a href="manageFaculty.jsp">Faculty</a></li>
                <li><a href="manageSubject.jsp">Subject</a></li>
                <li><a href="managePractical.jsp">Practical</a></li> 
                <li><a href="savedTimetable.jsp">Saved Timetable</a></li>
                <li><a href="logout.jsp">Log Out</a></li>
            </ul>
        </nav>

        <main class="content">
            <header>
                <h2>Admin Dashboard</h2>
                <h3>Welcome, Admin!</h3>
            </header>

            <section class="cards">
                <div class="card">
                    <a href="manageRooms.jsp" style="text-decoration: none; color: inherit;">
                        <h4>Rooms and Labs</h4>
                        <p><%= roomsCount %></p>
                    </a>
                </div>
                <div class="card">
                    <a href="manageCourses.jsp" style="text-decoration: none; color: inherit;">
                        <h4>Courses</h4>
                        <p><%= coursesCount %></p>
                    </a>
                </div>
                <div class="card">
                    <a href="manageFaculty.jsp" style="text-decoration: none; color: inherit;">
                        <h4>Faculty</h4>
                        <p><%= facultyCount %></p>
                    </a>
                </div>
                <div class="card">
                    <a href="manageSubject.jsp" style="text-decoration: none; color: inherit;">
                        <h4>Subjects</h4>
                        <p><%= subjectCount %></p>
                    </a>
                </div>
                <div class="card">
                    <a href="managePractical.jsp" style="text-decoration: none; color: inherit;">
                        <h4>Practicals</h4>
                        <p><%= practicalsCount %></p>
                    </a>
                </div>
            </section>

            <section class="timetable-section">
    <h4>Timetable Management</h4>

    <!-- Button to generate the timetable -->
    <form action="generateProcess.jsp" method="POST">
        <button type="submit" class="generate-btn">Generate Timetable</button>
    </form>

    <table>
        <thead>
            <tr>
                <th>Timetable Name</th>
                <th>Status</th>
                <th>Download</th>
            </tr>
        </thead>
        <tbody>
            <!-- You can load timetable data from the database here -->
            <tr>
                <td>Sample Timetable</td>
                <td>Generated</td>
                <td><a href="#">Download</a></td>
            </tr>
        </tbody>
    </table>
</section>

        </main>
    </div>
</body>
</html>



       