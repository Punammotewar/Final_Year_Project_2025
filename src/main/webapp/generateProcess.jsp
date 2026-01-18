<%@ page import="java.sql.*" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Select Department, Semester, and Year</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            background-color: #f2f2f2;
            display: flex;
            justify-content: center;
            align-items: center;
            height: 100vh;
            margin: 0;
        }

        .selection-container {
            background-color: white;
            padding: 30px;
            border-radius: 10px;
            box-shadow: 0 4px 8px rgba(0, 0, 0, 0.1);
            width: 350px;
            text-align: center;
        }

        h2 {
            margin-bottom: 20px;
            color: #333;
        }

        label {
            font-size: 16px;
            color: #555;
            margin-bottom: 10px;
            display: block;
        }

        select, input[type="number"] {
            width: 100%;
            padding: 10px;
            margin-bottom: 20px;
            border: 1px solid #ddd;
            border-radius: 5px;
            background-color: #fff;
            font-size: 14px;
        }

        button {
            background-color: #4CAF50;
            color: white;
            padding: 10px 20px;
            border: none;
            border-radius: 5px;
            cursor: pointer;
            font-size: 16px;
            width: 100%;
        }

        button:hover {
            background-color: #45a049;
        }

        .error {
            color: red;
            font-size: 14px;
        }
    </style>
</head>
<body>
    <div class="selection-container">
        <h2>Select Department, Session, and Year</h2>
        <form action="setupTimetable.jsp" method="POST">
            <label for="department">Department:</label>
            <select id="department" name="department" required>
                <option value="">Select Department</option>
                <%
                    // Connect to the database
                    try {
                        Class.forName("com.mysql.cj.jdbc.Driver");
                        Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/collegetimetable", "root", "20Sept@2003");
                        Statement stmt = conn.createStatement();
                        ResultSet rs = stmt.executeQuery("SELECT name FROM courses");

                        // Loop through the result and add options to the dropdown
                        while (rs.next()) {
                            String departmentName = rs.getString("name");
                %>
                            <option value="<%= departmentName %>"><%= departmentName %></option>
                <%
                        }
                        conn.close();
                    } catch (Exception e) {
                        e.printStackTrace();
                %>
                    <option value="">Error loading departments</option>
                <%
                    }
                %>
            </select>

            <label for="session">Session:</label>
            <select id="session" name="session" required>
                <option value="">Select Session</option>
                <option value="Winter">Winter Session</option>
                <option value="Summer">Summer Session</option>
            </select>

            <label for="year">Year:</label>
            <input type="number" id="year" name="year" value="" required min="2021" max="2030">

            <button type="submit">Submit</button>
        </form>
    </div>
</body>
</html>