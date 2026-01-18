<%@ page import="java.sql.Connection, java.sql.DriverManager, java.sql.ResultSet, java.sql.Statement" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Manage Practicals</title>
    <link rel="stylesheet" href="css/manageStyles.css">
</head>
<body>
    <div class="container">
        <nav class="sidebar">
            <ul>
                <li><a href="adminDashboard.jsp">Dashboard</a></li>
                <li><a href="manageRooms.jsp">Rooms & Labs</a></li>
                <li><a href="manageCourses.jsp">Courses</a></li>
                <li><a href="manageFaculty.jsp">Faculty</a></li>
                <li><a href="manageSubject.jsp">Subjects</a></li>
                <li><a href="managePractical.jsp" class="active">Practical</a></li>
                <li><a href="savedTimetable.jsp">Saved Timetable</a></li>
                <li><a href="logout.jsp">Log Out</a></li>
            </ul>
        </nav>

        <main class="content">
            <header>
                <h2>Manage Practicals</h2>
            </header>

            <section class="add-room-section">
                <h4>Add New Practical</h4>
                <form action="ManagePracticalServlet" method="post">
                    <label for="practicalCode">Practical Code:</label>
                    <input type="text" id="practicalCode" name="practicalCode" required><br><br>

                    <label for="practicalName">Practical Name:</label>
                    <input type="text" id="practicalName" name="practicalName" required><br><br>

                    <label for="department">Department:</label>
                    <select id="department" name="department" required>
                        <option value="">Select Department</option>
                        <%
                            try {
                                String dbUrl = "jdbc:mysql://localhost:3306/collegetimetable";
                                String dbUser = "root";
                                String dbPass = "20Sept@2003";
                                Connection conn = DriverManager.getConnection(dbUrl, dbUser, dbPass);
                                Statement stmt = conn.createStatement();
                                ResultSet rs = stmt.executeQuery("SELECT name FROM courses");
                                while (rs.next()) {
                        %>
                        <option value="<%= rs.getString("name") %>"><%= rs.getString("name") %></option>
                        <%
                                }
                            } catch (Exception e) {
                                e.printStackTrace();
                            }
                        %>
                    </select><br><br>

                    <label for="semester">Semester:</label>
                    <select id="semester" name="semester" required>
                        <option value="">Select Semester</option>
                        <%
                            for (int i = 1; i <= 8; i++) {
                        %>
                        <option value="<%= i %>"><%= i %></option>
                        <%
                            }
                        %>
                    </select><br><br>

                    <label for="faculty">Faculty:</label>
                    <select id="faculty" name="faculty" required>
                        <option value="">Select Faculty</option>
                        <%
                            try {
                                String dbUrl = "jdbc:mysql://localhost:3306/collegetimetable";
                                String dbUser = "root";
                                String dbPass = "20Sept@2003";
                                Connection conn = DriverManager.getConnection(dbUrl, dbUser, dbPass);
                                Statement stmt = conn.createStatement();
                                ResultSet rs = stmt.executeQuery("SELECT name FROM faculty");
                                while (rs.next()) {
                        %>
                        <option value="<%= rs.getString("name") %>"><%= rs.getString("name") %></option>
                        <%
                                }
                            } catch (Exception e) {
                                e.printStackTrace();
                            }
                        %>
                    </select><br><br>

                    <button type="submit" class="generate-btn">Add Practical</button>
                </form>
            </section>

            <section class="room-section">
    <h4>Practical List</h4>

    <!-- Filter Form -->
    <form action="managePractical.jsp" method="get" id="filterForm">
        <div style="display: flex; gap: 10px; margin-bottom: 20px;">
            <!-- Department Dropdown -->
            <select id="filterDepartment" name="department">
                <option value="All">All Departments</option>
                <%
                    try {
                        String dbUrl = "jdbc:mysql://localhost:3306/collegetimetable";
                        String dbUser = "root";
                        String dbPass = "20Sept@2003";
                        Connection conn = DriverManager.getConnection(dbUrl, dbUser, dbPass);
                        Statement stmt = conn.createStatement();
                        ResultSet rs = stmt.executeQuery("SELECT DISTINCT name FROM courses");
                        while (rs.next()) {
                %>
                <option value="<%= rs.getString("name") %>"><%= rs.getString("name") %></option>
                <%
                        }
                    } catch (Exception e) {
                        e.printStackTrace();
                    }
                %>
            </select>

            <!-- Semester Dropdown -->
            <select id="filterSemester" name="semester">
                <option value="All">All Semesters</option>
                <%
                    for (int i = 1; i <= 8; i++) {
                %>
                <option value="<%= i %>"><%= i %></option>
                <%
                    }
                %>
            </select>

            <!-- Faculty Dropdown -->
            <select id="filterFaculty" name="faculty">
                <option value="All">All Faculty</option>
                <%
                    try {
                        String dbUrl = "jdbc:mysql://localhost:3306/collegetimetable";
                        String dbUser = "root";
                        String dbPass = "20Sept@2003";
                        Connection conn = DriverManager.getConnection(dbUrl, dbUser, dbPass);
                        Statement stmt = conn.createStatement();
                        ResultSet rs = stmt.executeQuery("SELECT DISTINCT name FROM faculty ORDER BY name");
                        while (rs.next()) {
                %>
                <option value="<%= rs.getString("name") %>"><%= rs.getString("name") %></option>
                <%
                        }
                    } catch (Exception e) {
                        e.printStackTrace();
                    }
                %>
            </select>

            <button type="submit" class="generate-btn">Filter</button>
        </div>
    </form>

    <!-- Table to Display Filtered Practical List -->
    <table>
        <thead>
            <tr>
                <th>Practical Code</th>
                <th>Practical Name</th>
                <th>Department</th>
                <th>Semester</th>
                <th>Faculty</th>
                <th>Actions</th>
            </tr>
        </thead>
        <tbody>
            <%
                // Fetch filter parameters
                String filterDepartment = request.getParameter("department");
                String filterSemester = request.getParameter("semester");
                String filterFaculty = request.getParameter("faculty");

                // Set default values for filters
                if (filterDepartment == null) filterDepartment = "All";
                if (filterSemester == null) filterSemester = "All";
                if (filterFaculty == null) filterFaculty = "All";

                Connection conn = null;
                Statement stmt = null;
                ResultSet rs = null;

                try {
                	String dbUrl = "jdbc:mysql://localhost:3306/collegetimetable";
                    String dbUser = "root";
                    String dbPass = "20Sept@2003";
                    Class.forName("com.mysql.cj.jdbc.Driver");
                    conn = DriverManager.getConnection(dbUrl, dbUser, dbPass);
                    stmt = conn.createStatement();

                    // Build dynamic query based on filters
                    String query = "SELECT * FROM practicals WHERE 1=1";
                    if (!filterDepartment.equals("All")) {
                        query += " AND department = '" + filterDepartment + "'";
                    }
                    if (!filterSemester.equals("All")) {
                        query += " AND semester = " + filterSemester;
                    }
                    if (!filterFaculty.equals("All")) {
                        query += " AND faculty = '" + filterFaculty + "'";
                    }

                    rs = stmt.executeQuery(query);

                    while (rs.next()) {
                        String practicalCode = rs.getString("practicalCode");
                        String practicalName = rs.getString("practicalName");
                        String department = rs.getString("department");
                        int semester = rs.getInt("semester");
                        String faculty = rs.getString("faculty");
            %>
            <tr>
                <td><%= practicalCode %></td>
                <td><%= practicalName %></td>
                <td><%= department %></td>
                <td><%= semester %></td>
                <td><%= faculty %></td>
                <td>
                    <a href="editPractical.jsp?practicalCode=<%= practicalCode %>">Edit</a> |
                    <a href="deletePracticalServlet?practicalCode=<%= practicalCode %>" 
                        onclick="return confirm('Are you sure you want to delete this practical?')">Delete</a>
                </td>
            </tr>
            <%
                    }
                } catch (Exception e) {
                    e.printStackTrace();
                } finally {
                    if (rs != null) try { rs.close(); } catch (Exception e) { }
                    if (stmt != null) try { stmt.close(); } catch (Exception e) { }
                    if (conn != null) try { conn.close(); } catch (Exception e) { }
                }
            %>
        </tbody>
    </table>
</section>

        </main>
    </div>
</body>
</html>
