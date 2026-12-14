let
    FolderPath = "C:\power-query\raw",   // change to your folder

    CleanFile = (content as binary) as table =>
    let
        Raw = Csv.Document(content, [Delimiter = ",", Encoding = 65001, QuoteStyle = QuoteStyle.Csv]),
        // skip title rows until the header row
        FromHeader = Table.Skip(Raw, each not Text.Contains(Text.Lower([Column1]), "order")),
        Promoted = Table.PromoteHeaders(FromHeader, [PromoteAllScalars = true]),
        Renamed = Table.RenameColumns(Promoted, {
            {"Order ID", "OrderID"}, {"order_id", "OrderID"},
            {"Order Date", "Date"}, {"order_date", "Date"},
            {"region", "Region"}, {"Area", "Region"},
            {"product", "Product"}, {"Item", "Product"},
            {"amount", "Amount"}, {"Value", "Amount"}}, MissingField.Ignore)
    in
        Renamed,

    Source = Folder.Files(FolderPath),
    CsvOnly = Table.SelectRows(Source, each Text.Lower([Extension]) = ".csv"),
    Combined = Table.Combine(List.Transform(CsvOnly[Content], CleanFile)),
    NoBlankRows = Table.SelectRows(Combined, each Text.Trim([OrderID]) <> ""),
    Trimmed = Table.TransformColumns(NoBlankRows, {
        {"Region", each if Text.Trim(_) = "" then "Unknown" else Text.Proper(Text.Trim(_)), type text},
        {"Product", each Text.Proper(Text.Trim(_)), type text},
        {"Amount", each Text.Select(_, {"0".."9", "."}), type text}}),
    Typed = Table.TransformColumnTypes(Trimmed,
        {{"OrderID", Int64.Type}, {"Date", type date}, {"Amount", type number}}, "en-GB"),
    HasAmount = Table.SelectRows(Typed, each [Amount] <> null),
    Unique = Table.Distinct(HasAmount, {"OrderID"}),
    Sorted = Table.Sort(Unique, {{"Date", Order.Ascending}})
in
    Sorted
