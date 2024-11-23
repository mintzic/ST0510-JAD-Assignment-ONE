<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
String message = (String) request.getAttribute("message");
String error = (String) request.getAttribute("error");
if (message != null || error != null) {
%>
<div class="mb-4">
    <% if (message != null) { %>
        <div class="bg-green-100 border-l-4 border-green-500 p-4">
            <div class="flex">
                <div class="flex-shrink-0">
                    <i data-lucide="check-circle" class="h-5 w-5 text-green-500"></i>
                </div>
                <div class="ml-3">
                    <p class="text-sm text-green-700"><%=message%></p>
                </div>
            </div>
        </div>
    <% } %>
    <% if (error != null) { %>
        <div class="bg-red-100 border-l-4 border-red-500 p-4">
            <div class="flex">
                <div class="flex-shrink-0">
                    <i data-lucide="alert-circle" class="h-5 w-5 text-red-500"></i>
                </div>
                <div class="ml-3">
                    <p class="text-sm text-red-700"><%=error%></p>
                </div>
            </div>
        </div>
    <% } %>
</div>
<% } %>