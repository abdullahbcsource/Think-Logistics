namespace Qixas.TL.Integrtion;

using Microsoft.Purchases.Document;

pageextension 66121 "LS Purchase Order List" extends "LSC Retail Purch. Order Store"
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
