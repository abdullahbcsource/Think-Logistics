namespace Qixas.TL.Integrtion;

enum 66102 "Request Type"
{
    Extensible = true;

    value(0; AccessToken)
    {
        Caption = 'Access Token';
    }
    value(1; "Item Post")
    {
        Caption = 'Item Post';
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
    value(5; InBoundSalesOrder)
    {
        Caption = 'Inbound Sales Orders';
    }
    value(6; InBoundPurchaseOrder)
    {
        Caption = 'Inbound Purchase Orders';
    }
    value(7; InBoundInventoryAdjustment)
    {
        Caption = 'Inbound Inventory Adjustments';
    }
    value(8; InBoundStock)
    {
        Caption = 'Inbound Stock';
    }
}
