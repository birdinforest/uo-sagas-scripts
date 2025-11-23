-- Get the serial of the gump containing the text 'Welcome'
gumpSerial = Gumps.GetByText('Amount:')
if gumpSerial ~= 0 then
    Messages.Print('Gump found with serial: ' .. gumpSerial)
else
    Messages.Print('Gump not found')
end