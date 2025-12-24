namespace BusinessUp.TL.Integrtion;

using Microsoft.Purchases.Document;

pageextension 66101 "Purchase Order List" extends "Purchase Order List"
{
    layout
    {

    }

    actions
    {
        addafter("Create &Whse. Receipt_Promoted")
        {
            actionref(SyncWithWarehousePromoted; SyncWithWarehouse)
            { }
        }
        // Add changes to page actions here
        addafter(AttachAsPDF)
        {
            action(SyncWithWarehouse)
            {
                Caption = 'Sync with Warehouse';
                ToolTip = 'Sync with Warehouse';
                Image = Warehouse;
                ApplicationArea = All;
                trigger OnAction()
                var
                    PurchaseSynMgmt: Codeunit "Purchase Syn Mgmt";
                begin
                    if Rec."TL ID" <> '' then
                        Error('Document is already Syncd');
                    if Rec.TestStatusIsNotReleased() then
                        Error('Document is not released');

                    PurchaseSynMgmt.ProcessPurchaseOrderFor3PL(Rec);
                end;
            }
        }
    }
}