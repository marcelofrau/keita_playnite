$ErrorActionPreference = 'Stop'
if ([Threading.Thread]::CurrentThread.ApartmentState -ne 'STA') {
    throw 'Run this test in an STA PowerShell process.'
}
Add-Type -AssemblyName PresentationFramework
Add-Type -AssemblyName PresentationCore

$app = [Windows.Application]::new()
$path = Join-Path $PSScriptRoot '..\theme\DerivedStyles\PropertyItemButton.xaml'
$xaml = (Get-Content $path -Raw).Replace(', Converter={StaticResource ObjectToStringConverter}', '')
$dictionary = [Windows.Markup.XamlReader]::Parse($xaml)
$app.Resources.MergedDictionaries.Add($dictionary)

$templateXaml = @'
<DataTemplate xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation">
  <Button Content="{Binding}" Style="{StaticResource PropertyItemButton}" />
</DataTemplate>
'@
$itemTemplate = [Windows.Markup.XamlReader]::Parse($templateXaml)
$panelXaml = @'
<ItemsPanelTemplate xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation">
  <WrapPanel />
</ItemsPanelTemplate>
'@
$itemsPanel = [Windows.Markup.XamlReader]::Parse($panelXaml)

function Get-VisualDescendants($element) {
    for ($i = 0; $i -lt [Windows.Media.VisualTreeHelper]::GetChildrenCount($element); $i++) {
        $child = [Windows.Media.VisualTreeHelper]::GetChild($element, $i)
        $child
        Get-VisualDescendants $child
    }
}

foreach ($count in @(0, 1, 3)) {
    $list = [Windows.Controls.ItemsControl]::new()
    $list.AlternationCount = [int]::MaxValue
    $list.ItemTemplate = $itemTemplate
    $list.ItemsPanel = $itemsPanel
    for ($i = 0; $i -lt $count; $i++) {
        [void]$list.Items.Add("Item $i")
    }
    $parameters = [Windows.Interop.HwndSourceParameters]::new('Metadata test', 500, 500)
    $source = [Windows.Interop.HwndSource]::new($parameters)
    $source.RootVisual = $list
    $list.Measure([Windows.Size]::new(500, 500))
    $list.Arrange([Windows.Rect]::new(0, 0, 500, 500))
    $list.UpdateLayout()
    $separators = @(Get-VisualDescendants $list | Where-Object {
        $_ -is [Windows.Controls.TextBlock] -and $_.Text -ceq ',' -and
        $_.Visibility -eq [Windows.Visibility]::Visible
    })
    $expected = [Math]::Max(0, $count - 1)
    $source.Dispose()
    if ($separators.Count -ne $expected) {
        throw "Expected $expected visible separators for $count items, got $($separators.Count)."
    }
}
Write-Output 'WPF metadata separator checks passed for zero, one and three items.'
