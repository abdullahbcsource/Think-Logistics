codeunit 66104 "Connector Inbound Processer"
{
    trigger OnRun()
    begin
        ProcessInboundSalesRequests();
        ProcessInboundPurchaseRequests();
        ProcessInboundInventoryRequests();
    end;

    procedure ProcessInboundSalesRequests()
    var
        InboundLog: Record "Connector Inbound Log";
        ValidationMessage: Text[2048];
    begin
        InboundLog.SetFilter(Status, '%1|%2', InboundLog.Status::New, InboundLog.Status::Error);
        InboundLog.SetRange("Request Type", InboundLog."Request Type"::InBoundSalesOrder);
        if InboundLog.FindSet(true) then
            repeat
                Clear(ValidationMessage);
                if ProcessInboundOrder(InboundLog, ValidationMessage) then begin
                    InboundLog.Status := InboundLog.Status::Processed;
                    InboundLog.Modify();
                end else begin
                    InboundLog.Status := InboundLog.Status::Error;
                    InboundLog."Error Message" := ValidationMessage;
                    InboundLog.Modify();
                    if GuiAllowed then
                        Message('Error in processing Inbound Sales Order %1', ValidationMessage);
                end;

            until InboundLog.Next() = 0;
    end;

    local procedure ProcessInboundOrder(var InboundLog: Record "Connector Inbound Log"; var ValidationMessage: Text[2048]): Boolean
    var
        PayloadText: Text;
        JObject: JsonObject;
        ReferenceNo: Code[20];
        NoDocumentLbl: Label 'No matching Sales Order or Transfer Order found for Reference %1.', Comment = '=%1 is the reference number from the payload';
    begin
        PayloadText := GetPayloadAsText(InboundLog);
        if PayloadText = '' then begin
            ValidationMessage := 'Payload is empty.';
            exit(false);
        end;

        JObject.ReadFrom(PayloadText);

        ReferenceNo := SelectJsonToken(JObject, 'reference', 'Text');
        if ReferenceNo = '' then begin
            ValidationMessage := 'Reference not found in payload.';
            exit(false);
        end;

        if SalesOrderExists(ReferenceNo) then
            exit(ProcessSalesOrder(JObject, ReferenceNo, ValidationMessage));

        if TransferOrderExists(ReferenceNo) then
            exit(ProcessTransferOrder(JObject, ReferenceNo, ValidationMessage));

        ValidationMessage := StrSubstNo(NoDocumentLbl, ReferenceNo);
        exit(false);
    end;

    local procedure ProcessSalesOrder(JObject: JsonObject; SalesOrderNo: Code[20]; var ValidationMessage: Text[2048]): Boolean
    var
        TempSalesLine: Record "Sales Line" temporary;
    begin
        if not ValidateSalesOrder(JObject, SalesOrderNo, TempSalesLine, ValidationMessage) then
            exit(false);

        ApplySalesOrderUpdates(TempSalesLine);
        exit(true);
    end;

    local procedure ValidateSalesOrder(JObject: JsonObject; SalesOrderNo: Code[20]; var TempSalesLine: Record "Sales Line" temporary; var ValidationMessage: Text[2048]): Boolean
    var
        SalesLine: Record "Sales Line";
        Item: Record Item;
        ItemsToken: JsonToken;
        ItemsArray: JsonArray;
        ItemToken: JsonToken;
        LineNo: Integer;
        ShippedQty: Decimal;
        TLItemCode: Text;
        ItemNotFoundLbl: Label 'Item with TL ID %1 not found.', Comment = '=%1 is the TL ID from the payload';
        SalesLineNotFoundLbl: Label 'Sales line not found. Order %1 Line %2 Item %3', Comment = '=%1 is the sales order number, %2 is the line number, %3 is the item number';
    begin
        if not JObject.Get('items', ItemsToken) then begin
            ValidationMessage := 'Items node not found.';
            exit(false);
        end;

        ItemsArray := ItemsToken.AsArray();

        foreach ItemToken in ItemsArray do begin
            LineNo := GetValue(ItemToken, 'linenum', 'Integer');
            ShippedQty := GetValue(ItemToken, 'shipped', 'Decimal');
            TLItemCode := GetValue(ItemToken, 'itemcode', 'Text');

            if ShippedQty <= 0 then
                continue;

            Item.Reset();
            Item.SetRange("TL ID", TLItemCode);
            if not Item.FindFirst() then begin
                ValidationMessage :=
                    StrSubstNo(ItemNotFoundLbl, TLItemCode);
                exit(false);
            end;

            SalesLine.Reset();
            SalesLine.SetRange("Document Type", SalesLine."Document Type"::Order);
            SalesLine.SetRange("Document No.", SalesOrderNo);
            SalesLine.SetRange("Line No.", LineNo);
            SalesLine.SetRange("No.", Item."No.");
            SalesLine.SetRange("Synced with Warehouse", true);

            if not SalesLine.FindFirst() then begin
                ValidationMessage := StrSubstNo(SalesLineNotFoundLbl, SalesOrderNo, LineNo, Item."No.");
                exit(false);
            end;

            TempSalesLine.Init();
            TempSalesLine := SalesLine;
            TempSalesLine."Qty. to Ship" := ShippedQty;
            TempSalesLine."Shipped from Warehouse" := true;
            TempSalesLine.Insert();
        end;

        exit(true);
    end;

    local procedure ApplySalesOrderUpdates(var TempSalesLine: Record "Sales Line" temporary)
    var
        SalesLine: Record "Sales Line";
    begin
        if TempSalesLine.FindSet() then
            repeat
                SalesLine.Get(
                    TempSalesLine."Document Type",
                    TempSalesLine."Document No.",
                    TempSalesLine."Line No.");

                SalesLine.Validate("Qty. to Ship", TempSalesLine."Qty. to Ship");
                SalesLine."Shipped from Warehouse" := true;
                SalesLine.Modify(true);
            until TempSalesLine.Next() = 0;
    end;

    local procedure ProcessTransferOrder(JObject: JsonObject; TransferOrderNo: Code[20]; var ValidationMessage: Text[2048]): Boolean
    var
        TempTransferLine: Record "Transfer Line" temporary;
    begin
        if not ValidateTransferOrder(JObject, TransferOrderNo, TempTransferLine, ValidationMessage) then
            exit(false);

        ApplyTransferOrderUpdates(TempTransferLine);
        exit(true);
    end;

    local procedure ValidateTransferOrder(JObject: JsonObject; TransferOrderNo: Code[20]; var TempTransferLine: Record "Transfer Line" temporary; var ValidationMessage: Text[2048]): Boolean
    var
        TransferLine: Record "Transfer Line";
        Item: Record Item;
        ItemsToken: JsonToken;
        ItemsArray: JsonArray;
        ItemToken: JsonToken;
        LineNo: Integer;
        ShippedQty: Decimal;
        TLItemCode: Text;
        ItemNotFoundLbl: Label 'Item with TL ID %1 not found.', Comment = '=%1 is the TL ID from the payload';
        TransferLineNotFoundLbl: Label 'Transfer line not found. Order %1 Line %2 Item %3', Comment = '=%1 is the transfer order number, %2 is the line number, %3 is the item number';
    begin
        if not JObject.Get('items', ItemsToken) then begin
            ValidationMessage := 'Items node not found.';
            exit(false);
        end;

        ItemsArray := ItemsToken.AsArray();

        foreach ItemToken in ItemsArray do begin
            LineNo := GetValue(ItemToken, 'linenum', 'Integer');
            ShippedQty := GetValue(ItemToken, 'shipped', 'Decimal');
            TLItemCode := GetValue(ItemToken, 'itemcode', 'Text');

            if ShippedQty <= 0 then
                continue;

            Item.SetRange("TL ID", TLItemCode);
            if not Item.FindFirst() then begin
                ValidationMessage := StrSubstNo(ItemNotFoundLbl, TLItemCode);
                exit(false);
            end;

            TransferLine.Reset();
            TransferLine.SetRange("Document No.", TransferOrderNo);
            TransferLine.SetRange("Line No.", LineNo);
            TransferLine.SetRange("Item No.", Item."No.");

            if not TransferLine.FindFirst() then begin
                ValidationMessage := StrSubstNo(TransferLineNotFoundLbl, TransferOrderNo, LineNo, Item."No.");
                exit(false);
            end;

            TempTransferLine.Init();
            TempTransferLine := TransferLine;
            TempTransferLine."Qty. to Ship" := ShippedQty;
            TempTransferLine.Insert();
        end;

        exit(true);
    end;

    local procedure ApplyTransferOrderUpdates(var TempTransferLine: Record "Transfer Line" temporary)
    var
        TransferLine: Record "Transfer Line";
    begin
        if TempTransferLine.FindSet() then
            repeat
                TransferLine.Get(
                    TempTransferLine."Document No.",
                    TempTransferLine."Line No.");

                TransferLine.Validate("Qty. to Ship", TempTransferLine."Qty. to Ship");
                TransferLine."Shipped from Warehouse" := true;
                TransferLine.Modify(true);
            until TempTransferLine.Next() = 0;
    end;

    local procedure GetPayloadAsText(var InboundLog: Record "Connector Inbound Log"): Text
    var
        InStream: InStream;
        TempText: Text;
    begin
        InboundLog.CalcFields("Payload");

        if not InboundLog."Payload".HasValue then
            exit('');

        InboundLog."Payload".CreateInStream(InStream);
        InStream.Read(TempText);
        exit(TempText);
    end;

    local procedure SalesOrderExists(No: Code[20]): Boolean
    var
        SalesHeader: Record "Sales Header";
    begin
        SalesHeader.SetRange("Document Type", SalesHeader."Document Type"::Order);
        SalesHeader.SetRange("No.", No);
        exit(not SalesHeader.IsEmpty());
    end;

    local procedure TransferOrderExists(No: Code[20]): Boolean
    var
        TransferHeader: Record "Transfer Header";
    begin
        TransferHeader.SetRange("No.", No);
        exit(not TransferHeader.IsEmpty());
    end;


    procedure SelectJsonToken(JObject: JsonObject; Path: Text; Type: Text): Variant
    var
        JToken: JsonToken;
    begin
        if JObject.SelectToken(Path, JToken) then
            case Type of
                'Text':
                    if NOT JToken.AsValue().IsNull() then
                        exit(JToken.AsValue().AsText());
                'Integer':
                    if NOT JToken.AsValue().IsNull() then
                        exit(JToken.AsValue().AsInteger());
                'BigInteger':
                    if NOT JToken.AsValue().IsNull() then
                        exit(JToken.AsValue().AsBigInteger());
                'Decimal':
                    if NOT JToken.AsValue().IsNull() then
                        exit(JToken.AsValue().AsDecimal());
                'Boolean':
                    if NOT JToken.AsValue().IsNull() then
                        exit(JToken.AsValue().AsBoolean());
            end;
    end;

    procedure GetValue(JToken: JsonToken; ParamString: Text; Type: Text): Variant
    var
        JObject: JsonObject;
    begin
        JObject := JToken.AsObject();
        exit(SelectJsonToken(JObject, ParamString, Type));
    end;

    //Purchase Order processing can be added here in future
    procedure ProcessInboundPurchaseRequests()
    var
        InboundLog: Record "Connector Inbound Log";
        ValidationMessage: Text[2048];
    begin
        InboundLog.SetFilter(Status, '%1|%2', InboundLog.Status::New, InboundLog.Status::Error);
        InboundLog.SetRange("Request Type", InboundLog."Request Type"::InBoundPurchaseOrder);

        if InboundLog.FindSet(true) then
            repeat
                Clear(ValidationMessage);

                if ProcessInboundPurchaseOrder(InboundLog, ValidationMessage) then begin
                    InboundLog.Status := InboundLog.Status::Processed;
                    InboundLog.Modify();
                end else begin
                    InboundLog.Status := InboundLog.Status::Error;
                    InboundLog."Error Message" := ValidationMessage;
                    InboundLog.Modify();
                    if GuiAllowed then
                        Message('Error processing Inbound Purchase Order %1', ValidationMessage);
                end;

            until InboundLog.Next() = 0;
    end;

    local procedure ProcessInboundPurchaseOrder(var InboundLog: Record "Connector Inbound Log"; var ValidationMessage: Text[2048]): Boolean
    var
        PayloadText: Text;
        JObject: JsonObject;
        PurchaseOrderNo: Code[20];
        BCPurchaseOrderNo: Code[20];
        PurchaseOrderNotFoundLbl: Label 'No matching Purchase Order found for Reference %1.', Comment = '=%1 is the reference number from the payload';
    begin
        PayloadText := GetPayloadAsText(InboundLog);
        if PayloadText = '' then begin
            ValidationMessage := 'Payload is empty.';
            exit(false);
        end;

        JObject.ReadFrom(PayloadText);

        PurchaseOrderNo := SelectJsonToken(JObject, 'ponumber', 'Text');
        if PurchaseOrderNo = '' then begin
            ValidationMessage := 'Purchase Order No. not found in payload.';
            exit(false);
        end;

        if not GetPurchaseOrderNoByTLID(PurchaseOrderNo, BCPurchaseOrderNo) then begin
            ValidationMessage := StrSubstNo(PurchaseOrderNotFoundLbl, PurchaseOrderNo);
            exit(false);
        end;

        exit(ProcessPurchaseOrder(JObject, BCPurchaseOrderNo, ValidationMessage));
    end;

    local procedure GetPurchaseOrderNoByTLID(POID: Code[20]; var PurchaseOrderNo: Code[20]): Boolean
    var
        PurchaseHeader: Record "Purchase Header";
    begin
        PurchaseHeader.SetRange(
            "Document Type",
            PurchaseHeader."Document Type"::Order);
        PurchaseHeader.SetRange("TL ID", POID);

        if PurchaseHeader.FindFirst() then begin
            PurchaseOrderNo := PurchaseHeader."No.";
            exit(true);
        end;

        exit(false);
    end;



    local procedure ProcessPurchaseOrder(JObject: JsonObject; PurchaseOrderNo: Code[20]; var ValidationMessage: Text[2048]): Boolean
    var
        TempPurchaseLine: Record "Purchase Line" temporary;
    begin
        if not ValidatePurchaseOrder(JObject, PurchaseOrderNo, TempPurchaseLine, ValidationMessage) then
            exit(false);

        ApplyPurchaseOrderUpdates(TempPurchaseLine);
        exit(true);
    end;

    local procedure ValidatePurchaseOrder(JObject: JsonObject; PurchaseOrderNo: Code[20]; var TempPurchaseLine: Record "Purchase Line" temporary; var ValidationMessage: Text[2048]): Boolean
    var
        PurchaseLine: Record "Purchase Line";
        Item: Record Item;
        ItemsToken: JsonToken;
        ItemsArray: JsonArray;
        ItemToken: JsonToken;
        LineNo: Integer;
        QtyToReceive: Decimal;
        TLItemCode: Text;
        ItemNotFoundLbl: Label 'Item with TL ID %1 not found.', Comment = '=%1 is the TL ID from the payload';
        PurchaseLineNotFoundLbl: Label 'Purchase line not found. Order %1 Line %2 Item %3', Comment = '=%1 is the purchase order number, %2 is the line number, %3 is the item number';
    begin
        if not JObject.Get('items', ItemsToken) then begin
            ValidationMessage := 'Items node not found.';
            exit(false);
        end;

        ItemsArray := ItemsToken.AsArray();

        foreach ItemToken in ItemsArray do begin
            LineNo := GetValue(ItemToken, 'polinenum', 'Integer');
            QtyToReceive := GetValue(ItemToken, 'putawayqty', 'Decimal');
            TLItemCode := GetValue(ItemToken, 'itemcode', 'Text');

            if QtyToReceive <= 0 then
                continue;

            Item.Reset();
            Item.SetRange("TL ID", TLItemCode);
            if not Item.FindFirst() then begin
                ValidationMessage := StrSubstNo(ItemNotFoundLbl, TLItemCode);
                exit(false);
            end;

            PurchaseLine.Reset();
            PurchaseLine.SetRange("Document Type", PurchaseLine."Document Type"::Order);
            PurchaseLine.SetRange("Document No.", PurchaseOrderNo);
            PurchaseLine.SetRange("Line No.", LineNo);
            PurchaseLine.SetRange("No.", Item."No.");

            if not PurchaseLine.FindFirst() then begin
                ValidationMessage := StrSubstNo(PurchaseLineNotFoundLbl, PurchaseOrderNo, LineNo, Item."No.");
                exit(false);
            end;

            TempPurchaseLine.Init();
            TempPurchaseLine := PurchaseLine;
            TempPurchaseLine."Qty. to Receive" := QtyToReceive;
            TempPurchaseLine.Insert();
        end;

        exit(true);
    end;

    local procedure ApplyPurchaseOrderUpdates(var TempPurchaseLine: Record "Purchase Line" temporary)
    var
        PurchaseLine: Record "Purchase Line";
    begin
        if TempPurchaseLine.FindSet() then
            repeat
                PurchaseLine.Get(TempPurchaseLine."Document Type", TempPurchaseLine."Document No.", TempPurchaseLine."Line No.");
                PurchaseLine.Validate("Qty. to Receive", TempPurchaseLine."Qty. to Receive");
                PurchaseLine."Received In Warehouse" := true;
                PurchaseLine.Modify(true);
            until TempPurchaseLine.Next() = 0;
    end;

    procedure ProcessInboundInventoryRequests()
    var
        InboundLog: Record "Connector Inbound Log";
        ValidationMessage: Text[2048];
    begin
        InboundLog.SetFilter(Status, '%1|%2', InboundLog.Status::New, InboundLog.Status::Error);
        InboundLog.SetRange("Request Type", InboundLog."Request Type"::InBoundInventoryAdjustment);

        if InboundLog.FindSet(true) then
            repeat
                Clear(ValidationMessage);

                if ProcessInboundInventory(InboundLog, ValidationMessage) then begin
                    InboundLog.Status := InboundLog.Status::Processed;
                    InboundLog.Modify();
                end else begin
                    InboundLog.Status := InboundLog.Status::Error;
                    InboundLog."Error Message" := ValidationMessage;
                    InboundLog.Modify();
                    Message('Error processing Inbound Inventory %1', ValidationMessage);
                end;

            until InboundLog.Next() = 0;
    end;

    local procedure ProcessInboundInventory(var InboundLog: Record "Connector Inbound Log"; var ValidationMessage: Text[2048]): Boolean
    var
        PayloadText: Text;
        JArray: JsonArray;
    begin
        PayloadText := GetPayloadAsText(InboundLog);
        if PayloadText = '' then begin
            ValidationMessage := 'Payload is empty.';
            exit(false);
        end;

        if not JArray.ReadFrom(PayloadText) then begin
            ValidationMessage := 'Invalid inventory payload.';
            exit(false);
        end;

        if not ValidateAndInsertInventoryLines(JArray, ValidationMessage) then
            exit(false);

        if GetInventoryAutoPost() then
            PostItemJournalBatch(ValidationMessage);

        exit(true);
    end;

    local procedure ValidateAndInsertInventoryLines(JArray: JsonArray; var ValidationMessage: Text[2048]): Boolean
    var
        Item: Record Item;
        ItemJournalLine: Record "Item Journal Line";
        ItemJournalBatch: Record "Item Journal Batch";
        NoSeries: Codeunit "No. Series - Batch";
        JToken: JsonToken;
        JObject: JsonObject;
        ItemJnlTemplate: Code[10];
        ItemJnlBatch: Code[10];
        QtyDifference: Decimal;
        OnHandQty: Decimal;
        LocationCode: Code[10];
        StockCode: Text;
        NextDocNo: Code[20];
        ItemSyncIssueLbl: Label 'Item %1 is not sync with Think Logistics', Comment = '=%1 is the TL ID';
    begin
        if not GetInventoryJournalSetup(ItemJnlTemplate, ItemJnlBatch, ValidationMessage, LocationCode) then
            exit(false);
        ItemJournalBatch.Get(ItemJnlTemplate, ItemJnlBatch);
        NextDocNo := NoSeries.GetNextNo(ItemJournalBatch."No. Series", WorkDate(), true);
        foreach JToken in JArray do begin
            JObject := JToken.AsObject();

            StockCode := SelectJsonToken(JObject, 'Stockcode', 'Text');
            OnHandQty := SelectJsonToken(JObject, 'OnHandQty', 'Decimal');

            Item.Reset();
            Item.SetRange("TL ID", StockCode);
            if not Item.FindFirst() then begin
                ValidationMessage := StrSubstNo(ItemSyncIssueLbl, StockCode);
                exit(false);
            end;

            QtyDifference :=
                OnHandQty - GetCurrentInventory(Item."No.", LocationCode);


            if QtyDifference = 0 then
                continue;

            ItemJournalLine.Init();
            ItemJournalLine.Validate("Journal Template Name", ItemJnlTemplate);
            ItemJournalLine.Validate("Journal Batch Name", ItemJnlBatch);
            ItemJournalLine.Validate("Line No.", GetNextItemJournalLineNo(ItemJnlTemplate, ItemJnlBatch));
            ItemJournalLine.Validate("Posting Date", WorkDate());
            ItemJournalLine.Validate("Item No.", Item."No.");
            ItemJournalLine.Validate("Document No.", NextDocNo);
            ItemJournalLine.Validate("Location Code", LocationCode);
            ItemJournalLine.Validate("Entry Type", QtyDifference > 0 ? ItemJournalLine."Entry Type"::"Positive Adjmt." : ItemJournalLine."Entry Type"::"Negative Adjmt.");
            ItemJournalLine.Validate(Quantity, Abs(QtyDifference));
            ItemJournalLine.Insert(true);
        end;

        exit(true);
    end;

    local procedure GetCurrentInventory(ItemNo: Code[20]; LocationCode: Code[10]): Decimal
    var
        ItemLedgerEntry: Record "Item Ledger Entry";
    begin
        ItemLedgerEntry.SetRange("Item No.", ItemNo);
        ItemLedgerEntry.SetRange("Location Code", LocationCode);
        ItemLedgerEntry.CalcSums("Remaining Quantity");
        exit(ItemLedgerEntry."Remaining Quantity");
    end;

    local procedure PostItemJournalBatch(var ValidationMessage: Text[2048])
    var
        ItemJnlLine: Record "Item Journal Line";
        ItemJnlPostBatch: Codeunit "Item Jnl.-Post Batch";
        Template: Code[10];
        Batch: Code[10];
        LocationCode: Code[10];
    begin
        GetInventoryJournalSetup(Template, Batch, ValidationMessage, LocationCode);

        ItemJnlLine.SetRange("Journal Template Name", Template);
        ItemJnlLine.SetRange("Journal Batch Name", Batch);

        if ItemJnlLine.IsEmpty() then
            exit;

        ItemJnlLine.FindSet();
        ItemJnlPostBatch.Run(ItemJnlLine);
    end;

    local procedure GetInventoryJournalSetup(var Template: Code[10]; var Batch: Code[10]; var ValidationMessage: Text[2048]; var LocationCode: Code[10]): Boolean
    var
        ConnectorSetup: Record "Connector Setup";
    begin
        ConnectorSetup.Get();

        if ConnectorSetup."Inventory Adjustment Template" = '' then begin
            ValidationMessage := 'Inventory Adjustment Template not configured.';
            exit(false);
        end;

        if ConnectorSetup."Inventory Adjustment Batch" = '' then begin
            ValidationMessage := 'Inventory Adjustment Batch not configured.';
            exit(false);
        end;
        //Additional check
        /*
        if ConnectorSetup."BC Location Code" = '' then begin
            ValidationMessage := 'BC Location Code not configured.';
            exit(false);
        end;
        */
        Template := ConnectorSetup."Inventory Adjustment Template";
        Batch := ConnectorSetup."Inventory Adjustment Batch";
        LocationCode := ConnectorSetup."BC Location Code";
        exit(true);
    end;

    local procedure GetInventoryAutoPost(): Boolean
    var
        ConnectorSetup: Record "Connector Setup";
    begin
        ConnectorSetup.Get();
        exit(ConnectorSetup."Enabled Automatic Posting");
    end;

    local procedure GetNextItemJournalLineNo(JournalTemplateName: Code[10]; JournalBatchName: Code[10]): Integer
    var
        ItemJournalLine: Record "Item Journal Line";
    begin
        ItemJournalLine.Reset();
        ItemJournalLine.SetRange("Journal Template Name", JournalTemplateName);
        ItemJournalLine.SetRange("Journal Batch Name", JournalBatchName);
        if ItemJournalLine.FindLast() then
            exit(ItemJournalLine."Line No." + 10000);

        exit(10000);
    end;













}