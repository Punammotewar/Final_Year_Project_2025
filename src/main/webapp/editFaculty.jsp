<%@ page import="java.sql.Connection, java.sql.DriverManager, java.sql.PreparedStatement, java.sql.ResultSet, java.sql.Statement" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Edit Faculty</title>
   <link rel="stylesheet" href="css/manageStyles.css">
</head>
<body>
    <div class="container">
        <nav class="sidebar">
            <ul>
                <li><a href="adminDashboard.jsp">Dashboard</a></li>
                <li><a href="manageRooms.jsp" >Rooms & Labs</a></li>
                <li><a href="manageCourses.jsp">Courses</a></li>
                <li><a href="manageFaculty.jsp" class="active">Faculty</a></li>
                <li><a href="manageSubject.jsp">Subject</a></li>
                <li><a href="managePractical.jsp">Practical</a></li>
                <li><a href="savedTimetable.jsp">Saved Timetable</a></li>
                <li><a href="logout.jsp">Log Out</a></li>
            </ul>
        </nav>

        <main class="content">
            <header>
                <h2>Edit Faculty</h2>
            </header>

            <section class="add-room-section">
                <%
                    // Database connection setup
                    String dbUrl = "jdbc:mysql://localhost:3306/collegetimetable";
                    String dbUser = "root";
                    String dbPass = "20Sept@2003";
                    Connection conn = null;
                    Statement stmt = null;
                    ResultSet rs = null;

                    // Initialize connection to the database
                    try {
                        Class.forName("com.mysql.cj.jdbc.Driver");
                        conn = DriverManager.getConnection(dbUrl, dbUser, dbPass);
                    } catch (Exception e) {
                        e.printStackTrace();
                    }

                    // Initialize variables to store room details
                    String facultyName = request.getParameter("name");
                    String facultyEmail = "";
                    String department = "";

                    try {
                        if (conn != null) {
                            // Query to fetch room details based on the room name
                            String sql = "SELECT * FROM faculty WHERE name = ?";
                            PreparedStatement pstmt = conn.prepareStatement(sql);
                            pstmt.setString(1, facultyName);
                            rs = pstmt.executeQuery();

                            // Set room details from the database if found
                            if (rs.next()) {
                                facultyEmail = rs.getString("email");
                                department = rs.getString("department");
                            }
                        }
                    } catch (Exception e) {
                        e.printStackTrace();
                    } finally {
                        try {
                            if (rs != null) rs.close();
                            if (conn != null) conn.close();
                        } catch (Exception e) {
                            e.printStackTrace();
                        }
                    }

                    // Establish connection for department options
                    Connection connDept = null;
                    Statement stmtDept = null;
                    ResultSet rsDept = null;
                    try {
                        connDept = DriverManager.getConnection(dbUrl, dbUser, dbPass);
                        stmtDept = connDept.createStatement();
                        rsDept = stmtDept.executeQuery("SELECT DISTINCT name FROM courses");

                    } catch (Exception e) {
                        e.printStackTrace();
                    }

                %>

                <form action="editFacultyServlet" method="post">
                    <input type="hidden" name="originalName" value="<%= facultyName %>">

                    <label for="name">Faculty Name:</label>
                    <input type="text" id="name" name="name" value="<%= facultyName %>" required><br><br>

                    <label for="type">Email:</label>
                     <input type="text" id="email" name="email" value="<%= facultyEmail %>" required><br><br>

                    <label for="department">Department:</label>
                    <select id="department" name="department" required>
                        <option value="">Select Department</option>
                        <%
                            try {
                                // Generate department options dynamically from database
                                while (rsDept.next()) {
                                    String departmentName = rsDept.getString("name");
                        %>
                                    <option value="<%= departmentName %>" <%= (departmentName.equals(department) ? "selected" : "") %>><%= departmentName %></option>
                        <%
                                }
                            } catch (Exception e) {
                                e.printStackTrace();
                            } finally {
                                if (rsDept != null) try { rsDept.close(); } catch (Exception e) { }
                                if (stmtDept != null) try { stmtDept.close(); } catch (Exception e) { }
                                if (connDept != null) try { connDept.close(); } catch (Exception e) { }
                            }
                        %>
                    </select><br><br>

                    <button type="submit" class="generate-btn">Save Changes</button>
                </form>
            </section>
        </main>
    </div>
</body>
</html>
