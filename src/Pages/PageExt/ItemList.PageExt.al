namespace BusinessUp.TL.Integrtion;

using Microsoft.Inventory.Item;
pageextension 66107 "Item List" extends "Item List"
{
    layout
    {

    }

    actions
    {
        addafter(CopyItem_Promoted)
        {
            actionref(SyncWithWarehousePromoted; SyncWithWarehouse)
            { }
        }
        // Add changes to page actions here
        addafter(ApplyTemplate)
        {
            action(SyncWithWarehouse)
            {
                Caption = 'Sync with Warehouse';
                ToolTip = 'Sync with Warehouse';
                Image = Warehouse;
                ApplicationArea = All;
                trigger OnAction()
                var
                    Item: Record Item;
                    InventorySynMgmt: Codeunit "Inventory Syn Mgmt";
                begin
                    CurrPage.SetSelectionFilter(Item);
                    if Item.FindSet() then
                        repeat
                            InventorySynMgmt.SyncItemAndVariants(Rec)
                        until Item.Next() = 0;
                end;
            }
        }
    }
}