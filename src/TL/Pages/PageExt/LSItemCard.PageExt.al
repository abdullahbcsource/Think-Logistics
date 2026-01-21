namespace Qixas.TL.Integrtion;

using Microsoft.Inventory.Item;

pageextension 66126 "LS Item Card" extends "LSC Retail Item"
{
    layout
    {

    }

    actions
    {
        addlast("&Master Data")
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

        addfirst(Category_Category4)
        {
            actionref(SyncWithWarehouse_Promoted; SyncWithWarehouse)
            {
            }
        }
    }
}