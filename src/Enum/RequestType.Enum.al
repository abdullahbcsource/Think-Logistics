namespace BusinessUp.TL.Integrtion;

enum 66102 "Request Type"
{
    Extensible = true;

    value(0; AccessToken)
    {
        Caption = 'Access Token';
    }
    value(1; InventoryPost)
    {
        Caption = 'Inventory Post';
    }
    value(2; SalesOrder)
    {
        Caption = 'Sales Order';
    }
    value(3; PurchaseOrder)
    {
        Caption = 'Purchase Order';
    }
    value(4; TransferOrder)
    {
        Caption = 'Transfer Order';
    }
}
