namespace Qixas.TL.Integrtion;

using Microsoft.Inventory.Transfer;

tableextension 66107 "Transfer Lines" extends "Transfer Line"
{
    fields
    {
        field(66100; "Synced with Warehouse"; Boolean)
        {
            DataClassification = CustomerContent;
        }
        field(66101; "Shipped from Warehouse"; Boolean)
        {
            DataClassification = CustomerContent;
        }
    }
}