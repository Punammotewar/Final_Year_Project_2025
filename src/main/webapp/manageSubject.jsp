<%@ page import="java.sql.Connection, java.sql.DriverManager, java.sql.ResultSet, java.sql.Statement, java.sql.PreparedStatement" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Manage Subjects</title>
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
                <li><a href="manageSubject.jsp" class="active">Subject</a></li>
                <li><a href="managePractical.jsp">Practical</a></li>
                <li><a href="savedTimetable.jsp">Saved Timetable</a></li>
                <li><a href="logout.jsp">Log Out</a></li>
            </ul>
        </nav>

        <main class="content">
            <header>
                <h2>Manage Subjects</h2>
            </header>

            <section class="add-room-section">
                <h4>Add New Subject</h4>
                <form action="ManageSubjectsServlet" method="post">
                    <label for="subjectCode">Subject Code:</label>
                    <input type="text" id="subjectCode" name="subjectCode" required><br><br>

                    <label for="subjectName">Subject Name:</label>
                    <input type="text" id="subjectName" name="subjectName" required><br><br>

                    <label for="department">Department:</label>
                    <select id="department" name="department" required>
                        <option value="">Select Department</option>
                        <%
                            String dbUrl = "jdbc:mysql://localhost:3306/collegetimetable";
                            String dbUser = "root";
                            String dbPass = "20Sept@2003";
                            Connection conn = null;
                            Statement stmt = null;
                            ResultSet rs = null;

                            try {
                                conn = DriverManager.getConnection(dbUrl, dbUser, dbPass);
                                stmt = conn.createStatement();
                                rs = stmt.executeQuery("SELECT DISTINCT name FROM courses");
                                while (rs.next()) {
                        %>
                        <option value="<%= rs.getString("name") %>"><%= rs.getString("name") %></option>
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
                    </select><br><br>

                    <label for="semester">Semester:</label>
                    <select id="semester" name="semester" required>
                        <option value="">Select Semester</option>
                        <% for (int i = 1; i <= 8; i++) { %>
                        <option value="<%= i %>"><%= i %></option>
                        <% } %>
                    </select><br><br>

                    <label for="faculty">Faculty:</label>
                    <select id="faculty" name="faculty" required>
                        <option value="">Select Faculty</option>
                        <%
                            try {
                                conn = DriverManager.getConnection(dbUrl, dbUser, dbPass);
                                stmt = conn.createStatement();
                                rs = stmt.executeQuery("SELECT DISTINCT name FROM faculty");
                                while (rs.next()) {
                        %>
                        <option value="<%= rs.getString("name") %>"><%= rs.getString("name") %></option>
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
                    </select><br><br>

                    <button type="submit" class="generate-btn">Add Subject</button>
                </form>
            </section>

            <section class="room-section">
                <h4>Subject List</h4>
                <form method="get" action="manageSubject.jsp">
                    <label for="filterDepartment">Department:</label>
                    <select id="filterDepartment" name="department">
                        <option value="">All</option>
                        <% 
                            try {
                                conn = DriverManager.getConnection(dbUrl, dbUser, dbPass);
                                stmt = conn.createStatement();
                                rs = stmt.executeQuery("SELECT DISTINCT name FROM courses ORDER BY name ASC");
                                while (rs.next()) {
                        %>
                        <option value="<%= rs.getString("name") %>" <%= request.getParameter("department") != null && request.getParameter("department").equals(rs.getString("name")) ? "selected" : "" %>><%= rs.getString("name") %></option>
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
                    </select>

                    <label for="filterSemester">Semester:</label>
                    <select id="filterSemester" name="semester">
                        <option value="">All</option>
                        <% for (int i = 1; i <= 8; i++) { %>
                        <option value="<%= i %>" <%= request.getParameter("semester") != null && request.getParameter("semester").equals(String.valueOf(i)) ? "selected" : "" %>><%= i %></option>
                        <% } %>
                    </select>

                    <label for="filterFaculty">Faculty:</label>
                    <select id="filterFaculty" name="faculty">
                        <option value="">All</option>
                        <% 
                            try {
                                conn = DriverManager.getConnection(dbUrl, dbUser, dbPass);
                                stmt = conn.createStatement();
                                rs = stmt.executeQuery("SELECT DISTINCT name FROM faculty ORDER BY name ASC");
                                while (rs.next()) {
                        %>
                        <option value="<%= rs.getString("name") %>" <%= request.getParameter("faculty") != null && request.getParameter("faculty").equals(rs.getString("name")) ? "selected" : "" %>><%= rs.getString("name") %></option>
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
                    </select>

                    <button type="submit">Filter</button>
                </form>

                <table>
                    <thead>
                        <tr>
                            <th>Subject Code</th>
                            <th>Subject Name</th>
                            <th>Semester</th>
                            <th>Department</th>
                            <th>Faculty</th>
                            <th>Actions</th>
                        </tr>
                    </thead>
                    <tbody>
                        <%
                            String departmentFilter = request.getParameter("department");
                            String semesterFilter = request.getParameter("semester");
                            String facultyFilter = request.getParameter("faculty");
                            String query = "SELECT * FROM subjects WHERE 1=1";
                            if (departmentFilter != null && !departmentFilter.isEmpty()) {
                                query += " AND department = ?";
                            }
                            if (semesterFilter != null && !semesterFilter.isEmpty()) {
                                query += " AND semester = ?";
                            }
                            if (facultyFilter != null && !facultyFilter.isEmpty()) {
                                query += " AND faculty = ?";
                            }

                            try {
                                conn = DriverManager.getConnection(dbUrl, dbUser, dbPass);
                                PreparedStatement ps = conn.prepareStatement(query);
                                int paramIndex = 1;
                                if (departmentFilter != null && !departmentFilter.isEmpty()) {
                                    ps.setString(paramIndex++, departmentFilter);
                                }
                                if (semesterFilter != null && !semesterFilter.isEmpty()) {
                                    ps.setInt(paramIndex++, Integer.parseInt(semesterFilter));
                                }
                                if (facultyFilter != null && !facultyFilter.isEmpty()) {
                                    ps.setString(paramIndex++, facultyFilter);
                                }
                                rs = ps.executeQuery();

                                while (rs.next()) {
                                    String subjectCode = rs.getString("subjectCode");
                                    String subjectName = rs.getString("subjectName");
                                    int semester = rs.getInt("semester");
                                    String department = rs.getString("department");
                                    String faculty = rs.getString("faculty");
                        %>
                        <tr>
                            <td><%= subjectCode %></td>
                            <td><%= subjectName %></td>
                            <td><%= semester %></td>
                            <td><%= department %></td>
                            <td><%= faculty %></td>
                            <td>
                                <a href="editSubject.jsp?subjectCode=<%= subjectCode %>">Edit</a> |
                                <a href="deleteSubjectServlet?subjectCode=<%= subjectCode %>">Delete</a>
                            </td>
                        </tr>
                        <%
                                }
                            } catch (Exception e) {
                                e.printStackTrace();
                            } finally {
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
