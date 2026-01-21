namespace Qixas.TL.Integrtion;

using Qixas.TL.Integrtion;
using System.Utilities;
using Microsoft.Inventory.Transfer;
using Microsoft.Inventory.Item;
using Microsoft.Sales.Document;
using Microsoft.Sales.Customer;
using Microsoft.Purchases.Document;
using Microsoft.Purchases.Vendor;

codeunit 66102 "Purchase Syn Mgmt"
{
    //[NonDebuggable]



    procedure ProcessPurchaseOrderFor3PL(var PurchaseHeader: Record "Purchase Header")
    var
        PurchaseLine: Record "Purchase Line";
        ConnectorMgmt: Codeunit "Connector Mgmt";
        Payload: Text;
        ResponseText: Text[50];
    begin
        Payload := this.BuildPurchaseOrderPayload(PurchaseHeader."No.");
        if ConnectorMgmt.PostDataTo3PL(Payload, Enum::"Request Type"::PurchaseOrder, ResponseText) then begin
            PurchaseHeader."Synced with Warehouse" := true;
            PurchaseHeader."Synced Time" := CurrentDateTime;
            PurchaseHeader."TL ID" := ResponseText;
            PurchaseHeader.Modify();
            PurchaseLine.SetRange("Document Type", PurchaseHeader."Document Type");
            PurchaseLine.SetRange("Document No.", PurchaseHeader."No.");
            PurchaseLine.ModifyAll("Synced with Warehouse", true);
        end;
    end;

    procedure BuildPurchaseOrderPayload(PurchaseNo: Code[20]): Text
    var
        PurchHeader: Record "Purchase Header";
        PurchLine: Record "Purchase Line";
        Vendor: Record Vendor;
        ConnectorSetup: Record "Connector Setup";
        ConnectorMgmt: Codeunit "Connector Mgmt";
        InventorySyncMgmt: Codeunit "Inventory Syn Mgmt";

        Payload: JsonObject;
        POObject: JsonObject;
        PoItemListArr: JsonArray;
        LineObject: JsonObject;

        Result: Text;
        OwnerCode: Text;
        WarehouseCode: Text;
    begin
        // Load header and setup
        if not PurchHeader.Get(PurchHeader."Document Type"::Order, PurchaseNo) then
            Error('Purchase Order %1 not found.', PurchaseNo);

        ConnectorSetup.Get();
        OwnerCode := ConnectorSetup."Store Code";
        WarehouseCode := ConnectorSetup."Warehouse Code";   // Add field in setup


        // Load vendor
        Vendor.Get(PurchHeader."Buy-from Vendor No.");

        // PoHeader
        POObject.Add('RecordType', '1');
        POObject.Add('Reference', PurchaseNo);
        POObject.Add('PODate', Format(PurchHeader."Order Date"));
        POObject.Add('POShipFrCompany', Vendor.Name);

        POObject.Add('POSource', 'BusinessCentral');
        POObject.Add('SONumber', PurchHeader."Vendor Order No.");

        // DEPARTURE ADDRESS (Warehouse)
        POObject.Add('PODepAddr1', PurchHeader."Ship-to Address");
        POObject.Add('PODepCity', PurchHeader."Ship-to City");
        POObject.Add('PODepPostCode', PurchHeader."Ship-to Post Code");
        POObject.Add('PODepCountry', PurchHeader."Ship-to Country/Region Code");
        POObject.Add('PODepContact', PurchHeader."Ship-to Contact");
        POObject.Add('PODepCompany', PurchHeader."Ship-to Name");

        POObject.Add('ShipVia', PurchHeader."Shipment Method Code");
        POObject.Add('Currency', PurchHeader."Currency Code");
        POObject.Add('Comments', PurchHeader."Your Reference");


        // Lines
        PurchLine.SetRange("Document Type", PurchLine."Document Type"::Order);
        PurchLine.SetRange("Document No.", PurchaseNo);


        if PurchLine.FindSet() then
            repeat
                if PurchLine.Type = PurchLine.Type::Item then begin
                    Clear(LineObject);
                    InventorySyncMgmt.EnsureItemVariantIsSynced(PurchLine."No.", PurchLine."Variant Code");
                    LineObject.Add('LineNum', Format(PurchLine."Line No."));
                    LineObject.Add('ItemType', 'P');
                    LineObject.Add('StockCode', InventorySyncMgmt.GetStockCode(PurchLine."No.", PurchLine."Variant Code"));
                    LineObject.Add('StockDesc', PurchLine.Description);
                    LineObject.Add('Quantity', ConnectorMgmt.ConvertDecimalToIntegerUsingRound(PurchLine.Quantity));
                    LineObject.Add('UOM', PurchLine."Unit of Measure Code");
                    LineObject.Add('UnitPrice', PurchLine."Direct Unit Cost");
                    LineObject.Add('ExtPrice', PurchLine.Quantity * PurchLine."Direct Unit Cost");
                    PoItemListArr.Add(LineObject);
                end
                else
                    if PurchLine.Type = PurchLine.Type::" " then begin
                        LineObject.Add('LineNum', PurchLine."Line No.");
                        LineObject.Add('ItemType', 'C');              // Comment → C
                        LineObject.Add('Description', PurchLine.Description);
                        PoItemListArr.Add(LineObject);
                    end;
            until PurchLine.Next() = 0;


        // Final Payload
        Payload.Add('CustId', OwnerCode);
        Payload.Add('Warehouse', WarehouseCode);  // required
        Payload.Add('ImpBatch', Format(Today, 0, '<Year4><Month,2><Day,2>')); // create batch ID automatically
        Payload.Add('PoHeader', POObject);
        Payload.Add('PoItemList', PoItemListArr);
        Payload.WriteTo(Result);
        exit(Result);
    end;
}
