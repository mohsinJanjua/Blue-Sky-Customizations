namespace BSC.Contoso.Integration.Carrier;

page 76501 "BSC Carrier API Key Dialog"
{
    PageType = StandardDialog;
    Caption = 'Set Carrier API Key';
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(ApiKeyInput; this.ApiKeyInput)
            {
                Caption = 'API Key';
                ToolTip = 'Specifies the API key that the carrier issued to Contoso.';
                ExtendedDatatype = Masked;
            }
        }
    }

    var
        [NonDebuggable]
        ApiKeyInput: Text;

    /// <summary>
    /// Returns the entered API key as a secret.
    /// </summary>
    /// <returns>The API key.</returns>
    [NonDebuggable]
    procedure GetApiKey(): SecretText
    begin
        exit(this.ApiKeyInput);
    end;
}
