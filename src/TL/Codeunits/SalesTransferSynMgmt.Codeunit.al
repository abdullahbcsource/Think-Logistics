namespace Qixas.TL.Integrtion;

using Microsoft.Inventory.Transfer;
using Microsoft.Sales.Document;
using Microsoft.Sales.Customer;


codeunit 66103 "Sales Transfer Syn Mgmt"
{

    procedure ProcessSalesOrderFor3PL(var SalesHeader: Record "Sales Header")
    var
        SalesLine: Record "Sales Line";
        ConnectorMgmt: Codeunit "Connector Mgmt";
        Payload: Text;
        Response: Text[50];
    begin
        Payload := this.BuildSalesOrderPayload(SalesHeader."No.");
        if ConnectorMgmt.PostDataTo3PL(Payload, Enum::"Request Type"::SalesOrder, Response) then begin
            SalesHeader."Synced with Warehouse" := true;
            SalesHeader."Synced Time" := CurrentDateTime;
            SalesHeader."TL ID" := Response;
            SalesHeader.Modify();
            SalesLine.SetRange("Document Type", SalesHeader."Document Type");
            SalesLine.SetRange("Document No.", SalesHeader."No.");
            SalesLine.ModifyAll("Synced with Warehouse", true);
        end;
    end;


    procedure BuildSalesOrderPayload(SalesOrderNo: Code[20]): Text
    var
        SalesHeader: Record "Sales Header";
        SalesLine: Record "Sales Line";
        Customer: Record Customer;
        ConnectorSetup: Record "Connector Setup";
        InventorySynMgmt: Codeunit "Inventory Syn Mgmt";
        Payload: JsonObject;
        OrderHeader: JsonObject;
        OrderDetails: JsonArray;
        LineObject: JsonObject;
        ShipToObject: JsonObject;
        Result: Text;
        OwnerCode: Text;
    begin

        ConnectorSetup.Get();
        OwnerCode := ConnectorSetup."Store Code";

        SalesHeader.Get(SalesHeader."Document Type"::Order, SalesOrderNo);
        Customer.Get(SalesHeader."Sell-to Customer No.");

        OrderHeader.Add('CustID', OwnerCode);
        OrderHeader.Add('Reference', SalesHeader."No.");
        OrderHeader.Add('Source', 'BusinessCentral');
        OrderHeader.Add('ShipVia', SalesHeader."Shipment Method Code");

        // OrdDetails
        SalesLine.SetRange("Document Type", SalesLine."Document Type"::Order);
        SalesLine.SetRange("Document No.", SalesOrderNo);

        if SalesLine.FindSet() then
            repeat
                Clear(LineObject);
                // Handle Item Lines
                if SalesLine.Type = SalesLine.Type::Item then begin
                    InventorySynMgmt.EnsureItemVariantIsSynced(SalesLine."No.", SalesLine."Variant Code");
                    LineObject.Add('LineNum', SalesLine."Line No.");
                    LineObject.Add('ItemType', 'P');              // Item → P
                    LineObject.Add('ItemCode', InventorySynMgmt.GetStockCode(SalesLine."No.", SalesLine."Variant Code"));
                    LineObject.Add('QtyReqd', SalesLine.Quantity);
                end;

                // Handle Comment Lines
                if SalesLine.Type = SalesLine.Type::" " then begin
                    LineObject.Add('LineNum', SalesLine."Line No.");
                    LineObject.Add('ItemType', 'C');              // Comment → C
                    LineObject.Add('Description', SalesLine.Description);
                end;

                OrderDetails.Add(LineObject);


            until SalesLine.Next() = 0;
        // ShipToAddr (same logic as earlier)
        Clear(ShipToObject);

        if SalesHeader."Ship-to Name" <> '' then begin
            ShipToObject.Add('Attention', SalesHeader."Ship-to Name");
            ShipToObject.Add('Address1', SalesHeader."Ship-to Address");
            ShipToObject.Add('City', SalesHeader."Ship-to City");
            ShipToObject.Add('Province', SalesHeader."Ship-to County");
            ShipToObject.Add('PostCode', SalesHeader."Ship-to Post Code");
            ShipToObject.Add('Country', SalesHeader."Ship-to Country/Region Code");
            ShipToObject.Add('Email', Customer."E-Mail");
            ShipToObject.Add('Telephone', Customer."Phone No.");
        end else begin
            ShipToObject.Add('Attention', Customer.Name);
            ShipToObject.Add('Address1', Customer.Address);
            ShipToObject.Add('City', Customer.City);
            ShipToObject.Add('Province', Customer.County);
            ShipToObject.Add('PostCode', Customer."Post Code");
            ShipToObject.Add('Country', Customer."Country/Region Code");
            ShipToObject.Add('Email', Customer."E-Mail");
            ShipToObject.Add('Telephone', Customer."Phone No.");
        end;

        // ---------------------------------------
        // Final Payload
        // ---------------------------------------
        Payload.Add('OrdHeader', OrderHeader);
        Payload.Add('OrdDetails', OrderDetails);
        Payload.Add('ShipToAddr', ShipToObject);

        Payload.WriteTo(Result);
        exit(Result);
    end;

    procedure ProcessTransferOrderFor3PL(var TransferHeader: Record "Transfer Header")
    var
        TransferLine: Record "Transfer Line";
        ConnectorMgmt: Codeunit "Connector Mgmt";
        Payload: Text;
        ResponseText: Text[50];
    begin
        Payload := BuildTransferOrderPayload(TransferHeader."No.");
        if ConnectorMgmt.PostDataTo3PL(Payload, Enum::"Request Type"::TransferOrder, ResponseText) then begin
            TransferHeader."Synced with Warehouse" := true;
            TransferHeader."Synced Time" := CurrentDateTime;
            TransferHeader."TL ID" := ResponseText;
            TransferHeader.Modify();
            TransferLine.SetRange("Document No.", TransferHeader."No.");
            TransferLine.ModifyAll("Synced with Warehouse", true);
        end;
    end;

    procedure BuildTransferOrderPayload(TransferNo: Code[20]): Text
    var
        TransHeader: Record "Transfer Header";
        TransLine: Record "Transfer Line";
        ConnectorSetup: Record "Connector Setup";
        InventorySynMgmt: Codeunit "Inventory Syn Mgmt";
        ConnectorMgmt: Codeunit "Connector Mgmt";
        Payload: JsonObject;
        OrdHeader: JsonObject;
        OrdDetails: JsonArray;
        ShipToObject: JsonObject;
        LineObject: JsonObject;
        Result: Text;
        OwnerCode: Text;
        LineNo: Integer;
    begin
        // Load setup
        ConnectorSetup.Get();
        OwnerCode := ConnectorSetup."Store Code";

        // Load header
        if not TransHeader.Get(TransferNo) then
            Error('Transfer Order %1 not found.', TransferNo);

        // HEADER (OrdHeader)
        OrdHeader.Add('CustID', OwnerCode);
        OrdHeader.Add('Reference', TransferNo);
        OrdHeader.Add('Source', 'BusinessCentral');
        OrdHeader.Add('ShipVia', TransHeader."Shipment Method Code");

        // LINES (ONLY ITEM TYPE)
        TransLine.SetRange("Document No.", TransferNo);

        if TransLine.FindSet() then begin
            LineNo := 1;

            repeat
                InventorySynMgmt.EnsureItemVariantIsSynced(TransLine."Item No.", TransLine."Variant Code");
                Clear(LineObject);
                LineObject.Add('LineNum', LineNo);
                LineObject.Add('ItemType', 'P');   // Only item allowed
                LineObject.Add('ItemCode', InventorySynMgmt.GetStockCode(TransLine."Item No.", TransLine."Variant Code"));
                LineObject.Add('QtyReqd', ConnectorMgmt.ConvertDecimalToIntegerUsingRound(TransLine.Quantity));

                OrdDetails.Add(LineObject);
                LineNo += 1;
            until TransLine.Next() = 0;
        end;

        // SHIP-TO ADDRESS (Transfer-To)
        ShipToObject.Add('Attention', TransHeader."Transfer-to Name");
        ShipToObject.Add('Address1', TransHeader."Transfer-to Address");
        ShipToObject.Add('City', TransHeader."Transfer-to City");
        ShipToObject.Add('Province', TransHeader."Transfer-to County");
        ShipToObject.Add('PostCode', TransHeader."Transfer-to Post Code");
        ShipToObject.Add('Country', TransHeader."Trsf.-to Country/Region Code");
        //ShipToObj.Add('Telephone', TransHeader.);  

        // FINAL PAYLOAD
        Payload.Add('OrdHeader', OrdHeader);
        Payload.Add('OrdDetails', OrdDetails);
        Payload.Add('ShipToAddr', ShipToObject);

        Payload.WriteTo(Result);
        exit(Result);
    end;





}
