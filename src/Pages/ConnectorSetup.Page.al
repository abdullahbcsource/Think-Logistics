
namespace BusinessUp.TL.Integrtion;

using BusinessUp.TL.Integrtion;
using Microsoft.Purchases.Document;
using Microsoft.Inventory.Transfer;
using Microsoft.Sales.Document;
using Microsoft.Inventory.Item;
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
                    ToolTip = 'Specifies the value of Base URL, used to fetch the data from Wayfair';
                }
                field("Store Code"; Rec."Store Code")
                {
                    ToolTip = 'Specifies the value of Store Code';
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
            actionref(TestPayloadPromoted; TestPayload)
            { }
            actionref(TestSalesPayloadPromoted; TestSalesPayload)
            { }
            actionref(TestTransferPayloadPromoted; TestTransferPayload)
            { }
            actionref(TestPurchasePayloadPromoted; TestPurchasePayload)
            { }
        }

        area(Processing)
        {
            action("Test Token")
            {
                Caption = 'Test Token';
                ApplicationArea = All;
                Image = ImportCodes;
                ToolTip = 'Check connection with Wayfair & Update the Access Token if connection is successful';

                trigger OnAction()
                var
                    ConnectorMgmt: Codeunit "Connector Mgmt";
                begin
                    ConnectorMgmt.GetAccessToken(Rec);
                end;
            }
            action(TestPayload)
            {
                Caption = 'Test Item Payload';
                ApplicationArea = All;
                Image = ImportCodes;
                ToolTip = 'Check Item Payload';
                Visible = false;

                trigger OnAction()
                var
                    Item: Record Item;
                    InventorySynMgmt: Codeunit "Inventory Syn Mgmt";
                begin
                    //Item.SetRange("Synced with Warehouse", false);
                    Item.Get('101383');
                    //if Item.FindSet() then
                    //    repeat
                    InventorySynMgmt.SyncItemAndVariants(Item);
                    //    until Item.Next() = 0;

                end;
            }
            action(TestSalesPayload)
            {
                Caption = 'Test Sales Payload';
                //ApplicationArea = All;
                Visible = false;
                Image = ImportCodes;
                ToolTip = 'Test Sales Payload';

                trigger OnAction()
                var
                    SalesHeader: Record "Sales Header";
                    SalesTransferSynMgmt: Codeunit "Sales Transfer Syn Mgmt";
                begin
                    SalesHeader.Get(Enum::"Sales Document Type"::Order, 'S-ORD101002');
                    SalesTransferSynMgmt.ProcessSalesOrderFor3PL(SalesHeader);
                end;
            }
            action(TestTransferPayload)
            {
                Caption = 'Test Transfer Payload';
                //ApplicationArea = All;
                Image = ImportCodes;
                Visible = false;
                ToolTip = 'Test Transfer Payload';

                trigger OnAction()
                var
                    TransferHeader: Record "Transfer Header";
                    SalesTransferSynMgmt: Codeunit "Sales Transfer Syn Mgmt";
                begin
                    TransferHeader.Get('T100');
                    SalesTransferSynMgmt.ProcessTransferOrderFor3PL(TransferHeader);
                end;
            }
            action(TestPurchasePayload)
            {
                Caption = 'Test Purchase Payload';
                //ApplicationArea = All;
                Image = ImportCodes;
                Visible = false;
                ToolTip = 'Test Purchase Payload';

                trigger OnAction()
                var
                    PurchaseHeader: Record "Purchase Header";
                    PurchaseSynMgmt: Codeunit "Purchase Syn Mgmt";
                begin
                    PurchaseHeader.Get(Enum::"Purchase Document Type"::Order, '106005');
                    PurchaseSynMgmt.ProcessPurchaseOrderFor3PL(PurchaseHeader);
                end;
            }
            action("Open Logs")
            {
                Caption = 'Open Logs';
                ApplicationArea = All;
                Image = LogSetup;
                ToolTip = 'Open Logs';
                RunObject = page "Connector Logs";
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
