namespace Qixas.TL.Integrtion;

using Microsoft.Inventory.Location;
using Microsoft.Inventory.Journal;
table 66100 "Connector Setup"
{
    Caption = 'Connector Setup';
    DataClassification = EndUserPseudonymousIdentifiers;

    fields
    {
        field(1; "Primary Key"; Code[10])
        {
            Caption = 'Primary Key';
        }
        field(2; "Login"; Text[500])
        {
            Caption = 'Login';
        }
        field(3; "Password"; Text[1024])
        {
            Caption = 'Password';
        }
        field(4; "Access Token URL"; Text[200])
        {
            Caption = 'Access Token URL';
        }
        field(5; "Access Token"; Text[2048])
        {
            Caption = 'Access Token';
        }
        field(6; "Access Token Created On"; DateTime)
        {
            Caption = 'Access Token Created On';
        }
        field(7; "Access Token Expires On"; DateTime)
        {
            Caption = 'Access Token Expires On';
        }
        field(8; "Base URL"; Text[250])
        {
            Caption = 'Base URL';
        }
        field(9; "Store Code"; Text[20])
        {
            Caption = 'Store Code';
        }
        field(10; "Inventory Endpoint"; Text[250])
        {
            Caption = 'Inventory Endpoint';
        }
        field(11; "Sales/Transfer Endpoint"; Text[250])
        {
            Caption = 'Sales/Transfer Endpoint';
        }
        field(12; "Purchase Endpoint"; Text[250])
        {
            Caption = 'Purchase Endpoint';
        }
        field(13; "Warehouse Code"; Code[20])
        {
            Caption = 'Warehouse Code';
        }
        field(14; "BC Location Code"; Code[10])
        {
            Caption = 'BC Location Code';
            TableRelation = Location.Code;
        }
        field(15; "Inventory Adjustment Template"; Code[10])
        {
            Caption = 'Inventory Adjustment Template';
            TableRelation = "Item Journal Template".Name;
        }
        field(16; "Inventory Adjustment Batch"; Code[10])
        {
            Caption = 'Inventory Adjustment Batch Name';
            TableRelation = "Item Journal Batch".Name WHERE("Journal Template Name" = FIELD("Inventory Adjustment Template"));
        }
        field(17; "Enabled Automatic Posting"; Boolean)
        {
            Caption = 'Enabled Automatic Posting';

        }

    }

    keys
    {
        key(PK; "Primary Key")
        {
            Clustered = true;
        }
    }
    procedure CheckSetup()
    begin
        Rec.TestField("Login");
        Rec.TestField("Password");
        Rec.TestField("Base URL");
        Rec.TestField("Access Token URL");
        Rec.TestField("Base URL");
    end;
}
