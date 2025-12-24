namespace BusinessUp.TL.Integrtion;

using BusinessUp.TL.Integrtion;
using System.Utilities;
using Microsoft.Inventory.Transfer;
using Microsoft.Inventory.Item;
using Microsoft.Sales.Document;
using Microsoft.Sales.Customer;
using Microsoft.Purchases.Document;
using Microsoft.Purchases.Vendor;

codeunit 66101 "Inventory Syn Mgmt"
{

    procedure SyncItemAndVariants(var Item: Record Item)
    var
        ItemVariant: Record "Item Variant";
    begin
        // Send Item (master)
        this.SendItemPayload(Item, ItemVariant, false);

        // Send Variants
        ItemVariant.SetRange("Item No.", Item."No.");
        if ItemVariant.FindSet() then
            repeat
                this.SendItemPayload(Item, ItemVariant, true);
            until ItemVariant.Next() = 0;
    end;


    procedure SendItemPayload(var Item: Record Item; var ItemVariant: Record "Item Variant"; IsVariant: Boolean)
    var
        ConnectorMgmt: Codeunit "Connector Mgmt";
        Payload: Text;
        Response: Text[50];
    begin
        Payload := BuildItemPayload(Item."No.", ItemVariant, IsVariant);
        //Message(Payload);
        if ConnectorMgmt.PostDataTo3PL(Payload, Enum::"Request Type"::InventoryPost, Response) then
            if IsVariant then begin
                ItemVariant."Synced with Warehouse" := true;
                ItemVariant."Synced Time" := CurrentDateTime;
                ItemVariant."TL ID" := Response;
                ItemVariant.Modify();
            end
            else begin
                Item."Synced with Warehouse" := true;
                Item."Synced Time" := CurrentDateTime;
                Item."TL ID" := Response;
                Item.Modify();
            end;
    end;

    procedure BuildItemPayload(ItemNo: Code[20]; ItemVariant: Record "Item Variant"; IsVariant: Boolean): Text
    var
        Item: Record Item;
        ItemUOM: Record "Item Unit of Measure";
        ConnectorSetup: Record "Connector Setup";
        Payload: JsonObject;
        InvMaster: JsonObject;
        InvMasterExt: JsonObject;
        InvMasterUomList: JsonArray;
        UomEntry: JsonObject;
        Result: Text;
        BarcodeValue: Text;
        OwnerCode: Text;
        VariantDescription: Text[100];
        StockCode: Code[33];
    begin
        if not ConnectorSetup.Get() then
            Error('Connector Setup must be configured.');
        OwnerCode := ConnectorSetup."Store Code";


        if not Item.Get(ItemNo) then
            Error('Item %1 not found.', ItemNo);

        if IsVariant then begin
            StockCode := CopyStr(ItemNo + ' - ' + ItemVariant.Code, 1, MaxStrLen(StockCode));
            VariantDescription := ItemVariant.Description;
            BarcodeValue := GetItemBarcode(ItemNo, ItemVariant.Code, true);
        end
        else begin
            StockCode := ItemNo;
            VariantDescription := Item.Description;
            BarcodeValue := GetItemBarcode(ItemNo, ItemVariant.Code, false);
        end;

        // InvMaster
        InvMaster.Add('Owner', OwnerCode);
        InvMaster.Add('Stockcode', StockCode);
        InvMaster.Add('StockDesc', VariantDescription);
        InvMaster.Add('Barcode', BarcodeValue);
        InvMaster.Add('InvtType', 'F');
        InvMaster.Add('IsActive', not Item.Blocked);
        InvMaster.Add('Serialized', false);
        InvMaster.Add('LotTraceable', false);


        // InvMasterExt
        InvMasterExt.Add('Owner', OwnerCode);
        InvMasterExt.Add('Stockcode', StockCode);
        InvMasterExt.Add('COO', Item."Country/Region of Origin Code");

        // UOM entries from Item Unit of Measure
        ItemUOM.SetRange("Item No.", ItemNo);

        if ItemUOM.FindSet() then
            repeat
                Clear(UomEntry);
                UomEntry.Add('Owner', OwnerCode);
                UomEntry.Add('Stockcode', StockCode);
                UomEntry.Add('Barcode', BarcodeValue);
                UomEntry.Add('Uom', ItemUOM.Code);
                UomEntry.Add('UomType', 0);

                if ItemUOM."Qty. per Unit of Measure" > 1 then
                    UomEntry.Add('StockingQty', ItemUOM."Qty. per Unit of Measure");

                InvMasterUomList.Add(UomEntry);
            until ItemUOM.Next() = 0
        else begin
            // Fallback to Base UOM

            Clear(UomEntry);
            UomEntry.Add('Owner', OwnerCode);
            UomEntry.Add('Stockcode', Item."No.");
            UomEntry.Add('Barcode', BarcodeValue);
            UomEntry.Add('Uom', Item."Base Unit of Measure");
            UomEntry.Add('UomType', 0);
            InvMasterUomList.Add(UomEntry);
        end;

        Payload.Add('InvMaster', InvMaster);
        Payload.Add('InvMasterExt', InvMasterExt);
        Payload.Add('InvMasterUomList', InvMasterUomList);

        Payload.WriteTo(Result);
        exit(Result);
    end;

    local procedure GetItemBarcode(ItemCode: Code[20]; VariantCode: Code[20]; IsVariant: Boolean): Code[20]
    var
        LSCBarcodes: Record "LSC Barcodes";
    begin
        LSCBarcodes.SetRange("Item No.", ItemCode);
        if IsVariant then
            LSCBarcodes.SetRange("Variant Code", VariantCode)
        else
            LSCBarcodes.SetRange("Show for Item", true);
        if LSCBarcodes.FindFirst() then
            exit(LSCBarcodes."Barcode No.")
        else
            if IsVariant then
                exit(VariantCode)
            else
                exit(ItemCode);
    end;

    procedure EnsureItemVariantIsSynced(ItemNo: Code[20]; VariantCode: Code[10])
    var
        Item: Record Item;
        ItemVariant: Record "Item Variant";
    begin
        // Ensure Item is synced
        Item.Get(ItemNo);
        if not Item."Synced with Warehouse" then
            SyncItemAndVariants(Item);   // This syncs item + all variants
                                         // If no variant → done
        if VariantCode = '' then
            exit;

        // Ensure Variant is synced
        ItemVariant.SetRange("Item No.", ItemNo);
        ItemVariant.SetRange(Code, VariantCode);

        if ItemVariant.FindFirst() then begin
            if not ItemVariant."Synced with Warehouse" then
                SendItemPayload(Item, ItemVariant, true);
        end else
            Error('Variant %1 for Item %2 not found.', VariantCode, ItemNo);
    end;

    procedure GetStockCode(ItemNo: Code[20]; VariantCode: Code[20]): Text[50]
    var
        Item: Record Item;
        ItemVariant: Record "Item Variant";
    begin
        if VariantCode <> '' then begin
            ItemVariant.SetRange("Item No.", ItemNo);
            ItemVariant.SetRange(Code, VariantCode);
            if ItemVariant.FindFirst() then begin
                if ItemVariant."TL ID" = '' then
                    Error('Variant %1 of item %2 not synced. TL ID missing.', VariantCode, ItemNo);

                exit(ItemVariant."TL ID");
            end else
                Error('Variant %1 for item %2 not found.', VariantCode, ItemNo);
        end;

        // No variant → use item TL ID
        if Item.Get(ItemNo) then begin
            if Item."TL ID" = '' then
                Error('Item %1 not synced. TL ID missing.', ItemNo);

            exit(Item."TL ID");
        end;

        Error('Item %1 not found.', ItemNo);
    end;





}
