<%@ page import="java.util.*, java.sql.*, java.util.stream.Collectors, java.util.stream.Stream" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Setup Timetable</title>
    <style>
    /* Body styling for better alignment and aesthetics */
    body {
        font-family: 'Roboto', Arial, sans-serif;
        background: linear-gradient(135deg, #4caf50, #81c784);
        display: flex;
        justify-content: center;
        align-items: center;
        min-height: 100vh;
        margin: 0;
        color: #333;
    }

    /* Centered container for the content */
    .selection-container {
        background-color: #ffffff;
        padding: 40px;
        border-radius: 12px;
        box-shadow: 0 6px 15px rgba(0, 0, 0, 0.2);
        max-width: 1000px;
        width: 100%;
        text-align: center;
        overflow-x: auto;
    }

    /* Heading styling */
    h2 {
        margin-bottom: 20px;
        color: #2e7d32;
        font-size: 24px;
        font-weight: 600;
    }

    .semester-block {
        margin-bottom: 30px;
        padding: 20px;
        border: 2px solid #4caf50;
        border-radius: 10px;
        background-color: #f9f9f9;
    }

    h3 {
        color: #388e3c;
        margin: 30px 0 15px;
        font-size: 20px;
        font-weight: 500;
    }

    h4 {
        color: #2e7d32;
        margin: 20px 0 10px;
        font-size: 18px;
        font-weight: bold;
    }

    /* Styling for tables */
    table {
        width: 100%;
        margin-bottom: 20px;
        border-collapse: collapse;
        background: #fff;
    }

    th, td {
        padding: 12px 15px;
        text-align: left;
        border: 1px solid #ddd;
    }

    th {
        background-color: #388e3c;
        color: white;
        font-weight: 600;
        text-transform: uppercase;
    }

    td {
        background-color: #f7fdf7;
    }

    /* Form label styling */
    label {
        font-size: 16px;
        color: #555;
        margin-bottom: 8px;
        display: block;
        text-align: left;
    }

    /* Styling for input and select fields */
    input[type="number"], select {
        width: calc(100% - 20px);
        padding: 10px;
        margin-bottom: 15px;
        border: 1px solid #ccc;
        border-radius: 8px;
        background-color: #fff;
        font-size: 14px;
        color: #333;
    }

    input[type="number"]:focus, select:focus {
        border-color: #4caf50;
        outline: none;
        box-shadow: 0 0 5px rgba(76, 175, 80, 0.5);
    }

    /* Button styling */
    button {
        background-color: #4caf50;
        color: white;
        padding: 12px 25px;
        border: none;
        border-radius: 8px;
        cursor: pointer;
        font-size: 16px;
        font-weight: bold;
        transition: background-color 0.3s ease, transform 0.2s ease;
    }

    button:hover {
        background-color: #45a049;
        transform: scale(1.03);
    }

    button:active {
        transform: scale(1);
    }

    /* Error message styling */
    .error {
        color: #d32f2f;
        font-size: 14px;
        margin-top: 10px;
    }

    /* Responsiveness */
    @media (max-width: 768px) {
        .selection-container {
            padding: 20px;
        }

        h2 {
            font-size: 20px;
        }

        h3 {
            font-size: 18px;
        }

        th, td {
            padding: 10px;
        }

        button {
            padding: 10px 20px;
        }
    }

    /* Styling for radio buttons */
    .radio-container {
        margin-top: 10px;
        display: flex;
        justify-content: center;
    }

    .radio-container label {
        margin: 0 10px;
        display: flex;
        align-items: center;
        font-size: 16px;
    }

    .radio-container input[type="radio"] {
        margin-right: 5px;
    }

    /* Styling for checkboxes */
    .checkbox-container {
        margin-top: 10px;
        display: flex;
        flex-wrap: wrap;
        justify-content: center;
    }

    .checkbox-container label {
        margin: 0 10px;
        display: flex;
        align-items: center;
        font-size: 16px;
    }

    .checkbox-container input[type="checkbox"] {
        margin-right: 5px;
    }
    </style>
    <script>
        function handleTypeChange(selectElement, name) {
            var radioContainer = document.getElementById('radioContainer_' + name);
            if (selectElement.value === 'Professional Elective') {
                if (!radioContainer) {
                    radioContainer = document.createElement('div');
                    radioContainer.className = 'radio-container';
                    radioContainer.id = 'radioContainer_' + name;
                    for (let i = 1; i <= 6; i++) {
                        var label = document.createElement('label');
                        var radio = document.createElement('input');
                        radio.type = 'radio';
                        radio.name = 'record_' + name;
                        radio.value = i;
                        radio.onchange = function() {
                            document.getElementById('record_' + name).value = this.value;
                        };
                        label.appendChild(radio);
                        label.appendChild(document.createTextNode(i));
                        radioContainer.appendChild(label);
                    }
                    selectElement.parentNode.appendChild(radioContainer);
                    var hiddenInput = document.createElement('input');
                    hiddenInput.type = 'hidden';
                    hiddenInput.name = 'record_' + name;
                    hiddenInput.id = 'record_' + name;
                    selectElement.parentNode.appendChild(hiddenInput);
                }
                radioContainer.style.display = 'flex';
            } else if (radioContainer) {
                radioContainer.style.display = 'none';
            }
        }

        function handleBatchChange(checkboxElement, name) {
            var checkboxes = document.querySelectorAll('input[name="batch_' + name + '"]:checked');
            var selectedBatches = Array.from(checkboxes).map(checkbox => checkbox.value);
            document.getElementById('batch_' + name).value = selectedBatches.join(',');
        }
    </script>
</head>
<body>
    <div class="selection-container">
        <h2>Setup Timetable for Department: <%= request.getParameter("department") %>, Session: <%= request.getParameter("session") %>, Year: <%= request.getParameter("year") %></h2>
        <form action="ProcessTimetableSetupServlet" method="post">
            <input type="hidden" name="department" value="<%= request.getParameter("department") %>">
            <input type="hidden" name="session" value="<%= request.getParameter("session") %>">
            <input type="hidden" name="year" value="<%= request.getParameter("year") %>">

            <h3>Semesters and Subjects</h3>
            <%
                try {
                    String selectedSession = request.getParameter("session");
                    List<Integer> validSemesters = new ArrayList<>();
                    if ("Winter".equals(selectedSession)) {
                        validSemesters = Arrays.asList(3, 5, 7);
                    } else if ("Summer".equals(selectedSession)) {
                        validSemesters = Arrays.asList(4, 6, 8);
                    }

                    Class.forName("com.mysql.cj.jdbc.Driver");
                    Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/collegetimetable", "root", "20Sept@2003");

                    for (Integer sem : validSemesters) {
            %>
                        <div class="semester-block">
                            <h4>Semester <%= sem %></h4>
                            <div class="table-container">
                                <table>
                                    <tr>
                                        <th>Subject</th>
                                        <th>Number of Slots</th>
                                        <th>Type</th>
                                    </tr>
                                    <%
                                        PreparedStatement stmt = conn.prepareStatement("SELECT subjectName FROM subjects WHERE department = ? AND semester = ?");
                                        stmt.setString(1, request.getParameter("department"));
                                        stmt.setInt(2, sem);
                                        ResultSet rs = stmt.executeQuery();
                                        List<String> subjectNames = new ArrayList<>();
                                        while (rs.next()) {
                                            String subjectName = rs.getString("subjectName");
                                            subjectNames.add(subjectName);
                                    %>
                                            <tr>
                                                <td><%= subjectName %></td>
                                                <td><input type="number" name="slots_<%= subjectName %>_<%= sem %>" min="1" required></td>
                                                <td>
                                                    <select name="type_<%= subjectName %>_<%= sem %>" onchange="handleTypeChange(this, '<%= subjectName %>_<%= sem %>')">
                                                        <option value="Regular">Regular</option>
                                                        <option value="Professional Elective">Professional Elective</option>
                                                        <%
                                                            if (sem == 5 || sem == 6) {
                                                        %>
                                                                <option value="Open Elective">Open Elective</option>
                                                        <%
                                                            }
                                                        %>
                                                    </select>
                                                </td>
                                            </tr>
                                    <%
                                        }
                                        rs.close();
                                        stmt.close();
                                    %>
                                    <input type="hidden" name="subjectNames_<%= sem %>" value="<%= String.join(",", subjectNames) %>">
                                </table>
                            </div>
                            <h4>Practicals for Semester <%= sem %></h4>
                            <div class="table-container">
                                <table>
                                    <tr>
                                        <th>Practical</th>
                                        <th>Number of Slots</th>
                                        <th>Batches</th>
                                        <th>Type</th>
                                        <th>Lab</th>
                                    </tr>
                                    <%
                                        PreparedStatement practicalStmt = conn.prepareStatement("SELECT practicalCode, practicalName FROM practicals WHERE department = ? AND semester = ?");
                                        practicalStmt.setString(1, request.getParameter("department"));
                                        practicalStmt.setInt(2, sem);
                                        ResultSet practicalRs = practicalStmt.executeQuery();

                                        // Fetch all labs
                                        PreparedStatement labStmt = conn.prepareStatement("SELECT name FROM rooms WHERE type = 'Lab'");
                                        ResultSet labRs = labStmt.executeQuery();

                                        // Store labs in a list
                                        List<String> labs = new ArrayList<>();
                                        while (labRs.next()) {
                                            labs.add(labRs.getString("name"));
                                        }
                                        labRs.close();

                                        // Generate rows for each practical
                                        List<String> practicalCodes = new ArrayList<>();
                                        while (practicalRs.next()) {
                                            String practicalCode = practicalRs.getString("practicalCode");
                                            String practicalName = practicalRs.getString("practicalName");
                                            practicalCodes.add(practicalCode);
                                    %>
                                            <tr>
                                                <td><%= practicalName %></td>
                                                <td><input type="number" name="slots_<%= practicalCode %>_<%= sem %>" min="1" required></td>
                                                <td>
                                                    <div class="checkbox-container" id="checkboxContainer_<%= practicalCode %>_<%= sem %>">
                                                        <% for (String batch : Arrays.asList("A", "B", "C", "D", "E", "F", "G", "H")) { %>
                                                            <label>
                                                                <input type="checkbox" name="batch_<%= practicalCode %>_<%= sem %>" value="<%= batch %>" onchange="handleBatchChange(this, '<%= practicalCode %>_<%= sem %>')">
                                                                <%= batch %>
                                                            </label>
                                                        <% } %>
                                                    </div>
                                                    <input type="hidden" name="batch_<%= practicalCode %>_<%= sem %>" id="batch_<%= practicalCode %>_<%= sem %>">
                                                </td>
                                                <td>
                                                    <select name="type_<%= practicalCode %>_<%= sem %>" onchange="handleTypeChange(this, '<%= practicalCode %>_<%= sem %>')">
                                                        <option value="Regular">Regular</option>
                                                        <option value="Professional Elective">Professional Elective</option>
                                                    </select>
                                                </td>
                                                <td>
                                                    <select name="lab_<%= practicalCode %>_<%= sem %>">
                                                        <option value="">Select Lab</option>
                                                        <% for (String lab : labs) { %>
                                                            <option value="<%= lab %>"><%= lab %></option>
                                                        <% } %>
                                                    </select>
                                                </td>
                                            </tr>
                                    <%
                                        }
                                        practicalRs.close();
                                        practicalStmt.close();
                                    %>
                                    <input type="hidden" name="practicalCodes_<%= sem %>" value="<%= String.join(",", practicalCodes) %>">
                                </table>
                            </div>
                        </div>
            <%
                    }
                    conn.close();
            %>
            <%
                } catch (Exception e) {
                    e.printStackTrace();
            %>
                    <div class="error">Error loading subjects and practicals</div>
            <%
                }
            %>

            <button type="submit">Submit</button>
        </form>
    </div>
</body>
</html>