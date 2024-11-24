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

    const form = e.target;
    const formData = new FormData(form);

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
    for (const file of selectedFiles) {
        formData.append('images', file);
    }

	const url = `${pageContext.request.contextPath}` + '/services';
	console.log(url);

    try {
        const response = await fetch('.../services', {
            method: 'POST',
            body: formData,
        });

        if (response.ok) {
			console.log("Service Created");
        } else {
            const error = await response.text();
            alert('Error creating service: ' + error);
        }
    } catch (err) {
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
    
    try {
        const response = await fetch('${pageContext.request.contextPath}/services', {
            method: 'POST',
            headers: {
                'Content-Type': 'application/x-www-form-urlencoded',
            },
            body: 'action=deleteAsset&assetId=' + assetId
        });
        
        if (response.ok) {
            location.reload();
        } else {
            alert('Failed to delete image');
        }
    } catch (error) {
        console.error('Error:', error);
        alert('Error deleting image');
    }
}
<%}%>

window.confirmDeleteService = function(serviceId) {
    if (confirm('Are you sure you want to delete this service? This action cannot be undone.')) {
        window.location.href = '${pageContext.request.contextPath}/services?action=delete&id=' + serviceId + '&returnPage=services';
    }
};