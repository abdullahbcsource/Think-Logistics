namespace Qixas.Planogram.Utilities;

report 66130 "Planogram Label Print"
{
    Caption = 'Planogram Label Printing';
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    DefaultLayout = RDLC;
    RDLCLayout = '.\src\Planogram\Reports\Layouts\PlanogramLabelPrint.rdlc';

    dataset
    {
        dataitem(PlanogramHeader; "Planogram Header")
        {
            DataItemTableView = sorting(Code);
            RequestFilterFields = Code;

            column(PlanogramCode; Code) { }
            column(PlanogramDescription; Description) { }
            column(EffectiveDate; "Effective Date") { }
            column(StoreFilter; "Store Filter") { }

            dataitem(PlanogramLine; "Planogram Line")
            {
                DataItemLink = "Planogram Code" = field(Code);
                DataItemTableView =
                    SORTING("Planogram Code", "Store No.", "Sequence", "Line No.")
                    WHERE("Print Label" = CONST(true));

                // === Data Columns ===
                column(StoreNo; "Store No.") { }
                column(Sequence; Sequence) { }
                column(LineNo; "Line No.") { }

                column(Barcode; Barcode) { }
                column(SKU; SKU) { }
                column(RetailPrice; "Retail Price") { }
                column(ProductDescription; "Product Description") { }
                column(Category; Category) { }
                column(CategoryDescription; "Category Description") { }
                column(Size; Size) { }

                // === Calculated Layout Columns ===
                column(LabelIndexCol; LabelIndex) { }
                column(PageGroupCol; PageGroup) { }
                column(RowNoCol; RowNo) { }
                column(ColumnNoCol; ColumnNo) { }

                trigger OnPreDataItem()
                begin
                    // Apply Store Filter from header (single-store Phase 1)
                    if PlanogramHeader."Store Filter" <> '' then
                        SetRange("Store No.", PlanogramHeader."Store Filter");

                    ClearCounters();
                end;

                trigger OnAfterGetRecord()
                begin
                    ValidatePrintableLine(PlanogramLine);
                    HandleStoreChange(PlanogramLine);
                    CalculateLabelPosition();
                end;
            }
        }
    }

    requestpage
    {
        SaveValues = true;
        layout
        {
            area(content)
            {

                group(Options)
                {
                    Caption = 'Options';
                    // Reserved for future use (label size, preview, etc.)
                }
            }
        }
    }




    var
        // Counters
        LabelIndex: Integer;
        PageGroup: Integer;
        RowNo: Integer;
        ColumnNo: Integer;
        PrevStoreNo: Code[20];
        PrevSequence: Decimal;
        DuplicateSequenceDetected: Boolean;
        StoreMissingErr: Label 'Store No. is missing on line %1.', Comment = '%1=Error message for missing store number';
        SequenceMissingErr: Label 'Sequence must be greater than zero on line %1.', Comment = '%1=Error message for missing sequence';
        IdentifierMissingErr: Label 'Barcode or SKU must be filled in on line %1.', Comment = '%1=Error message for missing identifier';
        DuplicateSequenceWarn: Label 'Duplicate sequence values detected for Store %1. Line No. is used as a tie-breaker.', Comment = '%1=Warning message for duplicate sequences';

    // ============================
    // Validation & Logic
    // ============================

    local procedure ClearCounters()
    begin
        LabelIndex := 0;
        PageGroup := 0;
        RowNo := 0;
        ColumnNo := 0;
        PrevStoreNo := '';
        PrevSequence := 0;
        DuplicateSequenceDetected := false;
    end;

    local procedure ValidatePrintableLine(PlanogramLine: Record "Planogram Line")
    begin
        if PlanogramLine."Store No." = '' then
            Error(StoreMissingErr, PlanogramLine."Line No.");

        if PlanogramLine.Sequence <= 0 then
            Error(SequenceMissingErr, PlanogramLine."Line No.");

        if (PlanogramLine.Barcode = '') and (PlanogramLine.SKU = '') then
            Error(IdentifierMissingErr, PlanogramLine."Line No.");
    end;

    local procedure HandleStoreChange(PlanogramLine: Record "Planogram Line")
    begin
        if PlanogramLine."Store No." <> PrevStoreNo then begin
            // New store → reset counters
            if DuplicateSequenceDetected then
                Message(DuplicateSequenceWarn, PrevStoreNo);

            LabelIndex := 0;
            PrevSequence := 0;
            DuplicateSequenceDetected := false;
            PrevStoreNo := PlanogramLine."Store No.";
        end;

        if PlanogramLine.Sequence = PrevSequence then
            DuplicateSequenceDetected := true;

        PrevSequence := PlanogramLine.Sequence;
    end;

    local procedure CalculateLabelPosition()
    begin
        // 7 rows × 6 columns = 42 labels per page
        LabelIndex += 1;

        PageGroup := (LabelIndex - 1) DIV 42;
        RowNo := ((LabelIndex - 1) MOD 42) DIV 6;
        ColumnNo := (LabelIndex - 1) MOD 6;
    end;
}
