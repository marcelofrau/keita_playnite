$ErrorActionPreference = 'Stop'
$theme = Join-Path $PSScriptRoot '..\theme'
$files = Get-ChildItem $theme -Filter '*.xaml' -Recurse
foreach ($file in $files) {
    [xml]$document = Get-Content -LiteralPath $file.FullName -Raw
    if ($document.DocumentElement.LocalName -ne 'ResourceDictionary') {
        throw "Invalid resource dictionary: $($file.FullName)"
    }
}

$overview = Get-Content (Join-Path $theme 'Views\GridViewGameOverview.xaml') -Raw
$grid = Get-Content (Join-Path $theme 'Views\LibraryGridView.xaml') -Raw
$required = @(
    'PART_ImageCover', 'PART_ImageIcon', 'PART_TextDisplayName',
    'PART_ButtonPlayAction', 'PART_ButtonContextAction', 'PART_ButtonMoreActions',
    'PART_ButtonEditGame', 'PART_ScrollViewHost', 'PART_ElemDescription',
    'PART_HtmlDescription', 'PART_ElemNotes', 'PART_TextNotes',
    'PART_ElemPlayTime', 'PART_ElemPlatform', 'PART_ElemLinks'
)
foreach ($name in $required) {
    if (-not $overview.Contains($name)) {
        throw "Missing game overview part: $name"
    }
}
[xml]$overviewXml = $overview
$cover = $overviewXml.SelectSingleNode('//*[@Name="PART_ImageCover"]')
$actions = $overviewXml.SelectSingleNode('//*[@Name="PART_ButtonPlayAction"]')
$artworkColumn = $cover.ParentNode
$actionRow = $actions.SelectSingleNode('ancestor::*[local-name()="StackPanel"][1]')
if ($cover.MaxWidth -ne '200' -or $cover.MaxHeight -ne '280' -or
    $cover.Stretch -ne 'Uniform' -or $cover.HorizontalAlignment -ne 'Center' -or
    $cover.VerticalAlignment -ne 'Center' -or $artworkColumn.LocalName -ne 'Grid' -or
    $actionRow.ParentNode -ne $artworkColumn -or $actionRow.GetAttribute('Grid.Row') -ne '1' -or
    $actionRow.Width -ne '200' -or $actionRow.HorizontalAlignment -ne 'Center' -or
    $artworkColumn.SelectSingleNode('./*[local-name()="Grid.RowDefinitions"]/*[local-name()="RowDefinition"][1]').Height -ne '*' -or
    $artworkColumn.SelectSingleNode('.//*[local-name()="ScrollViewer"]')) {
    throw 'Cover must fit the available space above bottom-aligned actions.'
}
$artworkGrid = $artworkColumn.ParentNode
$firstColumn = $artworkGrid.SelectSingleNode('./*[local-name()="Grid.ColumnDefinitions"]/*[local-name()="ColumnDefinition"][1]')
if ($firstColumn.Width -ne '225' -or $artworkColumn.Margin -ne '0,0,12,0') {
    throw 'Artwork column dimensions are incorrect.'
}
$metadataColumn = $artworkGrid.SelectSingleNode('./*[local-name()="Grid.ColumnDefinitions"]/*[local-name()="ColumnDefinition"][2]')
if ($metadataColumn.MaxWidth -ne '850' -or
    $overviewXml.SelectSingleNode('//*[local-name()="Style" and @TargetType="Label"]/*[local-name()="Setter" and @Property="Margin"]').Value -ne '0,2,6,2') {
    throw 'Metadata column should stay compact without losing its two subcolumns.'
}
if ($overviewXml.SelectNodes('//*[local-name()="GridEx"]').Count -ne 2) {
    throw 'Metadata must contain two subcolumns.'
}
$links = $overviewXml.SelectSingleNode('//*[@Name="PART_ItemsLinks"]')
$linksLabel = $overviewXml.SelectSingleNode('//*[@Name="PART_ElemLinks"]')
if (-not $links -or -not $linksLabel -or $links.ParentNode -ne $linksLabel.ParentNode -or
    $links.ParentNode.LocalName -ne 'Grid' -or $links.GetAttribute('Grid.Column') -ne '1' -or
    $links.ParentNode.ParentNode.LocalName -ne 'StackPanel') {
    throw 'Links must remain clickable in a full-width metadata row.'
}
$installFolder = $overviewXml.SelectSingleNode('//*[@Name="PART_ButtonInstallDirectory"]')
$installText = $installFolder.SelectSingleNode('./*[local-name()="Button.Template"]/*[local-name()="ControlTemplate"]/*[local-name()="TextBlock"]')
if (-not $installText -or $installText.TextTrimming -ne 'CharacterEllipsis' -or
    $installText.TextWrapping -ne 'NoWrap' -or
    $installFolder.GetAttribute('ToolTip') -notmatch 'Content' -or
    $installFolder.GetAttribute('AutomationProperties.Name') -notmatch 'Content') {
    throw 'Install folder must truncate only its visible text and retain the complete path in its tooltip.'
}
$title = $overviewXml.SelectSingleNode('//*[@Name="PART_TextDisplayName"]')
$close = $overviewXml.SelectSingleNode('//*[local-name()="Button" and @ToolTip="Close game details"]')
if (-not $close -or $title.ParentNode -ne $close.ParentNode -or $title.FontWeight -ne 'SemiBold' -or
    $close.Width -ne '22' -or $close.Height -ne '22') {
    throw 'Title and square close button must share the details header.'
}
foreach ($name in @('PART_ButtonPlayAction', 'PART_ButtonMoreActions')) {
    $button = $overviewXml.SelectSingleNode("//*[@Name='$name']")
    if (-not $button.SelectSingleNode('./*[local-name()="Button.ContentTemplate"]') -or
        -not $button.GetAttribute('ToolTip')) {
        throw "Icon button needs a content template and tooltip: $name"
    }
}
foreach ($name in @('PART_ControlGameView', 'PART_ListGames', 'PART_SliderZoom')) {
    if (-not $grid.Contains($name)) {
        throw "Missing grid part: $name"
    }
}
if ($grid -notmatch 'DockPanel.Dock="Bottom" Height="360"' -or $grid.Contains('ExpandDetails')) {
    throw 'The fixed-height bottom panel is missing or still has an expand control.'
}
$itemsStyle = $overviewXml.SelectSingleNode('//*[local-name()="StackPanel.Resources"]/*[local-name()="Style" and @TargetType="ItemsControl"]')
if (-not $itemsStyle.SelectSingleNode('.//*[local-name()="WrapPanel"]') -or
    -not $itemsStyle.SelectSingleNode('.//*[@Property="AlternationCount" and @Value="2147483647"]')) {
    throw 'Metadata items must wrap and expose their item positions.'
}
$propertyButton = Get-Content (Join-Path $theme 'DerivedStyles\PropertyItemButton.xaml') -Raw
if ($propertyButton -notmatch 'ItemsControl.AlternationIndex' -or
    $propertyButton -notmatch 'Text=","') {
    throw 'Metadata item separators are missing.'
}
$detailsView = Get-Content (Join-Path $theme 'Views\LibraryDetailsView.xaml') -Raw
if ($detailsView -notmatch 'DockPanel Background="#293226"' -or
    $detailsView -notmatch 'PART_ListGames' -or
    $detailsView -notmatch 'PART_ControlGameView') {
    throw 'Details view background or required controls are missing.'
}
$sidebar = Get-Content (Join-Path $theme 'Views\Sidebar.xaml') -Raw
$window = Get-Content (Join-Path $theme 'DerivedStyles\StandardWindowStyle.xaml') -Raw
if ($sidebar -notmatch 'Background="#53634B"' -or
    $window -notmatch 'Background="#53634B" Height="25"' -or
    $window -notmatch 'IsHitTestVisible="False"' -or
    $window -notmatch 'PART_ButtonClose') {
    throw 'Sidebar or standard window title bar styling is missing.'
}
[xml]$constants = Get-Content (Join-Path $theme 'Constants.xaml') -Raw
$radius = $constants.SelectSingleNode('//*[@*[local-name()="Key" and .="ControlCornerRadius"]]')
if (-not $radius -or $radius.InnerText -ne '3') {
    throw 'Shared control corner radius must be 3.'
}
$popup = $constants.SelectSingleNode('//*[@*[local-name()="Key" and .="PopupBackgroundBrush"]]')
if (-not $popup -or $popup.Opacity -ne '0.93' -or $popup.Color -ne '#343D2F') {
    throw 'Popup background must use the intended color and opacity.'
}
$shadow = $constants.SelectSingleNode('//*[@*[local-name()="Key" and .="PopupShadow"]]')
if (-not $shadow -or $shadow.BlurRadius -ne '8' -or $shadow.ShadowDepth -ne '2' -or $shadow.Opacity -ne '0.65') {
    throw 'Popup shadow resource is missing or has unexpected bounds.'
}
foreach ($path in @(
    'DefaultControls\ComboBox.xaml', 'DefaultControls\ContextMenu.xaml',
    'DefaultControls\Menu.xaml', 'CustomControls\ComboBoxList.xaml',
    'CustomControls\FilterSelectionBox.xaml', 'CustomControls\GameMenu.xaml',
    'CustomControls\GameGroupMenu.xaml', 'CustomControls\TrayContextMenu.xaml',
    'Views\TopPanel.xaml'
)) {
    $content = Get-Content (Join-Path $theme $path) -Raw
    if ($content -notmatch 'Margin="10" CornerRadius="3" Effect="\{DynamicResource PopupShadow\}"') {
        throw "Popup shadow, rounded corners or clearance missing: $path"
    }
}
$notifications = Get-Content (Join-Path $theme 'Views\NotificationPanel.xaml') -Raw
if ($notifications -notmatch 'DockPanel Background="#343D2F"') {
    throw 'Notification panel must retain its opaque background.'
}
Write-Output "Validated $($files.Count) resource dictionaries and grid template parts."
