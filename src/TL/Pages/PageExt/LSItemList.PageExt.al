namespace Qixas.TL.Integrtion;

using Microsoft.Inventory.Item;

pageextension 66127 "LS Item List" extends "LSC Retail Item List"
{
    layout
    {

    }

    actions
    {
        addlast("F&unctions")
        {
            action(SyncWithWarehouse)
            {
                Caption = 'Sync with Warehouse';
                ToolTip = 'Sync with Warehouse';
                Image = Warehouse;
                ApplicationArea = All;
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;

                trigger OnAction()
                var
                    Item: Record Item;
                    InventorySynMgmt: Codeunit "Inventory Syn Mgmt";
                begin
                    CurrPage.SetSelectionFilter(Item);
                    if Item.FindSet() then
                        repeat
                            InventorySynMgmt.SyncItemAndVariants(Item)
                        until Item.Next() = 0;
                end;
            }
        }
    }
}
