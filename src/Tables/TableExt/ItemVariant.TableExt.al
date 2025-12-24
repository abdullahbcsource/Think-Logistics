namespace BusinessUp.TL.Integrtion;

using Microsoft.Inventory.Item;
tableextension 66101 "Item Variant" extends "Item Variant"
{
    fields
    {
        // Add changes to table fields here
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