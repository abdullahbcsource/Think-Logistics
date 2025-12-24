namespace BusinessUp.TL.Integrtion;

using Microsoft.Purchases.Document;
using Microsoft.Sales.Document;
pageextension 66104 "Sales Order" extends "Sales Order"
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
                Image = Warehouse;
                ApplicationArea = All;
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