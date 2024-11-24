<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*" %>
<%
Map<String, Object> stats = (Map<String, Object>)request.getAttribute("stats");
%>

<div class="space-y-6">
    <div class="flex justify-between items-center mb-6">
        <h1 class="text-2xl font-semibold text-gray-800">Dashboard Overview</h1>
    </div>

    <!-- Stats Cards -->
    <div class="grid grid-cols-1 md:grid-cols-3 gap-6">
        <div class="bg-white rounded-lg shadow p-6">
            <h3 class="text-lg font-medium text-gray-700">Total Users</h3>
            <p class="text-3xl font-bold text-gray-900 mt-2">${stats.total_users}</p>
        </div>
        <div class="bg-white rounded-lg shadow p-6">
            <h3 class="text-lg font-medium text-gray-700">Active Sessions</h3>
            <p class="text-3xl font-bold text-green-600 mt-2">${stats.active_sessions}</p>
        </div>
        <div class="bg-white rounded-lg shadow p-6">
            <h3 class="text-lg font-medium text-gray-700">Unique Users</h3>
            <p class="text-3xl font-bold text-blue-600 mt-2">${stats.unique_users}</p>
        </div>
    </div>

    <!-- Recent Activity -->
    <div class="bg-white rounded-lg shadow p-6">
        <h2 class="text-lg font-semibold mb-4">Recent Activity</h2>
        <div class="space-y-4">
            <!-- Add your recent activity content here -->
        </div>
    </div>
</div>