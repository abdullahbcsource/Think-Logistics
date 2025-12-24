namespace BusinessUp.TL.Integrtion;

using Microsoft.Inventory.Item;
pageextension 66106 "Item" extends "Item Card"
{
    layout
    {

    }

    actions
    {
        addafter(ApplyTemplate_Promoted)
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
                    InventorySynMgmt: Codeunit "Inventory Syn Mgmt";
                begin
                    InventorySynMgmt.SyncItemAndVariants(Rec);
                end;
            }
        }
    }
}