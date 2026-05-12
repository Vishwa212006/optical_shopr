<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%
    // STRICT SECURITY: Only allow users with the 'admin' role
    if (session.getAttribute("username") == null || !"admin".equals(session.getAttribute("role"))) {
        response.sendRedirect("index.html");
        return;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Admin Control Center - ClearVision</title>
    <style>
        * { box-sizing: border-box; font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif; margin: 0; padding: 0; }
        body { background-color: #1e1e2f; color: #fff; display: flex; scroll-behavior: smooth;}

        /* Sidebar Navigation */
        .sidebar { width: 250px; background-color: #171724; min-height: 100vh; padding: 30px 20px; box-shadow: 2px 0 10px rgba(0,0,0,0.5); position: sticky; top: 0; }
        .sidebar h2 { color: #007BFF; margin-bottom: 40px; text-align: center; font-size: 24px; }
        .sidebar a { display: block; color: #aaa; text-decoration: none; padding: 15px; margin-bottom: 10px; border-radius: 8px; transition: 0.3s; font-weight: bold; }
        .sidebar a:hover, .sidebar a.active { background-color: #007BFF; color: white; }
        .sidebar .btn-logout { background-color: #dc3545; color: white; margin-top: 50px; text-align: center; }
        .sidebar .btn-logout:hover { background-color: #c82333; }

        /* Main Content */
        .main-content { flex: 1; padding: 40px; }
        .header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 40px; border-bottom: 1px solid #333; padding-bottom: 20px; }
        
        .card { background: #27293d; padding: 25px; border-radius: 10px; box-shadow: 0 5px 15px rgba(0,0,0,0.2); margin-bottom: 40px; }
        .card h3 { color: #fff; margin-bottom: 20px; border-bottom: 1px solid #444; padding-bottom: 10px; }

        /* Tables */
        table { width: 100%; border-collapse: collapse; margin-top: 10px; }
        th, td { padding: 12px 15px; text-align: left; border-bottom: 1px solid #333; }
        th { background-color: #1d1e2c; color: #007BFF; font-weight: bold; text-transform: uppercase; font-size: 14px; }
        tr:hover { background-color: #32354a; }
        
        /* Action Buttons */
        .btn { padding: 8px 12px; border: none; border-radius: 5px; cursor: pointer; font-weight: bold; font-size: 13px; color: white; text-decoration: none; }
        .btn-add { background: #28a745; margin-bottom: 15px; display: inline-block; }
        .btn-add:hover { background: #218838; }
        .btn-edit { background: #ffc107; color: #222; }
        .btn-delete { background: #dc3545; }

        /* Add Product Form */
        .form-group { margin-bottom: 15px; }
        .form-group label { display: block; margin-bottom: 5px; color: #aaa; }
        .form-group input { width: 100%; padding: 10px; border: 1px solid #444; border-radius: 5px; background: #1e1e2f; color: white; }
        
        /* Badges */
        .badge { padding: 5px 10px; border-radius: 15px; font-size: 12px; font-weight: bold; }
        .badge-card { background: #17a2b8; color: white; }
        .badge-upi { background: #6f42c1; color: white; }
        .badge-cod { background: #fd7e14; color: white; }

        .alert-success { background: #28a745; color: white; padding: 15px; border-radius: 5px; margin-bottom: 20px; text-align: center; font-weight: bold; display: none;}
    </style>
</head>
<body>

    <div class="sidebar">
        <h2>Admin<span>Portal</span></h2>
        <a href="#orders">🛒 View Orders</a>
        <a href="#users">👥 User Activity</a>
        <a href="#inventory">📦 Manage Inventory</a>
        <a href="LogoutServlet" class="btn-logout">Logout</a>
        
    </div>

    <div class="main-content">
        <div class="header">
            <h1>Dashboard Overview</h1>
            <p>Welcome, <strong><%= session.getAttribute("username") %></strong></p>
        </div>

        <% if ("true".equals(request.getParameter("statusUpdated"))) { %>
            <div id="updateAlert" class="alert-success" style="display:block;">✅ Order status updated successfully!</div>
            <script> setTimeout(function() { document.getElementById('updateAlert').style.display = 'none'; }, 3000); </script>
        <% } %>

        <div class="card" id="orders">
            <h3>Recent Customer Orders</h3>
            <table>
                <thead>
                    <tr>
                        <th>Order ID</th>
                        <th>Customer Name</th>
                        <th>Product Details</th>
                        <th>Total Paid</th>
                        <th>Method</th>
                        <th>Order Date</th>
                        <th>Status & Action</th>
                    </tr>
                </thead>
                <tbody>
                    <%
                        try {
                            Connection con = DriverManager.getConnection("jdbc:mysql://localhost:3306/optical_shop", "root", "Vishwa@21");
                            PreparedStatement ps = con.prepareStatement("SELECT * FROM orders ORDER BY order_date DESC");
                            ResultSet rs = ps.executeQuery();
                            
                            boolean hasOrders = false;
                            SimpleDateFormat sdf = new SimpleDateFormat("MMM dd, yyyy HH:mm");
                            
                            while(rs.next()) {
                                hasOrders = true;
                                String method = rs.getString("payment_method");
                                String currentStatus = rs.getString("order_status");
                                String badgeClass = "badge-cod"; // default
                                if("Card".equals(method) || "Credit/Debit Card".equals(method)) badgeClass = "badge-card";
                                else if("UPI".equals(method) || "UPI (GPay/PhonePe)".equals(method)) badgeClass = "badge-upi";
                                
                                Timestamp ts = rs.getTimestamp("order_date");
                                String formattedDate = ts != null ? sdf.format(ts) : "Unknown";
                    %>
                    <tr>
                        <td>#ORD-00<%= rs.getInt("order_id") %></td>
                        <td>
                            <strong><%= rs.getString("customer_name") %></strong><br>
                            <small style="color: #888;"><%= rs.getString("location") %></small>
                        </td>
                        <td><%= rs.getString("product_name") %></td>
                        <td style="color: #28a745; font-weight: bold;">₹<%= String.format("%.2f", rs.getDouble("total_amount")) %></td>
                        <td><span class="badge <%= badgeClass %>"><%= method %></span></td>
                        <td><%= formattedDate %></td>
                        
                        <td>
                            <form action="UpdateOrderStatusServlet" method="POST" style="display:flex; gap:5px; align-items:center;">
                                <input type="hidden" name="orderId" value="<%= rs.getInt("order_id") %>">
                                <select name="newStatus" style="padding: 6px; border-radius: 4px; background: #1e1e2f; color: #fff; border: 1px solid #555; outline: none; font-weight:bold;">
                                    <option value="Pending" <%= "Pending".equals(currentStatus) ? "selected" : "" %>>Pending</option>
                                    <option value="Shipped" <%= "Shipped".equals(currentStatus) ? "selected" : "" %>>Shipped</option>
                                    <option value="Delivered" <%= "Delivered".equals(currentStatus) ? "selected" : "" %>>Delivered</option>
                                    <option value="Cancelled" <%= "Cancelled".equals(currentStatus) ? "selected" : "" %>>Cancelled</option>
                                </select>
                                <button type="submit" class="btn btn-edit" style="padding: 6px 10px;">Update</button>
                            </form>
                        </td>
                    </tr>
                    <%
                            }
                            if (!hasOrders) {
                                out.println("<tr><td colspan='7' style='text-align:center;'>No orders have been placed yet.</td></tr>");
                            }
                            con.close();
                        } catch (Exception e) {
                            out.println("<tr><td colspan='7' style='color:red;'>Error loading orders: Check if the 'orders' table exists in MySQL.</td></tr>");
                        }
                    %>
                </tbody>
            </table>
        </div>

        <div class="card" id="users">
            <h3>User Activity & Sessions</h3>
            <table>
                <thead>
                    <tr>
                        <th>Username</th>
                        <th>Role</th>
                        <th>Total Logins</th>
                        <th>Last Login Time</th>
                        <th>Current Session ID</th>
                    </tr>
                </thead>
                <tbody>
                    <%
                        try {
                            Connection con = DriverManager.getConnection("jdbc:mysql://localhost:3306/optical_shop", "root", "Vishwa@21");
                            PreparedStatement ps = con.prepareStatement("SELECT username, role, login_count, last_login, current_session_id FROM users ORDER BY last_login DESC");
                            ResultSet rs = ps.executeQuery();
                            
                            while(rs.next()) {
                                String userRole = rs.getString("role");
                                String sessionLabel = rs.getString("current_session_id");
                                if (sessionLabel == null) sessionLabel = "Offline";
                    %>
                    <tr>
                        <td><%= rs.getString("username") %></td>
                        <td><span style="color: <%= "admin".equals(userRole) ? "#ff4d4d" : "#007BFF" %>"><%= userRole.toUpperCase() %></span></td>
                        <td><%= rs.getInt("login_count") %></td>
                        <td><%= rs.getString("last_login") != null ? rs.getString("last_login") : "Never" %></td>
                        <td style="font-family: monospace; color: #aaa;"><%= sessionLabel %></td>
                    </tr>
                    <%
                            }
                            con.close();
                        } catch (Exception e) {
                            out.println("<tr><td colspan='5'>Error loading users.</td></tr>");
                        }
                    %>
                </tbody>
            </table>
        </div>

        <div class="card" id="inventory">
            <h3>Manage Store Products</h3>
            
            <form action="ManageProductServlet" method="POST" id="productForm" style="background: #1e1e2f; padding: 20px; border-radius: 8px; margin-bottom: 20px;">
                <h4 id="formTitle" style="margin-bottom: 15px; color: #28a745;">+ Add New Product</h4>
                
                <input type="hidden" name="action" id="formAction" value="add">
                <input type="hidden" name="productId" id="formProductId" value="">
                
                <div style="display: flex; gap: 15px;">
                    <div class="form-group" style="flex: 2;">
                        <label>Product Name</label>
                        <input type="text" name="productName" id="inputName" required>
                    </div>
                    <div class="form-group" style="flex: 1;">
                        <label>Price (₹)</label>
                        <input type="number" step="0.01" name="price" id="inputPrice" required>
                    </div>
                    <div class="form-group" style="flex: 3;">
                        <label>Image URL</label>
                        <input type="text" name="imageUrl" id="inputImage" required>
                    </div>
                </div>
                <button type="submit" id="formSubmitBtn" class="btn btn-add">Save Product</button>
                <button type="button" id="cancelEditBtn" class="btn btn-delete" style="display:none; margin-left: 10px;" onclick="cancelEdit()">Cancel Edit</button>
            </form>

            <table>
                <thead>
                    <tr>
                        <th>ID</th>
                        <th>Image</th>
                        <th>Product Name</th>
                        <th>Price</th>
                        <th>Actions</th>
                    </tr>
                </thead>
                <tbody>
                    <%
                        try {
                            Connection con = DriverManager.getConnection("jdbc:mysql://localhost:3306/optical_shop", "root", "Vishwa@21");
                            PreparedStatement ps = con.prepareStatement("SELECT * FROM products ORDER BY product_id DESC");
                            ResultSet rs = ps.executeQuery();
                            
                            while(rs.next()) {
                                int pId = rs.getInt("product_id");
                                String pName = rs.getString("product_name");
                                double pPrice = rs.getDouble("price");
                                String pImage = rs.getString("image_url");
                    %>
                    <tr>
                        <td><%= pId %></td>
                        <td><img src="<%= pImage %>" alt="product" style="width: 50px; height: 50px; object-fit: cover; border-radius: 5px;"></td>
                        <td><%= pName %></td>
                        <td>₹<%= String.format("%.2f", pPrice) %></td>
                        <td>
                            <button type="button" class="btn btn-edit" onclick="editProduct('<%= pId %>', '<%= pName.replace("'", "\\'") %>', '<%= pPrice %>', '<%= pImage %>')">Edit</button>

                            <form action="ManageProductServlet" method="POST" style="display:inline;">
                                <input type="hidden" name="action" value="delete">
                                <input type="hidden" name="productId" value="<%= pId %>">
                                <button type="submit" class="btn btn-delete" onclick="return confirm('Delete this product?')">Delete</button>
                            </form>
                        </td>
                    </tr>
                    <%
                            }
                            con.close();
                        } catch (Exception e) {
                            out.println("<tr><td colspan='5'>Error loading products.</td></tr>");
                        }
                    %>
                </tbody>
            </table>
        </div>
    </div>

    <script>
        function editProduct(id, name, price, imageUrl) {
            document.getElementById('formTitle').innerText = "✏️ Update Product (ID: " + id + ")";
            document.getElementById('formTitle').style.color = "#ffc107";
            document.getElementById('formAction').value = "update";
            document.getElementById('formProductId').value = id;
            document.getElementById('inputName').value = name;
            document.getElementById('inputPrice').value = price;
            document.getElementById('inputImage').value = imageUrl;
            document.getElementById('formSubmitBtn').innerText = "Update Product";
            document.getElementById('formSubmitBtn').className = "btn btn-edit";
            document.getElementById('cancelEditBtn').style.display = "inline-block";
            window.scrollTo({ top: document.getElementById('inventory').offsetTop, behavior: 'smooth' });
        }

        function cancelEdit() {
            document.getElementById('formTitle').innerText = "+ Add New Product";
            document.getElementById('formTitle').style.color = "#28a745";
            document.getElementById('formAction').value = "add";
            document.getElementById('formProductId').value = "";
            document.getElementById('productForm').reset();
            document.getElementById('formSubmitBtn').innerText = "Save Product";
            document.getElementById('formSubmitBtn').className = "btn btn-add";
            document.getElementById('cancelEditBtn').style.display = "none";
        }
    </script>
</body>
</html>