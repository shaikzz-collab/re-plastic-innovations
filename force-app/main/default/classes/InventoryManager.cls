public class InventoryManager {

    // Process new orders and update product stock
    public static void processOrderStock(
        List<Re_Plastic_Innovations_Order__c> orderList
    ) {

        Set<Id> productIds = new Set<Id>();

        // Collect product IDs from orders
        for (Re_Plastic_Innovations_Order__c ord : orderList) {

            if (ord.Recycled_Product__c != null) {
                productIds.add(ord.Recycled_Product__c);
            }
        }

        if (productIds.isEmpty()) {
            return;
        }

        // Retrieve product stock
        Map<Id, Re_Plastic_Innovations_Recycled_Product__c> productMap =
            new Map<Id, Re_Plastic_Innovations_Recycled_Product__c>([
                SELECT Id, Name, Stock_Level__c
                FROM Re_Plastic_Innovations_Recycled_Product__c
                WHERE Id IN :productIds
            ]);

        Map<Id, Re_Plastic_Innovations_Recycled_Product__c> productsToUpdate =
            new Map<Id, Re_Plastic_Innovations_Recycled_Product__c>();

        List<Re_Plastic_Innovations_Restock_Request__c> restockRequests =
            new List<Re_Plastic_Innovations_Restock_Request__c>();

        // Check stock for each order
        for (Re_Plastic_Innovations_Order__c ord : orderList) {

            if (ord.Recycled_Product__c == null ||
                ord.Quantity__c == null ||
                ord.Quantity__c <= 0) {
                continue;
            }

            Re_Plastic_Innovations_Recycled_Product__c product =
                productMap.get(ord.Recycled_Product__c);

            if (product == null) {
                continue;
            }

            Decimal availableStock =
                product.Stock_Level__c == null
                ? 0 : product.Stock_Level__c;

            if (availableStock >= ord.Quantity__c) {

                // Reduce stock when sufficient stock is available
                product.Stock_Level__c =
                    availableStock - ord.Quantity__c;

                productsToUpdate.put(product.Id, product);

            } else {

                // Create a restock request for the shortage
                Re_Plastic_Innovations_Restock_Request__c request =
                    new Re_Plastic_Innovations_Restock_Request__c();

                request.Recycled_Product__c = product.Id;

                request.Requested_Quantity__c =
                    ord.Quantity__c - availableStock;

                request.Status__c = 'Pending';

                restockRequests.add(request);
            }
        }

        // Update product stock
        if (!productsToUpdate.isEmpty()) {
            update productsToUpdate.values();
        }

        // Create restock requests
        if (!restockRequests.isEmpty()) {
            insert restockRequests;
        }
    }


    // Increase stock after a restock request is approved
    public static void processRestockApproval(
        List<Re_Plastic_Innovations_Restock_Request__c> restockList
    ) {

        Set<Id> productIds = new Set<Id>();

        // Collect product IDs from approved requests
        for (Re_Plastic_Innovations_Restock_Request__c request : restockList) {

            if (request.Status__c == 'Approved' &&
                request.Recycled_Product__c != null) {

                productIds.add(request.Recycled_Product__c);
            }
        }

        if (productIds.isEmpty()) {
            return;
        }

        // Retrieve products
        Map<Id, Re_Plastic_Innovations_Recycled_Product__c> productMap =
            new Map<Id, Re_Plastic_Innovations_Recycled_Product__c>([
                SELECT Id, Name, Stock_Level__c
                FROM Re_Plastic_Innovations_Recycled_Product__c
                WHERE Id IN :productIds
            ]);

        // Add approved restock quantities
        for (Re_Plastic_Innovations_Restock_Request__c request : restockList) {

            if (request.Status__c != 'Approved' ||
                request.Recycled_Product__c == null) {
                continue;
            }

            Re_Plastic_Innovations_Recycled_Product__c product =
                productMap.get(request.Recycled_Product__c);

            if (product != null) {

                Decimal currentStock =
                    product.Stock_Level__c == null
                    ? 0 : product.Stock_Level__c;

                Decimal requestedQuantity =
                    request.Requested_Quantity__c == null
                    ? 0 : request.Requested_Quantity__c;

                product.Stock_Level__c =
                    currentStock + requestedQuantity;
            }
        }

        // Save updated stock
        if (!productMap.isEmpty()) {
            update productMap.values();
        }
    }
}