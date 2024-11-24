<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%@ page import="java.util.*"%>
<%@ page import="models.CategoryModel"%>
<%@ page import="models.StatusModel"%>

<%!private Object getService(List<Map<String, Object>> alist, String key) {
		if (alist == null || alist.isEmpty()) {
			return null;
		}
		for (Map<String, Object> list : alist) {
			if (list.containsKey(key)) {
				return list.get(key);
			}
		}
		return null;
	}%>
<%
List<Map<String, Object>> services = (List<Map<String, Object>>) request.getAttribute("service");
List<Map<String, Object>> assets = (List<Map<String, Object>>) request.getAttribute("assets");
List<Map<String, Object>> categories = (List<Map<String, Object>>) request.getAttribute("categories");
List<Map<String, Object>> statuses = (List<Map<String, Object>>) request.getAttribute("statuses");
boolean isNew = services == null;

if (services == null) {
	services = new ArrayList<>();
}
if (assets == null) {
	assets = new ArrayList<>();
}
if (categories == null) {
	categories = CategoryModel.getCategoryList();
}
if (statuses == null) {
	statuses = StatusModel.getStatusList();
}
%>

<!-- Page Header -->
<div class="flex justify-between items-center mb-6">
	<h1 class="text-2xl font-semibold text-gray-900">
		<%=isNew ? "Create New Service" : "Edit Service"%>
	</h1>
	<div class="flex gap-3">
		<a
			href="${pageContext.request.contextPath}/admin/dashboard.jsp?page=services"
			class="inline-flex items-center px-4 py-2 bg-white border border-gray-300 text-gray-700 rounded-lg hover:bg-gray-50 transition-colors">
			<i data-lucide="arrow-left" class="h-4 w-4 mr-2"></i> Back
		</a>
	</div>
</div>

<!-- Form Card -->
<div class="bg-white rounded-lg shadow">
	<form id="serviceForm" method="POST" enctype="multipart/form-data">
		<input type="hidden" name="action"
			value="<%=isNew ? "create" : "update"%>">
		<%
		if (!isNew) {
		%>
		<input type="hidden" name="serviceId"
			value="<%=getService(services, "service_id")%>">
		<%
		}
		%>

		<div class="p-6 space-y-6">
			<!-- Form Grid -->
			<div class="grid grid-cols-1 md:grid-cols-2 gap-6">
				<!-- Name Field -->
				<div>
					<label class="block text-sm font-medium text-gray-700 mb-1">
						<div class="flex items-center gap-2">
							<i data-lucide="tag" class="h-4 w-4"></i> Service Name
						</div>
					</label> <input type="text" name="name"
						value="<%=isNew ? "" : getService(services, "name")%>"
						class="block w-full px-3 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-blue-500 focus:border-transparent"
						required>
				</div>

				<!-- Rate Field -->
				<div>
					<label class="block text-sm font-medium text-gray-700 mb-1">
						<div class="flex items-center gap-2">
							<i data-lucide="dollar-sign" class="h-4 w-4"></i> Rate ($/hr)
						</div>
					</label> <input type="number" name="rate"
						value="<%=isNew ? "" : getService(services, "rate")%>"
						step="0.01" min="0"
						class="block w-full px-3 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-blue-500 focus:border-transparent"
						required>
				</div>

				<!-- Category Selection -->
				<div>
					<label class="block text-sm font-medium text-gray-700 mb-1">
						<div class="flex items-center gap-2">
							<i data-lucide="folder" class="h-4 w-4"></i> Category
						</div>
					</label>
					<div class="flex gap-2">
						<select name="categorySelect" id="categorySelect"
							class="block flex-1 px-3 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-blue-500 focus:border-transparent">
							<option value="">-- Select Category --</option>
							<%
							String currentType = "";
							for (Map<String, Object> category : categories) {
								String type = (String) category.get("type");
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
								<option value="<%=category.get("name")%>"
									<%=!isNew && category.get("category_id").equals(getService(services, "category_id")) ? "selected" : ""%>>
									<%=category.get("name")%>
								</option>
								<%
								}
								%>
							</optgroup>
						</select>
						<button type="button" onclick="toggleNewCategory()"
							class="inline-flex items-center px-3 py-2 text-gray-700 bg-white border border-gray-300 rounded-lg hover:bg-gray-50 transition-colors">
							<i data-lucide="plus" class="h-4 w-4"></i>
						</button>
					</div>
					<div id="newCategoryForm" class="hidden mt-2">
						<div class="grid grid-cols-2 gap-2">
							<input type="text" name="newCategoryName"
								placeholder="Category Name"
								class="block w-full px-3 py-2 border border-gray-300 rounded-lg text-sm">
							<input type="text" name="newCategoryType"
								placeholder="Category Type"
								class="block w-full px-3 py-2 border border-gray-300 rounded-lg text-sm">
						</div>
					</div>
				</div>

				<!-- Status Selection -->
				<div>
					<label class="block text-sm font-medium text-gray-700 mb-1">
						<div class="flex items-center gap-2">
							<i data-lucide="activity" class="h-4 w-4"></i> Status
						</div>
					</label>
					<div class="flex gap-2">
						<select name="statusSelect" id="statusSelect"
							class="block flex-1 px-3 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-blue-500 focus:border-transparent">
							<option value="">-- Select Status --</option>
							<%
							for (Map<String, Object> status : statuses) {
							%>
							<option value="<%=status.get("status_name")%>"
								<%=!isNew && status.get("status_id").equals(getService(services, "status_id")) ? "selected" : ""%>>
								<%=status.get("status_name")%>
							</option>
							<%
							}
							%>
						</select>
						<button type="button" onclick="toggleNewStatus()"
							class="inline-flex items-center px-3 py-2 text-gray-700 bg-white border border-gray-300 rounded-lg hover:bg-gray-50 transition-colors">
							<i data-lucide="plus" class="h-4 w-4"></i>
						</button>
					</div>
					<div id="newStatusForm" class="hidden mt-2">
						<input type="text" name="newStatusName" placeholder="Status Name"
							class="block w-full px-3 py-2 border border-gray-300 rounded-lg text-sm">
					</div>
				</div>
			</div>

			<!-- Description Field -->
			<div>
				<label class="block text-sm font-medium text-gray-700 mb-1">
					<div class="flex items-center gap-2">
						<i data-lucide="file-text" class="h-4 w-4"></i> Description
					</div>
				</label>
				<textarea name="description" rows="4"
					class="block w-full px-3 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-blue-500 focus:border-transparent"
					required><%=isNew ? "" : getService(services, "description")%></textarea>
			</div>
		</div>

		<!-- Image Upload Section -->
		<div class="space-y-4 p-6">
			<label class="block text-sm font-medium text-gray-700">
				<div class="flex items-center gap-2">
					<i data-lucide="image" class="h-4 w-4"></i> Service Images
				</div>
			</label>

			<!-- Image Upload Area -->
			<div
				class="relative border-2 border-dashed border-gray-300 rounded-lg p-6">
				<input type="file" id="imageUpload" accept="image/*" multiple
					class="absolute inset-0 w-full h-full opacity-0 cursor-pointer"
					onchange="handleImageSelect(event)">
				<div class="text-center">
					<i data-lucide="upload-cloud"
						class="mx-auto h-12 w-12 text-gray-400"></i>
					<p class="mt-2 text-sm text-gray-600">Click or drag images to
						upload</p>
					<p class="text-xs text-gray-500">(Images will be uploaded when
						form is submitted)</p>
				</div>
			</div>

			<!-- Image Preview Grid -->
			<div id="imagePreviewGrid"
				class="grid grid-cols-2 md:grid-cols-3 lg:grid-cols-4 gap-4">
				<!-- Image previews will be inserted here -->
			</div>
		</div>

		<!-- Form Actions -->
		<div
			class="px-6 py-4 bg-gray-50 border-t rounded-b-lg flex items-center justify-end gap-3">
			<%
			if (!isNew) {
			%>
			<button type="button"
				onclick="confirmDeleteService(<%=getService(services, "service_id")%>)"
				class="inline-flex items-center px-3 py-2 border border-transparent rounded-md text-sm font-medium text-white bg-red-600 hover:bg-red-700">
				<i data-lucide="trash-2" class="h-4 w-4 mr-2"></i> Delete
			</button>
			<%
			}
			%>
			<a
				href="${pageContext.request.contextPath}/admin/dashboard.jsp?page=services"
				class="inline-flex items-center px-4 py-2 text-gray-700 bg-white border border-gray-300 rounded-lg hover:bg-gray-50 transition-colors">
				<i data-lucide="x" class="h-4 w-4 mr-2"></i> Cancel
			</a>
			<button type="submit"
				class="inline-flex items-center px-4 py-2 bg-blue-600 text-white rounded-lg hover:bg-blue-700 transition-colors">
				<i data-lucide="check" class="h-4 w-4 mr-2"></i>
				<%=isNew ? "Create" : "Update"%>
				Service
			</button>
		</div>
	</form>
</div>

<%
if (!isNew) {
%>
<!-- Images Card -->
<div class="bg-white rounded-lg shadow mt-6">
	<div class="p-6">
		<div class="grid grid-cols-2 md:grid-cols-3 lg:grid-cols-4 gap-4">
			<%
			if (assets != null && !assets.isEmpty()) {
				for (Map<String, Object> asset : assets) {
			%>
			<div class="relative group">
				<img src="<%=asset.get("asset_url")%>" alt="Service image"
					class="w-full h-32 object-cover rounded-lg">
				<button type="button"
					onclick="deleteAsset(<%=asset.get("asset_id")%>)"
					class="absolute top-2 right-2 p-1.5 bg-white rounded-full shadow opacity-0 group-hover:opacity-100 transition-opacity">
					<i data-lucide="trash-2" class="h-4 w-4 text-red-600"></i>
				</button>
			</div>
			<%
			}
			} else {
			%>
			<div
				class="col-span-full flex items-center justify-center h-32 bg-gray-50 rounded-lg">
				<div class="text-center">
					<i data-lucide="image" class="h-8 w-8 text-gray-400 mx-auto mb-2"></i>
					<p class="text-gray-500">No images uploaded yet</p>
				</div>
			</div>
			<%
			}
			%>
		</div>
	</div>
</div>
<%
}
%>

<!-- Loading Overlay -->
<div id="loadingOverlay" class="fixed inset-0 bg-black bg-opacity-50 hidden flex items-center justify-center z-50">
    <div class="bg-white rounded-lg p-8 flex flex-col items-center">
        <div class="relative w-20 h-20 mb-4">
            <!-- Spinner animation -->
            <div class="animate-spin rounded-full h-20 w-20 border-t-2 border-b-2 border-blue-500"></div>
            <!-- Center dot -->
            <div class="absolute top-1/2 left-1/2 transform -translate-x-1/2 -translate-y-1/2 w-2 h-2 bg-blue-500 rounded-full"></div>
        </div>
        <p class="text-gray-700 text-lg font-medium">Processing...</p>
        <p class="text-gray-500 text-sm mt-1" id="loadingMessage">Please wait while we save your changes</p>
    </div>
</div>

<script>
// Service Form script
let selectedImages = [];
let uploadErrors = [];

function handleImageSelect(event) {
    const files = Array.from(event.target.files);
    
    // Clear previous previews if any
    if (files.length > 0) {
        selectedImages = [];
        document.getElementById('imagePreviewGrid').innerHTML = '';
        uploadErrors = [];
    }
    
    // Process each file
    files.forEach(file => {
        if (file.type.startsWith('image/')) {
            // Validate file size (max 10MB)
            if (file.size > 10 * 1024 * 1024) {
                showError(`File ${file.name} is too large. Maximum size is 10MB.`);
                return;
            }

            const reader = new FileReader();
            reader.onload = function(e) {
                selectedImages.push({
                    file: file,
                    preview: e.target.result,
                    status: 'pending' // pending, uploading, complete, error
                });
                refreshPreviewGrid();
            };
            
            reader.onerror = function(error) {
                console.error('Error reading file:', error);
                showError(`Error reading file ${file.name}`);
            };
            
            reader.readAsDataURL(file);
        } else {
            showError(`File ${file.name} is not an image`);
        }
    });
}

function addImagePreview(imageUrl, index) {
    console.log('Adding preview for index:', index); // Debug log
    const previewGrid = document.getElementById('imagePreviewGrid');
    
    if (!previewGrid) {
        console.error('Preview grid element not found!'); // Debug log
        return;
    }
    
    const previewDiv = document.createElement('div');
    previewDiv.className = 'relative group';
    
    // Create image element separately for debugging
    const imageElement = document.createElement('img');
    imageElement.src = imageUrl;
    imageElement.alt = "Preview";
    imageElement.className = "w-full h-32 object-cover rounded-lg";
    
    // Create delete button
    const deleteButton = document.createElement('button');
    deleteButton.type = "button";
    deleteButton.className = "absolute top-2 right-2 p-1.5 bg-white rounded-full shadow-lg opacity-0 group-hover:opacity-100 transition-opacity";
    deleteButton.onclick = () => removeImage(index);
    deleteButton.innerHTML = '<i data-lucide="x" class="h-4 w-4 text-red-600"></i>';
    
    // Append elements
    previewDiv.appendChild(imageElement);
    previewDiv.appendChild(deleteButton);
    previewGrid.appendChild(previewDiv);
    
    // Initialize Lucide icons
    lucide.createIcons();
    
    console.log('Preview added to grid'); // Debug log
}

function removeImage(index) {
    selectedImages.splice(index, 1);
    refreshPreviewGrid();
}

function refreshPreviewGrid() {
    const previewGrid = document.getElementById('imagePreviewGrid');
    if (!previewGrid) return;
    
    previewGrid.innerHTML = '';
    selectedImages.forEach((image, index) => {
        const previewDiv = document.createElement('div');
        previewDiv.className = 'relative group';
        
        // Image preview
        const img = document.createElement('img');
        img.src = image.preview;
        img.alt = "Preview";
        img.className = "w-full h-32 object-cover rounded-lg " + 
                       (image.status === 'uploading' ? 'opacity-50' : '');
        
        // Status indicator
        const statusDiv = document.createElement('div');
        statusDiv.className = "absolute top-2 left-2";
        
        switch(image.status) {
            case 'uploading':
                statusDiv.innerHTML = '<span class="px-2 py-1 bg-blue-100 text-blue-800 rounded-full text-xs">Uploading...</span>';
                break;
            case 'complete':
                statusDiv.innerHTML = '<span class="px-2 py-1 bg-green-100 text-green-800 rounded-full text-xs">Complete</span>';
                break;
            case 'error':
                statusDiv.innerHTML = '<span class="px-2 py-1 bg-red-100 text-red-800 rounded-full text-xs">Error</span>';
                break;
        }
        
        // Delete button
        if (image.status !== 'uploading') {
            const deleteBtn = document.createElement('button');
            deleteBtn.type = "button";
            deleteBtn.className = "absolute top-2 right-2 p-1.5 bg-white rounded-full shadow opacity-0 group-hover:opacity-100 transition-opacity";
            deleteBtn.innerHTML = '<i data-lucide="x" class="h-4 w-4 text-red-600"></i>';
            deleteBtn.onclick = () => removeImage(index);
            previewDiv.appendChild(deleteBtn);
        }
        
        previewDiv.appendChild(img);
        previewDiv.appendChild(statusDiv);
        previewGrid.appendChild(previewDiv);
    });
    
    // Reinitialize Lucide icons
    lucide.createIcons();
}

function showError(message) {
    // You can implement your preferred error display method here
    console.error(message);
    alert(message); // Basic implementation - you might want to use a toast or modal
}

function toggleNewCategory() {
    const form = document.getElementById('newCategoryForm');
    const select = document.getElementById('categorySelect');
    form.classList.toggle('hidden');
    select.disabled = !form.classList.contains('hidden');
    
    if (!form.classList.contains('hidden')) {
        select.value = '';
    }
}

function toggleNewStatus() {
    const form = document.getElementById('newStatusForm');
    const select = document.getElementById('statusSelect');
    form.classList.toggle('hidden');
    select.disabled = !form.classList.contains('hidden');
    
    if (!form.classList.contains('hidden')) {
        select.value = '';
    }
}

// Form validation and submission
document.getElementById('serviceForm').addEventListener('submit', async function (e) {
    e.preventDefault();
    
 // Show loading overlay
    const loadingOverlay = document.getElementById('loadingOverlay');
    const loadingMessage = document.getElementById('loadingMessage');
    loadingOverlay.classList.remove('hidden');

    const form = e.target;
    const formData = new FormData(form);

	<%if (!isNew) {%>
		formData.append('id', <%=getService(services, "service_id")%>);
	<%}%>
	
	formData.append('action', "<%=isNew ? "create" : "update"%>");

    // Include dynamically added fields
    if (document.getElementById('categorySelect').disabled) {
        formData.append('newCategoryName', document.getElementsByName('newCategoryName')[0].value);
        formData.append('newCategoryType', document.getElementsByName('newCategoryType')[0].value);
    }

    if (document.getElementById('statusSelect').disabled) {
        formData.append('newStatusName', document.getElementsByName('newStatusName')[0].value);
    }

	const imageInput = document.getElementById('imageUpload');
	const selectedFiles = imageInput.files;
	
	if (selectedFiles.length > 0) {
        loadingMessage.textContent = `Uploading ${selectedFiles.length} image${selectedFiles.length > 1 ? 's' : ''}...`;
    }
	
    for (const file of selectedFiles) {
        formData.append('images', file);
    }

	const url = `${pageContext.request.contextPath}` + '/services';
	console.log(url);
	console.log("<%=isNew ? "create" : "update"%>")

    try {
        const response = await fetch(`${pageContext.request.contextPath}/services`, {
            method: 'POST',
            body: formData,
        });

        if (response.ok) {
        	loadingMessage.textContent = 'Redirecting...';
        	const data = await response.json();
            if (data.success) {
                window.location.href = data.redirect;
            } else {
            	loadingOverlay.classList.add('hidden');
                alert(data.error || 'Error creating service');
            }
        } else {
        	loadingOverlay.classList.add('hidden');
            const error = await response.text();
            alert('Error creating service: ' + error);
        }
    } catch (err) {
    	loadingOverlay.classList.add('hidden');
        console.error('Error:', err);
        alert('Error submitting form.');
    }
});

// Clean up object URLs when leaving the page
window.addEventListener('beforeunload', function() {
    selectedImages.forEach(image => {
        URL.revokeObjectURL(image.preview);
    });
});

// Initialize Lucide icons
document.addEventListener('DOMContentLoaded', function() {
    lucide.createIcons();
});

<%if (!isNew) {%>
// Existing image management functions for edit mode
async function deleteAsset(assetId) {
    if (!confirm('Are you sure you want to delete this image?')) return;
    
	 // Show loading overlay
    const loadingOverlay = document.getElementById('loadingOverlay');
    const loadingMessage = document.getElementById('loadingMessage');
    loadingOverlay.classList.remove('hidden');

	loadingMessage.textContent = `Deleting image...`;

    try {
        const response = await fetch(`${pageContext.request.contextPath}/services`, {
            method: 'POST',
            headers: {
                'Content-Type': 'application/x-www-form-urlencoded',
            },
            body: 'action=deleteAsset&assetId=' + assetId
        });
        
        if (response.ok) {
			loadingMessage.textContent = 'Redirecting...';
            const data = await response.json();
            if (data.success) {
                window.location.href = data.redirect;
            } else {
            	loadingOverlay.classList.add('hidden');
                alert(data.error || 'Error deleting image');
            }
		} else {
        	loadingOverlay.classList.add('hidden');
            const error = await response.text();
            alert('Error Deleting Image: ' + error);
        }
    } catch (error) {
		loadingOverlay.classList.add('hidden');
        console.error('Error:', error);
        alert('Error Deleting Image');
    }
}
<%}%>

window.confirmDeleteService = function(serviceId) {
    if (confirm('Are you sure you want to delete this service? This action cannot be undone.')) {
        window.location.href = '${pageContext.request.contextPath}/services?action=delete&id=' + serviceId + '&returnPage=services';
    }
};
</script>