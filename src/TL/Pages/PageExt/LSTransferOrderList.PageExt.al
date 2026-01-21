namespace Qixas.TL.Integrtion;

using Microsoft.Inventory.Transfer;

pageextension 66123 "LS Transfer Order List" extends "LSC Retail Transfer Order List"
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
                Image = TransferOrder;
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
                    if Rec.Status <> Rec.Status::Released then
                        Error('Document is not released');

                    SalesTransferSynMgmt.ProcessTransferOrderFor3PL(Rec);
                end;
            }
        }
    }
}
