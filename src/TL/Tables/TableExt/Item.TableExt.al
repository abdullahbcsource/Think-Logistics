namespace Qixas.TL.Integrtion;

using Microsoft.Inventory.Item;
tableextension 66100 "Item" extends Item
{
    fields
    {
        field(66100; "Synced with Warehouse"; Boolean)
        {
            DataClassification = CustomerContent;
        }
        field(66101; "Synced Time"; DateTime)
        {
            DataClassification = CustomerContent;
        }
        field(66102; "TL ID"; Text[50])
        {
            DataClassification = CustomerContent;
        }
    }
    procedure GetBySystemIdOrTLID(TLID: Text): Boolean
    var
        Item: Record Item;
    begin
        Item.SetRange("TL ID", TLID);
        if Item.FindFirst() then begin
            Rec := Item;
            exit(true);
        end;
        exit(false);
    end;
}