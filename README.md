# ♻️ Re Plastic Innovations
### Plastic Waste Management and Recycling System

Re Plastic Innovations is a Salesforce-based application designed to manage plastic waste collection, recycling centers, recycled products, inventory, and customer orders.

The project uses Salesforce CRM capabilities and Apex automation to simplify inventory management and improve the recycling workflow.

## 🚀 Key Features

- **Plastic Waste Management:** Maintain records of collected plastic waste.
- **Recycling Center Management:** Manage recycling center information.
- **Recycled Product Management:** Maintain recycled product details and inventory.
- **Order Management:** Track orders for recycled products.
- **Automated Stock Updates:** Automatically reduce product stock when orders are placed.
- **Restock Management:** Generate restock requests when available inventory is insufficient.
- **Restock Approval:** Update inventory automatically when a restock request is approved.
- **Email Notifications:** Send notifications for approved restock requests.
- **Low Stock Monitoring:** Includes a flow for low-stock management.

## 🛠️ Technologies Used

- Salesforce CRM
- Apex Programming
- Apex Triggers
- Apex Test Classes
- Salesforce Flows
- SOQL
- Custom Objects and Fields
- Salesforce Developer Console
- VS Code
- Salesforce CLI
- Git and GitHub

## 🏗️ Salesforce Data Model

The project includes five main custom objects:

| Custom Object | Purpose |
|---|---|
| Plastic Waste | Stores plastic waste records |
| Recycling Center | Manages recycling centers |
| Recycled Product | Stores recycled product and stock details |
| Order | Manages product orders |
| Restock Request | Tracks inventory restock requests |

## ⚙️ Automation and Business Logic

### 1. Order Processing
- Executes when a new order is created.
- Checks the available product stock.
- Reduces inventory when sufficient stock is available.
- Creates a pending restock request when stock is insufficient.

### 2. Restock Approval
- Detects when a restock request is approved.
- Updates the corresponding product inventory.
- Sends an email notification.

### 3. Low Stock Monitoring
- Includes a Salesforce Flow for low-stock management.

## 🧪 Testing

The project includes an Apex test class, `InventoryManagerTest`, for testing inventory-related business logic.

Test scenarios include:
- Stock reduction after an order.
- Insufficient stock handling.
- Inventory updates after restock approval.

## 📁 Project Structure

```text
force-app/
└── main/
    └── default/
        ├── classes/
        │   ├── InventoryManager.cls
        │   ├── InventoryManagerTest.cls
        │   └── EmailNotificationHelper.cls
        ├── triggers/
        │   ├── UpdateStockAfterOrde.trigger
        │   └── UpdateStockAfterRestockApproval.trigger
        ├── objects/
        └── flows/
```

## 🎯 Project Objective

The objective is to demonstrate how Salesforce can be used to manage recycling operations through CRM data management, Apex programming, automation, and inventory tracking.

## 👨‍💻 Developer

**Shaik Sameer**

B.Tech Computer Science and Engineering  
Salesforce Platform Developer I Certified

---

⭐ If you find this project interesting, feel free to explore the repository!