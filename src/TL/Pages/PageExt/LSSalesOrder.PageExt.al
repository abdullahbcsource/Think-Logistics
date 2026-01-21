namespace Qixas.TL.Integrtion;

using Microsoft.Sales.Document;

pageextension 66124 "LS Sales Order" extends "LSC Retail Sales Order"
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
                    SalesTransferSynMgmt: Codeunit "Sales Transfer Syn Mgmt";
                begin
                    if Rec."TL ID" <> '' then
                        Error('Document is already Syncd');
                    if Rec.TestStatusIsNotReleased() then
                        Error('Document is not released');
                    SalesTransferSynMgmt.ProcessSalesOrderFor3PL(Rec);
                end;
            }
        }
    }
}
