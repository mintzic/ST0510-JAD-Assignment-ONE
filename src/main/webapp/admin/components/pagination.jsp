<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
int currentPage = Integer.parseInt(request.getParameter("currentPage"));
int totalPages = Integer.parseInt(request.getParameter("totalPages"));
int totalRecords = Integer.parseInt(request.getParameter("totalRecords"));
int pageSize = Integer.parseInt(request.getParameter("pageSize"));
String searchTerm = request.getParameter("searchTerm");
%>

<div class="border-t border-gray-200 px-4 py-3 flex items-center justify-between">
    <!-- Mobile pagination -->
    <div class="flex-1 flex justify-between sm:hidden">
        <% if (currentPage > 1) { %>
            <a href="?page=sessions&p=<%=currentPage - 1%>&search=<%=searchTerm%>"
               class="relative inline-flex items-center px-4 py-2 border border-gray-300 text-sm font-medium rounded-md text-gray-700 bg-white hover:bg-gray-50">
                <i data-lucide="chevron-left" class="h-4 w-4 mr-2"></i> Previous
            </a>
        <% } %>
        <% if (currentPage < totalPages) { %>
            <a href="?page=sessions&p=<%=currentPage + 1%>&search=<%=searchTerm%>"
               class="relative inline-flex items-center px-4 py-2 border border-gray-300 text-sm font-medium rounded-md text-gray-700 bg-white hover:bg-gray-50">
                Next <i data-lucide="chevron-right" class="h-4 w-4 ml-2"></i>
            </a>
        <% } %>
    </div>

    <!-- Desktop pagination -->
    <div class="hidden sm:flex-1 sm:flex sm:items-center sm:justify-between">
        <div>
            <p class="text-sm text-gray-700">
                <span class="flex items-center gap-2">
                    <i data-lucide="list" class="h-4 w-4 text-gray-400"></i>
                    Showing 
                    <span class="font-medium"><%=(currentPage - 1) * pageSize + 1%></span>
                    to 
                    <span class="font-medium"><%=Math.min(currentPage * pageSize, totalRecords)%></span>
                    of 
                    <span class="font-medium"><%=totalRecords%></span>
                    results
                </span>
            </p>
        </div>
        <div>
            <nav class="relative z-0 inline-flex rounded-md shadow-sm -space-x-px" aria-label="Pagination">
                <!-- Previous page -->
                <% if (currentPage > 1) { %>
                    <a href="?page=sessions&p=<%=currentPage - 1%>&search=<%=searchTerm%>"
                       class="relative inline-flex items-center px-2 py-2 rounded-l-md border border-gray-300 bg-white text-sm font-medium text-gray-500 hover:bg-gray-50">
                        <span class="sr-only">Previous</span>
                        <i data-lucide="chevron-left" class="h-5 w-5"></i>
                    </a>
                <% } %>

                <!-- Page numbers -->
                <%
                int startPage = Math.max(1, currentPage - 2);
                int endPage = Math.min(totalPages, startPage + 4);
                if (startPage > 1) {
                %>
                    <a href="?page=sessions&p=1&search=<%=searchTerm%>"
                       class="relative inline-flex items-center px-4 py-2 border border-gray-300 bg-white text-sm font-medium text-gray-700 hover:bg-gray-50">
                        1
                    </a>
                    <% if (startPage > 2) { %>
                        <span class="relative inline-flex items-center px-4 py-2 border border-gray-300 bg-white text-sm font-medium text-gray-700">
                            ...
                        </span>
                    <% } %>
                <% } %>

                <% for (int i = startPage; i <= endPage; i++) { %>
                    <a href="?page=sessions&p=<%=i%>&search=<%=searchTerm%>"
                       class="relative inline-flex items-center px-4 py-2 border border-gray-300 bg-white text-sm font-medium
                              <%=i == currentPage ? "z-10 bg-blue-50 border-blue-500 text-blue-600" : "text-gray-700 hover:bg-gray-50"%>">
                        <%=i%>
                    </a>
                <% } %>

                <% if (endPage < totalPages) { %>
                    <% if (endPage < totalPages - 1) { %>
                        <span class="relative inline-flex items-center px-4 py-2 border border-gray-300 bg-white text-sm font-medium text-gray-700">
                            ...
                        </span>
                    <% } %>
                    <a href="?page=sessions&p=<%=totalPages%>&search=<%=searchTerm%>"
                       class="relative inline-flex items-center px-4 py-2 border border-gray-300 bg-white text-sm font-medium text-gray-700 hover:bg-gray-50">
                        <%=totalPages%>
                    </a>
                <% } %>

                <!-- Next page -->
                <% if (currentPage < totalPages) { %>
                    <a href="?page=sessions&p=<%=currentPage + 1%>&search=<%=searchTerm%>"
                       class="relative inline-flex items-center px-2 py-2 rounded-r-md border border-gray-300 bg-white text-sm font-medium text-gray-500 hover:bg-gray-50">
                        <span class="sr-only">Next</span>
                        <i data-lucide="chevron-right" class="h-5 w-5"></i>
                    </a>
                <% } %>
            </nav>
        </div>
    </div>
</div>