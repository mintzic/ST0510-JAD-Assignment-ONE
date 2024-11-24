<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<div id="confirmModal" class="hidden fixed inset-0 bg-black bg-opacity-30 backdrop-blur-sm flex items-center justify-center">
    <div class="bg-white rounded-lg shadow-xl p-6 w-full max-w-md mx-4">
        <div class="text-center">
            <div class="mx-auto flex items-center justify-center h-12 w-12 rounded-full bg-yellow-100">
                <i data-lucide="alert-triangle" class="h-6 w-6 text-yellow-600"></i>
            </div>
            <h3 class="mt-4 text-lg font-medium text-gray-900" id="modalTitle">Confirmation</h3>
            <p class="mt-2 text-sm text-gray-500" id="modalMessage">
                Are you sure you want to perform this action?
            </p>
            <div class="mt-4 flex flex-col gap-2">
                <button id="modalConfirmBtn"
                        class="w-full inline-flex justify-center items-center px-4 py-2 bg-red-600 text-white text-sm font-medium rounded-md hover:bg-red-700 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-red-500">
                    Confirm
                </button>
                <button id="modalCancelBtn"
                        class="w-full inline-flex justify-center items-center px-4 py-2 bg-gray-100 text-gray-700 text-sm font-medium rounded-md hover:bg-gray-200 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-gray-500">
                    Cancel
                </button>
            </div>
        </div>
    </div>
</div>