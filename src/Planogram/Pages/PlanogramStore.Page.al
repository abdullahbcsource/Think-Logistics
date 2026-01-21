namespace Qixas.Planogram.Utilities;

page 66125 "Planogram Store"
{
    PageType = Document;
    SourceTable = "Planogram Header";
    Caption = 'Planogram Store';
    ApplicationArea = All;
    UsageCategory = Documents;

    layout
    {
        area(content)
        {
            group(General)
            {
                Editable = false;
                field("Code"; Rec."Code") { ToolTip = 'Specifies the code of the planogram.'; }
                field("Description"; Rec."Description") { ToolTip = 'Specifies the description of the planogram.'; }
                field("Effective Date"; Rec."Effective Date") { ToolTip = 'Specifies the effective date of the planogram.'; }
                field("Status"; Rec."Status") { ToolTip = 'Specifies the status of the planogram.'; }
            }
            group(Filters)
            {
                Caption = 'Filters';
                field("Item Category Filter"; Rec."Item Category Filter")
                {
                    ToolTip = 'Filter to limit the planogram to a specific item category. Leave blank to show all categories.';

                    trigger OnValidate()
                    begin
                        UpdateLinesFilter();
                    end;
                }
            }

            part(Lines; "Planogram Store Lines")
            {
                SubPageLink = "Planogram Code" = field(Code);
            }
        }
    }

    actions
    {
        area(processing)
        {
            action(ClearCategoryFilter)
            {
                Caption = 'Clear Category Filter';
                Image = ClearFilter;
                ToolTip = 'Clears the item category filter to show all categories';
                ApplicationArea = All;
                Promoted = true;
                PromotedCategory = Process;

                trigger OnAction()
                begin
                    Rec."Item Category Filter" := '';
                    Rec.Modify(true);
                    UpdateLinesFilter();
                end;
            }
            action(PrintLabels)
            {
                Caption = 'Print Labels';
                Image = Print;
                ToolTip = 'Print labels for the planogram lines.';
                ApplicationArea = All;
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;

                trigger OnAction()
                var
                    PlanogramLine: Record "Planogram Line";
                    LabelReport: Report "Planogram Label Print";
                begin
                    PlanogramLine.SetRange("Planogram Code", Rec.Code);
                    PlanogramLine.SetRange("Store No.", UserStoreNo);
                    PlanogramLine.SetRange("Print Label", true);

                    if Rec."Item Category Filter" <> '' then
                        PlanogramLine.SetRange("Item Category Code", Rec."Item Category Filter");

                    LabelReport.SetTableView(PlanogramLine);
                    LabelReport.RunModal();
                end;
            }
        }
    }

    var
        UserStoreNo: Code[20];

    trigger OnOpenPage()
    begin
        GetUserStore();
    end;

    trigger OnAfterGetRecord()
    begin
        UpdateLinesFilter();
    end;

    local procedure GetUserStore()
    var
        LSCRetailUser: Record "LSC Retail User";
    begin
        if LSCRetailUser.Get(UserId) then
            UserStoreNo := LSCRetailUser."Store No."
        else
            UserStoreNo := '';
    end;

    local procedure UpdateLinesFilter()
    var
        PlanogramLine: Record "Planogram Line";
    begin
        PlanogramLine.Reset();
        PlanogramLine.SetRange("Planogram Code", Rec.Code);

        // Always filter by user's store
        if UserStoreNo <> '' then
            PlanogramLine.SetRange("Store No.", UserStoreNo);

        if Rec."Item Category Filter" <> '' then
            PlanogramLine.SetRange("Item Category Code", Rec."Item Category Filter");

        CurrPage.Lines.Page.SetTableView(PlanogramLine);
        CurrPage.Lines.Page.Update(false);
    end;
}
