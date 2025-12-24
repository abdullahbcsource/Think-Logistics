namespace BusinessUp.TL.Integrtion;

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
}