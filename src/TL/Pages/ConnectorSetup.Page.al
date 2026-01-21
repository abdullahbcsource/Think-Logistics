
namespace Qixas.TL.Integrtion;

using Qixas.TL.Integrtion;
using Microsoft.Purchases.Document;
using Microsoft.Inventory.Transfer;
using Microsoft.Sales.Document;
using Microsoft.Inventory.Item;
using Qixas.TL.Integrtion.Inbound;
page 66100 "Connector Setup"
{
    ApplicationArea = All;
    Caption = 'TL Connector Setup';
    PageType = Card;
    SourceTable = "Connector Setup";
    UsageCategory = Administration;
    InsertAllowed = false;
    ModifyAllowed = true;
    DeleteAllowed = false;

    layout
    {
        area(content)
        {
            group(General)
            {
                Caption = 'Think Logistics';

                field("Login"; Rec."Login")
                {
                    ToolTip = 'Specifies the Login.';
                }
                field("Password"; Rec."Password")
                {
                    ToolTip = 'Specifies the value of the Password.';
                    ExtendedDatatype = Masked;
                }
                field("Base URL"; Rec."Base URL")
                {
                    ToolTip = 'Specifies the value of Base URL, used to fetch the data from Think Logistics.';
                }
                field("Store Code"; Rec."Store Code")
                {
                    ToolTip = 'Specifies the value of Store Code';
                }
                field("BC Location Code"; Rec."BC Location Code")
                {
                    ToolTip = 'Specifies the value of BC Location Code';
                }

            }
            group("Access Token")
            {
                field("Access Token URL"; Rec."Access Token URL")
                {
                    ToolTip = 'Specifies the value of the Access Token URL field.';
                }
                field("Access Token Value"; Rec."Access Token")
                {
                    ToolTip = 'Specifies the value of the Access Token field.';
                    Editable = false;
                }
                field("Access Token Created On"; Rec."Access Token Created On")
                {
                    ToolTip = 'Specifies the value of the Access Token Created On field.';
                    Editable = false;
                }
                field("Access Token Expires On"; Rec."Access Token Expires On")
                {
                    ToolTip = 'Specifies the value of the Access Token Expires On field.';
                    Editable = false;
                }
            }
            group("Inventory")
            {
                field("Inventory URL"; Rec."Inventory Endpoint")
                {
                    ToolTip = 'Specifies the value of the Inventory URl';
                }
                group("Inventory Posting")
                {
                    field("Inventory Adjustment Template"; Rec."Inventory Adjustment Template")
                    {
                        ToolTip = 'Specifies the value of the Inventory Adjustment Template field.';
                    }
                    field("Inventory Adjustment Batch"; Rec."Inventory Adjustment Batch")
                    {
                        ToolTip = 'Specifies the value of the Inventory Adjustment Batch field.';
                    }
                    field("Enable Inventory Posting"; Rec."Enabled Automatic Posting")
                    {
                        ToolTip = 'Specifies whether to Enable Inventory Posting.';
                        Description = 'If enabled, the system will automatically post inventory adjustments based on the received data from Think Logistics.';
                    }

                }
            }
            group("Sale/Transfer")
            {
                field("Sales/Transfer"; Rec."Sales/Transfer Endpoint")
                {
                    ToolTip = 'Specifies the value of the Sales/Transfe Order';
                }
            }
            group(Purchase)
            {
                field("Purchase URL"; Rec."Purchase Endpoint")
                {
                    ToolTip = 'Specifies the value of the Sales/Transfe Order';
                }
                field("Warehouse Code"; Rec."Warehouse Code")
                {
                    ToolTip = 'Specifies the value of the Warehouse Code';
                }
            }


        }
    }
    actions
    {
        area(Promoted)
        {
            actionref(TestTokenPromoted; "Test Token")
            { }
            actionref(OpenLogsPromoted; "Open Logs")
            { }
            actionref(ConnectorInboundLogsPromoted; "Show Inbound Logs")
            { }
            actionref(SyncItemsPromoted; SyncItems)
            { }
            actionref(SyncSalesPromoted; SyncSales)
            { }
            actionref(SyncTransferPayloadPromoted; SyncTransferPayload)
            { }
            actionref(SyncPurchasePayloadPromoted; SyncPurchasePayload)
            { }

        }

        area(Processing)
        {
            action("Test Token")
            {
                Caption = 'Test Token';
                ApplicationArea = All;
                Image = ImportCodes;
                ToolTip = 'Check connection with Think Logistics & Update the Access Token if connection is successful';

                trigger OnAction()
                var
                    ConnectorMgmt: Codeunit "Connector Mgmt";
                begin
                    ConnectorMgmt.GetAccessToken(Rec);
                end;
            }
            action(SyncItems)
            {
                Caption = 'Sync Items';
                ApplicationArea = All;
                Image = ImportCodes;
                ToolTip = 'Sync  All Items with Think Logistics';
                Visible = false;

                trigger OnAction()
                var
                    Item: Record Item;
                    InventorySynMgmt: Codeunit "Inventory Syn Mgmt";
                begin
                    Item.SetRange("Synced with Warehouse", false);
                    if Item.FindSet() then
                        repeat
                            InventorySynMgmt.SyncItemAndVariants(Item);
                        until Item.Next() = 0;

                end;
            }
            action(SyncSales)
            {
                Caption = 'Sync Sales';
                ApplicationArea = All;
                Visible = false;
                Image = ImportCodes;
                ToolTip = 'Sync All Sales Orders with Think Logistics';

                trigger OnAction()
                var
                    SalesHeader: Record "Sales Header";
                    SalesTransferSynMgmt: Codeunit "Sales Transfer Syn Mgmt";
                begin
                    SalesHeader.SetRange("Synced with Warehouse", false);
                    SalesHeader.SetRange("Document Type", SalesHeader."Document Type"::Order);
                    if SalesHeader.FindSet() then
                        repeat
                            SalesTransferSynMgmt.ProcessSalesOrderFor3PL(SalesHeader);
                        until SalesHeader.Next() = 0;
                end;
            }
            action(SyncTransferPayload)
            {
                Caption = 'Sync Transfer Order';
                ApplicationArea = All;
                Image = ImportCodes;
                Visible = false;
                ToolTip = 'Sync Transfer Orders with Think Logistics';

                trigger OnAction()
                var
                    TransferHeader: Record "Transfer Header";
                    SalesTransferSynMgmt: Codeunit "Sales Transfer Syn Mgmt";
                begin
                    TransferHeader.SetRange("Synced with Warehouse", false);

                    if TransferHeader.FindSet() then
                        repeat
                            SalesTransferSynMgmt.ProcessTransferOrderFor3PL(TransferHeader);
                        until TransferHeader.Next() = 0;
                end;
            }
            action(SyncPurchasePayload)
            {
                Caption = 'Sync Purchase Payload';
                ApplicationArea = All;
                Image = ImportCodes;
                Visible = false;
                ToolTip = 'Sync All Purchase Order  with Think Logistics';

                trigger OnAction()
                var
                    PurchaseHeader: Record "Purchase Header";
                    PurchaseSynMgmt: Codeunit "Purchase Syn Mgmt";
                begin
                    PurchaseHeader.SetRange("Synced with Warehouse", false);
                    PurchaseHeader.SetRange("Document Type", PurchaseHeader."Document Type"::Order);
                    if PurchaseHeader.FindSet() then
                        repeat
                            PurchaseSynMgmt.ProcessPurchaseOrderFor3PL(PurchaseHeader);
                        until PurchaseHeader.Next() = 0;
                end;
            }

            action("Open Logs")
            {
                Caption = 'Open OutBound Logs';
                ApplicationArea = All;
                Image = LogSetup;
                ToolTip = 'Logs for outbound requests to Think Logistics';
                RunObject = page "Connector Logs";
            }
            action("Show Inbound Logs")
            {
                Caption = 'Show Inbound Logs';
                ApplicationArea = All;
                Image = LogSetup;
                ToolTip = 'Show Inbound Logs';
                RunObject = page "Connector Inbound Logs";
            }

        }
    }
    trigger OnOpenPage()
    begin
        if not Rec.Get() then begin
            Rec.Init();
            Rec.Insert();
        end;
    end;
}
