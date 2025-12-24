namespace BusinessUp.TL.Integrtion;

using BusinessUp.TL.Integrtion;
using Microsoft.Purchases.Document;
using Microsoft.Inventory.Transfer;
pageextension 66103 "Transfer Order List" extends "Transfer Orders"
{
    layout
    {

    }

    actions
    {
        addafter("Create Inventor&y Put-away/Pick_Promoted")
        {
            actionref(SyncWithWarehousePromoted; SyncWithWarehouse)
            { }
        }
        // Add changes to page actions here
        addafter("&Print")
        {
            action(SyncWithWarehouse)
            {
                Caption = 'Sync with Warehouse';
                ToolTip = 'Sync with Warehouse';
                Image = TransferOrder;
                ApplicationArea = All;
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