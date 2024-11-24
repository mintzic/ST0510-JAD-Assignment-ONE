<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%@ page import="java.util.*"%>
<%@ page import="services.Database"%>

<script src="https://cdn.jsdelivr.net/npm/chart.js"></script>

<!-- In your home.jsp content section -->
<div class="space-y-6">
	<!-- Stats Cards -->
	<div class="grid grid-cols-1 md:grid-cols-3 gap-6">
		<div class="bg-white rounded-lg shadow p-6">
			<h3 class="text-lg font-medium text-gray-700">Total Bookings</h3>
			<p id="totalBookings" class="text-3xl font-bold text-gray-900 mt-2">-</p>
			<p class="text-sm text-gray-500 mt-1">Last week</p>
		</div>
		<div class="bg-white rounded-lg shadow p-6">
			<h3 class="text-lg font-medium text-gray-700">Total Revenue</h3>
			<p id="totalRevenue" class="text-3xl font-bold text-green-600 mt-2">-</p>
			<p class="text-sm text-gray-500 mt-1">Last week</p>
		</div>
		<div class="bg-white rounded-lg shadow p-6">
			<h3 class="text-lg font-medium text-gray-700">Active Services</h3>
			<p id="activeServices" class="text-3xl font-bold text-blue-600 mt-2">-</p>
			<p class="text-sm text-gray-500 mt-1">Currently active</p>
		</div>
	</div>

	<!-- Charts Grid -->
	<div class="grid grid-cols-1 lg:grid-cols-2 gap-6">
		<!-- Revenue & Bookings Chart -->
		<div class="bg-white rounded-lg shadow p-6">
			<h3 class="text-lg font-medium text-gray-700 mb-4">Revenue &
				Bookings Trend</h3>
			<div class="h-80">
				<canvas id="revenueBookingsChart"></canvas>
			</div>
		</div>

		<!-- Category Distribution Chart -->
		<div class="bg-white rounded-lg shadow p-6">
			<h3 class="text-lg font-medium text-gray-700 mb-4">Service
				Category Distribution</h3>
			<div class="h-80">
				<canvas id="categoryChart"></canvas>
			</div>
		</div>
	</div>
</div>

<%-- <div class="bg-white rounded-lg shadow p-6 mt-6">
	<div class="flex justify-between items-center mb-4">
		<h2 class="text-lg font-semibold">Recent Bookings</h2>
		<a href="?page=bookings"
			class="text-blue-600 hover:text-blue-800 text-sm">View All</a>
	</div>
	<div class="overflow-x-auto">
		<table class="min-w-full divide-y divide-gray-200">
			<thead class="bg-gray-50">
				<tr>
					<th
						class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Reference</th>
					<th
						class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Date</th>
					<th
						class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Customer</th>
					<th
						class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Service</th>
					<th
						class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Amount</th>
					<th
						class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Status</th>
				</tr>
			</thead>
			<tbody id="recentBookingsBody"
				class="bg-white divide-y divide-gray-200">
				<!-- Will be populated by JavaScript -->
			</tbody>
		</table>
	</div>
</div> --%>

<script>
// Define chart colors
const chartColors = {
    blue: '#0088FE',
    green: '#00C49F',
    yellow: '#FFBB28',
    orange: '#FF8042'
};

// Common chart options
const commonOptions = {
    responsive: true,
    maintainAspectRatio: false,
    plugins: {
        legend: {
            position: 'top',
        }
    }
};

let charts = {};

async function updateDashboard() {
    try {
        // Add loading state
        document.querySelectorAll('canvas').forEach(canvas => {
            canvas.style.opacity = '0.5';
        });

        // Fetch booking data
        const bookingsResponse = await fetch('${pageContext.request.contextPath}/DashboardStats?type=bookings');
        const bookingData = await bookingsResponse.json();
        console.log(bookingData);

        if (bookingData.error) {
            throw new Error(bookingData.error);
        }
        
        updateStats(bookingData);
        updateRevenueChart(bookingData);

        // Fetch category data
        const categoriesResponse = await fetch('${pageContext.request.contextPath}/DashboardStats?type=categories');
        const categoryData = await categoriesResponse.json();

        if (categoryData.error) {
            throw new Error(categoryData.error);
        }

        updateCategoryChart(categoryData);

        // Remove loading state
        document.querySelectorAll('canvas').forEach(canvas => {
            canvas.style.opacity = '1';
        });

    } catch (error) {
        console.error('Error updating dashboard:', error);
        // Show error message to user
        // You might want to add a div for error messages in your HTML
    }
}

function updateStats(data) {
    let totalBookings = 0;
    let totalRevenue = 0;
    let activeServices = 0;

    if (data && data.length > 0) {
    	totalBookings = data.reduce((sum, item) => sum + Number(item.total_bookings), 0);
        totalRevenue = data.reduce((sum, item) => sum + Number(item.revenue || 0), 0);
        activeServices = data[0].active_services;
    }

    document.getElementById('totalBookings').textContent = totalBookings;
    document.getElementById('totalRevenue').textContent = '$' + totalRevenue;
    document.getElementById('activeServices').textContent = activeServices;
}

function updateRevenueChart(data) {
    const ctx = document.getElementById('revenueBookingsChart');
    
    // Destroy existing chart if it exists
    if (charts.revenue) {
        charts.revenue.destroy();
    }

    charts.revenue = new Chart(ctx, {
        type: 'line',
        data: {
            labels: data.map(item => item.week),
            datasets: [
                {
                    label: 'Revenue ($)',
                    data: data.map(item => item.revenue),
                    borderColor: chartColors.blue,
                    yAxisID: 'y-revenue',
                },
                {
                    label: 'Bookings',
                    data: data.map(item => item.total_bookings),
                    borderColor: chartColors.green,
                    yAxisID: 'y-bookings',
                }
            ]
        },
        options: {
            ...commonOptions,
            scales: {
                'y-revenue': {
                    type: 'linear',
                    position: 'left',
                    title: {
                        display: true,
                        text: 'Revenue ($)'
                    }
                },
                'y-bookings': {
                    type: 'linear',
                    position: 'right',
                    title: {
                        display: true,
                        text: 'Number of Bookings'
                    }
                }
            }
        }
    });
}

function updateCategoryChart(data) {
    const ctx = document.getElementById('categoryChart');
    
    if (charts.category) {
        charts.category.destroy();
    }

    charts.category = new Chart(ctx, {
        type: 'pie',
        data: {
            labels: data.map(item => item.name),
            datasets: [{
                data: data.map(item => item.booking_count),
                backgroundColor: Object.values(chartColors)
            }]
        },
        options: {
            ...commonOptions,
            plugins: {
                legend: {
                    position: 'right'
                }
            }
        }
    });
}

// Initialize dashboard when page loads
document.addEventListener('DOMContentLoaded', function() {
    updateDashboard();
});
</script>