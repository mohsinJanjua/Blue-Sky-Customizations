namespace BSC.Contoso.Sales.Freight;

page 75000 "BSC Freight Setup"
{
    PageType = Card;
    Caption = 'Freight Setup';
    SourceTable = "BSC Freight Setup";
    ApplicationArea = All;
    UsageCategory = Administration;
    AdditionalSearchTerms = 'pallet freight, freight rate, Contoso freight';
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(General)
            {
                Caption = 'General';

                field(Enabled; Rec.Enabled)
                {
                }
            }
            group(Pallets)
            {
                Caption = 'Pallets';

                field("Units per Pallet"; Rec."Units per Pallet")
                {
                    Importance = Promoted;
                }
                field("Rate per Pallet (LCY)"; Rec."Rate per Pallet (LCY)")
                {
                    Importance = Promoted;
                }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.InsertIfNotExists();
    end;
}
