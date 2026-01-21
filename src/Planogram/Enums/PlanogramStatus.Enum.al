namespace Qixas.Planogram.Utilities;
enum 66100 "Planogram Status"
{
    Extensible = true;

    value(0; Draft)
    {
        Caption = 'Draft';
    }
    value(1; Released)
    {
        Caption = 'Released';
    }
    value(2; Archived)
    {
        Caption = 'Archived';
    }
}
