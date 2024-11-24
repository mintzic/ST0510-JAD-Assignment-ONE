<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%@ page import="java.util.*"%>
<%@ page import="services.Database"%>

<%
// Get pagination parameters
int currentPage = 1;
String searchTerm = "";
String categoryFilter = "";
int pageSize = 12;

try {
	if (request.getParameter("p") != null) {
		currentPage = Integer.parseInt(request.getParameter("p"));
	}
	if (request.getParameter("search") != null) {
		searchTerm = request.getParameter("search").trim();
	}
	if (request.getParameter("category") != null) {
		categoryFilter = request.getParameter("category");
	}

	// Build the SQL query with filters
	StringBuilder sqlBuilder = new StringBuilder();
	sqlBuilder.append("SELECT s.* ,s.name as service_name, c.type as category_type, ")
	.append("(SELECT a.asset_url FROM service_asset sa ").append("JOIN asset a ON sa.asset_id = a.asset_id ")
	.append("WHERE sa.service_id = s.service_id LIMIT 1) as image_url, ").append("st.status_name ")
	.append("FROM service s ").append("JOIN category c ON s.category_id = c.category_id ")
	.append("JOIN status st ON s.status_id = st.status_id ")
	.append("WHERE (s.name LIKE ? OR s.description LIKE ?) ");

	if (!categoryFilter.isEmpty()) {
		sqlBuilder.append("AND c.name = ? ");
	}

	sqlBuilder.append("ORDER BY s.created_at DESC LIMIT ? OFFSET ?");

	// Create parameter list
	List<Object> params = new ArrayList<>();
	params.add("%" + searchTerm + "%");
	params.add("%" + searchTerm + "%");
	if (!categoryFilter.isEmpty()) {
		params.add(categoryFilter);
	}
	params.add(pageSize);
	params.add((currentPage - 1) * pageSize);

	// Execute query
	List<Map<String, Object>> services = Database.query(sqlBuilder.toString(), params.toArray());

	// Get total count for pagination
	StringBuilder countSql = new StringBuilder();
	countSql.append("SELECT COUNT(*) as total FROM service s ")
	.append("JOIN category c ON s.category_id = c.category_id ")
	.append("WHERE (s.name LIKE ? OR s.description LIKE ?) ");

	if (!categoryFilter.isEmpty()) {
		countSql.append("AND c.name = ?");
	}

	params = new ArrayList<>();
	params.add("%" + searchTerm + "%");
	params.add("%" + searchTerm + "%");
	if (!categoryFilter.isEmpty()) {
		params.add(categoryFilter);
	}

	Map<String, Object> countResult = Database.queryOne(countSql.toString(), params.toArray());
	int totalRecords = ((Number) countResult.get("total")).intValue();
	int totalPages = (int) Math.ceil(totalRecords * 1.0 / pageSize);

	// Get category list for filter
	List<Map<String, Object>> categories = Database.query("SELECT DISTINCT c.name, c.type FROM category c "
	+ "JOIN service s ON c.category_id = s.category_id " + "ORDER BY c.type, c.name");

	// Get messages
	request.setAttribute("message", request.getParameter("message"));
	request.setAttribute("error", request.getParameter("error"));
%>

<!-- Messages Section -->
<jsp:include page="../components/messages.jsp"></jsp:include>

<!-- Search and Filter Section -->
<div class="bg-white p-4 rounded-lg shadow mb-6">
	<form method="GET" action="" class="space-y-4">
		<input type="hidden" name="page" value="services">
		<div class="flex gap-4">
			<div class="flex-1 relative">
				<span
					class="absolute inset-y-0 left-0 pl-3 flex items-center pointer-events-none">
					<i data-lucide="search" class="h-5 w-5 text-gray-400"></i>
				</span> <input type="text" name="search" value="<%=searchTerm%>"
					class="block w-full pl-10 pr-12 py-2 rounded-lg border border-gray-300 focus:outline-none focus:ring-2 focus:ring-blue-500 focus:border-transparent"
					placeholder="Search services...">
			</div>
			<select name="category"
				class="rounded-lg border border-gray-300 focus:outline-none focus:ring-2 focus:ring-blue-500 focus:border-transparent">
				<option value="">All Categories</option>
				<%
				String currentType = "";
				for (Map<String, Object> category : categories) {
					String type = (String) category.get("type");
					String name = (String) category.get("name");

					if (!type.equals(currentType)) {
						if (!currentType.isEmpty()) {
				%></optgroup>
				<%
				}
				currentType = type;
				%><optgroup label="<%=type%>">
					<%
					}
					%>
					<option value="<%=name%>"
						<%=name.equals(categoryFilter) ? "selected" : ""%>>
						<%=name%>
					</option>
					<%
					}
					%>
				</optgroup>
			</select>
			<button type="submit"
				class="bg-blue-600 text-white px-6 py-2 rounded-lg hover:bg-blue-700 transition-colors flex items-center gap-2">
				<i data-lucide="filter" class="h-4 w-4"></i> <span>Search</span>
			</button>
			<a
				href="${pageContext.request.contextPath}/admin/dashboard.jsp?page=serviceForm"
				class="bg-green-600 text-white px-6 py-2 rounded-lg hover:bg-green-700 transition-colors flex items-center gap-2">
				<i data-lucide="plus" class="h-4 w-4"></i> <span>New Service</span>
			</a>
		</div>
	</form>
</div>

<!-- Services Grid -->
<div
	class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 xl:grid-cols-4 gap-6">
	<%
	if (services.isEmpty()) {
	%>
	<div class="col-span-full">
		<div class="bg-white rounded-lg shadow p-6 text-center text-gray-500">
			No services found
			<%
		if (!searchTerm.isEmpty() || !categoryFilter.isEmpty()) {
		%>
			with the current filters
			<%
		}
		%>
		</div>
	</div>
	<%
	} else {
	// System.out.println(services.get(1));
	for (Map<String, Object> service : services) {
		// System.out.println(service.get("name"));
		String imageUrl = (String) service.get("image_url");
		String statusName = (String) service.get("status_name");
		boolean isActive = "active".equalsIgnoreCase(statusName);
	%>
	<div
		class="bg-white rounded-lg shadow-lg overflow-hidden flex flex-col">
		<!-- Image -->
		<div class="relative h-48">
			<%
			if (imageUrl != null && !imageUrl.isEmpty()) {
			%>
			<img src="<%=imageUrl%>" alt="<%=service.get("name")%>"
				class="w-full h-full object-cover">
			<%
			} else {
			%>
			<div
				class="w-full h-full bg-gray-200 flex items-center justify-center">
				<i data-lucide="image" class="h-12 w-12 text-gray-400"></i>
			</div>
			<%
			}
			%>
			<span
				class="absolute top-2 right-2 inline-flex px-2.5 py-0.5 rounded-full text-xs font-medium
                           <%=isActive ? "bg-green-100 text-green-800" : "bg-red-100 text-red-800"%>">
				<%=statusName%>
			</span>
		</div>

		<!-- Content -->
		<div class="p-4 flex-grow">
			<div class="mb-2">
				<h3 class="text-lg font-semibold text-gray-900"><%=service.get("name")%></h3>
				<!--  <p class="text-sm text-gray-600"><%=service.get("category_name")%></p>-->
			</div>
			<p class="text-gray-500 text-sm line-clamp-2 mb-4">
				<%=service.get("description")%>
			</p>
			<div class="mt-2">
				<span
					class="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium bg-blue-100 text-blue-800">
					$<%=String.format("%.2f", service.get("rate"))%>/hr
				</span>
			</div>
		</div>

		<!-- Actions -->
		<div class="p-4 bg-gray-50 border-t border-gray-100">
    <div class="flex justify-end gap-2">
        <a href="${pageContext.request.contextPath}/services?action=edit&id=<%=service.get("service_id")%>&returnPage=services"
            class="inline-flex items-center px-3 py-1.5 border border-transparent text-sm font-medium rounded-md text-white bg-blue-600 hover:bg-blue-700">
            <i data-lucide="edit" class="h-4 w-4 mr-1.5"></i> Edit
        </a>
        <a href="${pageContext.request.contextPath}/services?action=delete&id=<%=service.get("service_id")%>&returnPage=services"
            class="inline-flex items-center px-3 py-1.5 border border-transparent text-sm font-medium rounded-md text-white bg-red-600 hover:bg-red-700">
            <i data-lucide="trash-2" class="h-4 w-4 mr-1.5"></i> Delete
        </a>
    </div>
</div>
	</div>
	<%
	}
	}
	%>
</div>

<!-- Pagination -->
<%
if (totalPages > 1) {
%>
<jsp:include page="../components/pagination.jsp">
	<jsp:param name="currentPage" value="<%=currentPage%>" />
	<jsp:param name="totalPages" value="<%=totalPages%>" />
	<jsp:param name="totalRecords" value="<%=totalRecords%>" />
	<jsp:param name="pageSize" value="<%=pageSize%>" />
	<jsp:param name="searchTerm" value="<%=searchTerm%>" />
	<jsp:param name="categoryFilter" value="<%=categoryFilter%>" />
	<jsp:param name="pageName" value="services" />
</jsp:include>
<%
}
%>

<%
} catch (Exception e) {
e.printStackTrace();
%>
<div class="bg-red-100 border-l-4 border-red-500 p-4">
	<div class="flex">
		<div class="flex-shrink-0">
			<i data-lucide="alert-circle" class="h-5 w-5 text-red-500"></i>
		</div>
		<div class="ml-3">
			<p class="text-sm text-red-700">
				Error loading services:
				<%=e.getMessage()%>
			</p>
		</div>
	</div>
</div>
<%
}
%>

<script src="<%= request.getContextPath() %>/admin/assets/js/serviceForm.js"></script>
<script>
document.addEventListener('DOMContentLoaded', function() {
    // Initialize Lucide icons
    lucide.createIcons();
});
</script>