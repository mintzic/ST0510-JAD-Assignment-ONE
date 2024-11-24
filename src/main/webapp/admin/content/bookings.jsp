<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%@ page import="java.util.*"%>
<%@ page import="models.BookingModel"%>
<%@ page import="java.time.format.DateTimeFormatter"%>
<%@ page import="java.time.LocalDateTime"%>

<%!private String getStatusBadgeClasses(String status) {
		String statusLower = status.toLowerCase();
		switch (statusLower) {
			case "completed" :
				return "bg-green-100 text-green-800";
			case "cancelled" :
				return "bg-red-100 text-red-800";
			case "confirmed" :
				return "bg-blue-100 text-blue-800";
			case "in progress" :
				return "bg-yellow-100 text-yellow-800";
			default :
				return "bg-gray-100 text-gray-800";
		}
	}

	private String formatDateTime(Object dateTime) {
		if (dateTime == null)
			return "";

		if (dateTime instanceof LocalDateTime) {
			LocalDateTime localDateTime = (LocalDateTime) dateTime;
			return localDateTime.format(DateTimeFormatter.ofPattern("MMM dd, yyyy hh:mm a"));
		}
		return dateTime.toString();
	}%>

<%
// Initialize parameters
int currentPage = 1;
int pageSize = 9;
String statusFilter = request.getParameter("status") != null ? request.getParameter("status") : "all";
String searchTerm = request.getParameter("search") != null ? request.getParameter("search").trim() : "";

try {
	if (request.getParameter("p") != null) {
		currentPage = Integer.parseInt(request.getParameter("p"));
	}

	// Get total count for pagination
	int totalRecords = BookingModel.getTotalBookingsCount(statusFilter, searchTerm);
	int totalPages = (int) Math.ceil(totalRecords * 1.0 / pageSize);

	// Get paginated bookings
	List<Map<String, Object>> bookings = BookingModel.getPaginatedBookings(currentPage, pageSize, statusFilter,
	searchTerm);
%>

<!-- Filter and Search Section -->
<div class="bg-white p-4 rounded-lg shadow mb-6">
	<form method="GET" action="" class="space-y-4">
		<input type="hidden" name="page" value="bookings">
		<div class="flex flex-col md:flex-row gap-4">
			<div class="flex-1 relative">
				<span
					class="absolute inset-y-0 left-0 pl-3 flex items-center pointer-events-none">
					<i data-lucide="search" class="h-5 w-5 text-gray-400"></i>
				</span> <input type="text" name="search" value="<%=searchTerm%>"
					class="block w-full pl-10 pr-12 py-2 rounded-lg border border-gray-300 focus:outline-none focus:ring-2 focus:ring-blue-500 focus:border-transparent"
					placeholder="Search bookings...">
			</div>
			<select name="status"
				class="rounded-lg border border-gray-300 focus:outline-none focus:ring-2 focus:ring-blue-500 focus:border-transparent">
				<option value="all"
					<%=statusFilter.equals("all") ? "selected" : ""%>>All
					Status</option>
				<option value="confirmed"
					<%=statusFilter.equals("confirmed") ? "selected" : ""%>>Confirmed</option>
				<option value="in progress"
					<%=statusFilter.equals("in progress") ? "selected" : ""%>>In
					Progress</option>
				<option value="completed"
					<%=statusFilter.equals("completed") ? "selected" : ""%>>Completed</option>
				<option value="cancelled"
					<%=statusFilter.equals("cancelled") ? "selected" : ""%>>Cancelled</option>
			</select>
			<button type="submit"
				class="whitespace-nowrap bg-blue-600 text-white px-6 py-2 rounded-lg hover:bg-blue-700 transition-colors flex items-center gap-2">
				<i data-lucide="filter" class="h-4 w-4"></i> Apply Filters
			</button>
		</div>
	</form>
</div>

<!-- Bookings Grid -->
<div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
	<%
	if (bookings.isEmpty()) {
	%>
	<div class="col-span-full">
		<div class="bg-white rounded-lg shadow p-6 text-center text-gray-500">
			No bookings found
			<%
		if (!searchTerm.isEmpty() || !statusFilter.equals("all")) {
		%>
			with the current filters
			<%
		}
		%>
		</div>
	</div>
	<%
	} else {
	for (Map<String, Object> booking : bookings) {
		String statusName = (String) booking.get("status_name");
		boolean isActive = !BookingModel.isCompletedBooking(statusName);
	%>
	<div class="bg-white rounded-lg shadow-lg overflow-hidden">
		<!-- Booking Header -->
		<div class="p-4 border-b">
			<div class="flex justify-between items-start mb-2">
				<div>
					<h3 class="text-lg font-semibold text-gray-900"><%=booking.get("service_name")%></h3>
					<p class="text-sm text-gray-600">
						Ref:
						<%=booking.get("booking_reference")%></p>
				</div>
				<span
					class="inline-flex px-2.5 py-0.5 rounded-full text-xs font-medium <%=getStatusBadgeClasses(statusName)%>">
					<%=statusName%>
				</span>
			</div>
		</div>

		<!-- Booking Details -->
		<div class="p-4 space-y-3">
			<!-- Service Date -->
			<div class="flex items-center text-sm text-gray-600">
				<i data-lucide="calendar" class="h-4 w-4 mr-2"></i>
				<%=formatDateTime(booking.get("service_date"))%>
			</div>

			<!-- Duration -->
			<div class="flex items-center text-sm text-gray-600">
				<i data-lucide="clock" class="h-4 w-4 mr-2"></i>
				<%=booking.get("hours")%>
				hours
			</div>

			<!-- Total Price -->
			<div class="flex items-center text-sm text-gray-600">
				<i data-lucide="dollar-sign" class="h-4 w-4 mr-2"></i> $<%=String.format("%.2f", booking.get("total_price"))%>
			</div>

			<!-- Plan Type -->
			<div class="flex items-center text-sm text-gray-600">
				<i data-lucide="package" class="h-4 w-4 mr-2"></i>
				<%=booking.get("plan_name")%>
			</div>

			<%
			if (booking.get("special_requests") != null && !booking.get("special_requests").toString().isEmpty()) {
			%>
			<div class="mt-2 p-2 bg-gray-50 rounded-md">
				<p class="text-sm text-gray-600">
					<span class="font-medium">Special Requests:</span>
					<%=booking.get("special_requests")%>
				</p>
			</div>
			<%
			}
			%>
		</div>

		<!-- Actions -->
		<div class="p-4 bg-gray-50 border-t">
			<div class="flex justify-end gap-2">
				<%
				if (isActive) {
				%>
				<button onclick="rescheduleBooking(<%=booking.get("booking_id")%>)"
					class="inline-flex items-center px-3 py-1.5 border border-gray-300 text-sm font-medium rounded-md text-gray-700 bg-white hover:bg-gray-50">
					<i data-lucide="calendar-range" class="h-4 w-4 mr-1.5"></i>
					Reschedule
				</button>
				<button
					onclick="confirmCancelBooking(<%=booking.get("booking_id")%>)"
					class="inline-flex items-center px-3 py-1.5 border border-transparent text-sm font-medium rounded-md text-white bg-red-600 hover:bg-red-700">
					<i data-lucide="x" class="h-4 w-4 mr-1.5"></i> Cancel
				</button>
				<%
				}
				%>
				<button onclick="viewBookingDetails(<%=booking.get("booking_id")%>)"
					class="inline-flex items-center px-3 py-1.5 border border-transparent text-sm font-medium rounded-md text-white bg-blue-600 hover:bg-blue-700">
					<i data-lucide="eye" class="h-4 w-4 mr-1.5"></i> View
				</button>
			</div>
		</div>
	</div>
	<%
	}
	}
	%>
</div>
<% if (totalPages > 1) { %>
    <div class="mt-6">
        <div class="border-t border-gray-200 px-4 py-3 flex items-center justify-between">
            <!-- Mobile pagination -->
            <div class="flex-1 flex justify-between sm:hidden">
                <% if (currentPage > 1) { %>
                    <a href="?page=bookings&p=<%=currentPage - 1%>&status=<%=statusFilter%>&search=<%=searchTerm%>"
                       class="relative inline-flex items-center px-4 py-2 border border-gray-300 text-sm font-medium rounded-md text-gray-700 bg-white hover:bg-gray-50">
                        <i data-lucide="chevron-left" class="h-4 w-4 mr-2"></i> Previous
                    </a>
                <% } %>
                <% if (currentPage < totalPages) { %>
                    <a href="?page=bookings&p=<%=currentPage + 1%>&status=<%=statusFilter%>&search=<%=searchTerm%>"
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
                            <a href="?page=bookings&p=<%=currentPage - 1%>&status=<%=statusFilter%>&search=<%=searchTerm%>"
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
                            <a href="?page=bookings&p=1&status=<%=statusFilter%>&search=<%=searchTerm%>"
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
                            <a href="?page=bookings&p=<%=i%>&status=<%=statusFilter%>&search=<%=searchTerm%>"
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
                            <a href="?page=bookings&p=<%=totalPages%>&status=<%=statusFilter%>&search=<%=searchTerm%>"
                               class="relative inline-flex items-center px-4 py-2 border border-gray-300 bg-white text-sm font-medium text-gray-700 hover:bg-gray-50">
                                <%=totalPages%>
                            </a>
                        <% } %>

                        <!-- Next page -->
                        <% if (currentPage < totalPages) { %>
                            <a href="?page=bookings&p=<%=currentPage + 1%>&status=<%=statusFilter%>&search=<%=searchTerm%>"
                               class="relative inline-flex items-center px-2 py-2 rounded-r-md border border-gray-300 bg-white text-sm font-medium text-gray-500 hover:bg-gray-50">
                                <span class="sr-only">Next</span>
                                <i data-lucide="chevron-right" class="h-5 w-5"></i>
                            </a>
                        <% } %>
                    </nav>
                </div>
            </div>
        </div>
    </div>
<% } %>

<!-- Reschedule Modal -->
<div id="rescheduleModal"
	class="hidden fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50">
	<div class="bg-white rounded-lg p-6 w-full max-w-md mx-4">
		<h3 class="text-lg font-medium text-gray-900 mb-4">Reschedule
			Booking</h3>
		<form id="rescheduleForm" class="space-y-4">
			<input type="hidden" name="bookingId" id="rescheduleBookingId">

			<div>
				<label class="block text-sm font-medium text-gray-700">New
					Date</label> <input type="date" name="newDate" id="newDate" required
					class="mt-1 block w-full rounded-md border border-gray-300 shadow-sm focus:border-blue-500 focus:ring-blue-500">
			</div>

			<div>
				<label class="block text-sm font-medium text-gray-700">New
					Time</label> <input type="time" name="newTime" id="newTime" required
					class="mt-1 block w-full rounded-md border border-gray-300 shadow-sm focus:border-blue-500 focus:ring-blue-500">
			</div>

			<div class="mt-5 flex justify-end gap-2">
				<button type="submit"
					class="inline-flex justify-center items-center px-4 py-2 bg-blue-600 text-white text-sm font-medium rounded-md hover:bg-blue-700 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-blue-500">
					Confirm</button>
				<button type="button" onclick="closeRescheduleModal()"
					class="inline-flex justify-center items-center px-4 py-2 bg-gray-100 text-gray-700 text-sm font-medium rounded-md hover:bg-gray-200 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-gray-500">
					Cancel</button>
			</div>
		</form>
	</div>
</div>

<!-- Confirmation Modal -->
<jsp:include page="../components/confirmModal.jsp" />

<script>
document.addEventListener('DOMContentLoaded', function() {
    // Initialize Lucide icons
    lucide.createIcons();
    
    // Modal elements
    const modalConfirmBtn = document.getElementById('modalConfirmBtn');
    const modalCancelBtn = document.getElementById('modalCancelBtn');
    const rescheduleModal = document.getElementById('rescheduleModal');
    
    // Initialize date picker minimum date
    const dateInput = document.getElementById('newDate');
    if (dateInput) {
        const tomorrow = new Date();
        tomorrow.setDate(tomorrow.getDate() + 1);
        dateInput.min = tomorrow.toISOString().split('T')[0];
    }
    
    // Modal functions
    window.showModal = function(title, message, confirmCallback) {
        modalTitle.textContent = title;
        modalMessage.textContent = message;
        modal.classList.remove('hidden');
        
        modalConfirmBtn.onclick = () => {
            confirmCallback();
            modal.classList.add('hidden');
        };
        
        modalCancelBtn.onclick = () => modal.classList.add('hidden');
    };

    // Handle clicking outside modals to close them
    window.onclick = function(event) {
        if (event.target === modal) {
            modal.classList.add('hidden');
        }
        if (event.target === rescheduleModal) {
            rescheduleModal.classList.add('hidden');
        }
    }

    // Handle reschedule form submission
    const rescheduleForm = document.getElementById('rescheduleForm');
    if (rescheduleForm) {
        rescheduleForm.onsubmit = async function(e) {
            e.preventDefault();
            const bookingId = document.getElementById('rescheduleBookingId').value;
            const newDate = document.getElementById('newDate').value;
            const newTime = document.getElementById('newTime').value;
            
            try {
                const response = await fetch('${pageContext.request.contextPath}/bookings', {
                    method: 'POST',
                    headers: {
                        'Content-Type': 'application/x-www-form-urlencoded',
                    },
                    body: `action=reschedule&bookingId=${bookingId}&newDate=${newDate}&newTime=${newTime}`
                });
                
                if (response.ok) {
                    window.location.reload();
                } else {
                    alert('Failed to reschedule booking. Please try again.');
                }
            } catch (error) {
                console.error('Error:', error);
                alert('An error occurred while rescheduling the booking.');
            }
        };
    }
});

// Booking management functions
function confirmCancelBooking(bookingId) {
    showModal(
        'Cancel Booking',
        'Are you sure you want to cancel this booking? This action cannot be undone.',
        async () => {
            try {
                const response = await fetch('${pageContext.request.contextPath}/bookings', {
                    method: 'POST',
                    headers: {
                        'Content-Type': 'application/x-www-form-urlencoded',
                    },
                    body: `action=cancel&bookingId=${bookingId}`
                });
                
                if (response.ok) {
                    window.location.reload();
                } else {
                    alert('Failed to cancel booking. Please try again.');
                }
            } catch (error) {
                console.error('Error:', error);
                alert('An error occurred while cancelling the booking.');
            }
        }
    );
}

function rescheduleBooking(bookingId) {
    document.getElementById('rescheduleBookingId').value = bookingId;
    rescheduleModal.classList.remove('hidden');
}

function closeRescheduleModal() {
    rescheduleModal.classList.add('hidden');
}

function viewBookingDetails(bookingId) {
    // You can implement a modal or redirect to a detailed view
    window.location.href = `${pageContext.request.contextPath}/admin/dashboard.jsp?page=bookingDetail&id=${bookingId}`;
}

function exportBookings() {
    const statusFilter = '<%=statusFilter%>';
    const searchTerm = '<%=searchTerm%>';
    window.location.href = `${pageContext.request.contextPath}/bookings?action=export&status=${statusFilter}&search=${searchTerm}`;
}
</script>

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
				Error loading bookings:
				<%=e.getMessage()%>
			</p>
		</div>
	</div>
</div>
<%
}
%>