@IsTest
private class InventoryManagerTest {

    // Helper method to set Name when it is a writable text field
    private static void setNameIfWritable(SObject record, String value) {

        Map<String, Schema.SObjectField> fields =
            record.getSObjectType().getDescribe().fields.getMap();

        if (fields.containsKey('Name')) {
            Schema.DescribeFieldResult nameField =
                fields.get('Name').getDescribe();

            if (nameField.isCreateable() && !nameField.isAutoNumber()) {
                record.put('Name', value);
            }
        }
    }

    // Create a recycled product
    private static Re_Plastic_Innovations_Recycled_Product__c
        createProduct(Decimal stock) {

        Re_Plastic_Innovations_Recycled_Product__c product =
            new Re_Plastic_Innovations_Recycled_Product__c();

        setNameIfWritable(product, 'Test Recycled Product');

        product.Stock_Level__c = stock;

        insert product;

        return product;
    }

    // Test 1: Stock should decrease after an order
    @IsTest
    static void testOrderReducesStock() {

        Re_Plastic_Innovations_Recycled_Product__c product =
            createProduct(100);

        Re_Plastic_Innovations_Order__c orderRecord =
            new Re_Plastic_Innovations_Order__c();

        setNameIfWritable(orderRecord, 'Test Order');

        orderRecord.Recycled_Product__c = product.Id;
        orderRecord.Quantity__c = 30;

        Test.startTest();
        insert orderRecord;
        Test.stopTest();

        Re_Plastic_Innovations_Recycled_Product__c updatedProduct = [
            SELECT Stock_Level__c
            FROM Re_Plastic_Innovations_Recycled_Product__c
            WHERE Id = :product.Id
        ];

        System.assertEquals(
            70,
            updatedProduct.Stock_Level__c,
            'Stock should decrease by the ordered quantity.'
        );
    }

    // Test 2: Restock request should be created when stock is insufficient
    @IsTest
    static void testInsufficientStock() {

        Re_Plastic_Innovations_Recycled_Product__c product =
            createProduct(5);

        Re_Plastic_Innovations_Order__c orderRecord =
            new Re_Plastic_Innovations_Order__c();

        setNameIfWritable(orderRecord, 'Insufficient Stock Order');

        orderRecord.Recycled_Product__c = product.Id;
        orderRecord.Quantity__c = 12;

        Test.startTest();
        insert orderRecord;
        Test.stopTest();

        List<Re_Plastic_Innovations_Restock_Request__c> requests = [
            SELECT Requested_Quantity__c, Status__c,
                   Recycled_Product__c
            FROM Re_Plastic_Innovations_Restock_Request__c
            WHERE Recycled_Product__c = :product.Id
        ];

        System.assertEquals(1, requests.size());
        System.assertEquals(7, requests[0].Requested_Quantity__c);
        System.assertEquals('Pending', requests[0].Status__c);
    }

    // Test 3: Stock should increase after restock approval
    @IsTest
    static void testRestockApproval() {

        Re_Plastic_Innovations_Recycled_Product__c product =
            createProduct(10);

        Re_Plastic_Innovations_Restock_Request__c request =
            new Re_Plastic_Innovations_Restock_Request__c();

        request.Recycled_Product__c = product.Id;
        request.Requested_Quantity__c = 5;
        request.Status__c = 'Pending';

        insert request;

        Test.startTest();

        request.Status__c = 'Approved';
        update request;

        Test.stopTest();

        Re_Plastic_Innovations_Recycled_Product__c updatedProduct = [
            SELECT Stock_Level__c
            FROM Re_Plastic_Innovations_Recycled_Product__c
            WHERE Id = :product.Id
        ];

        System.assertEquals(
            15,
            updatedProduct.Stock_Level__c,
            'Stock should increase after restock approval.'
        );
    }
}