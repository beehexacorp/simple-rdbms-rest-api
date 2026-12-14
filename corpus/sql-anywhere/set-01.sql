-- fixture sql-anywhere-06b3d8bbd309a059a879
SELECT * FROM TINVOICE WHERE INVOICE >= '{{ fixture_value }}' ORDER BY INVOICE DESC

-- fixture sql-anywhere-10c513f8f43173884cca
SELECT * FROM WTRANS WHERE INVOICE >= '{{ fixture_value }}' ORDER BY INVOICE DESC

-- fixture sql-anywhere-334cd9f1e9cf97fc7204
SELECT TOP 2 START AT 3 * FROM CUSTOMER ORDER BY CUCD

-- fixture sql-anywhere-3f168135dd590b7d63eb
SELECT * FROM TTRANS WHERE INVOICE >= '{{ fixture_value }}' ORDER BY INVOICE DESC

-- fixture sql-anywhere-44fef9eaec07eb1811b5
SELECT * FROM WINVOICE WHERE INVOICE >= '{{ fixture_value }}' ORDER BY INVOICE DESC

-- fixture sql-anywhere-4e5cabaf4c18b2ebe076
SELECT TOP 2 START AT 3 * FROM INV ORDER BY PARTNO

-- fixture sql-anywhere-a4481fb9d749385f187f
SELECT TOP 2 START AT 3 * FROM WINVOICE ORDER BY INVOICE

-- fixture sql-anywhere-e15d7deae41b40bcb6b9
SELECT TOP 2 START AT 3 * FROM TTRANS ORDER BY INVOICE

-- fixture sql-anywhere-ece1d9912bd8303b9e7a
SELECT TOP 2 START AT 3 * FROM TINVOICE ORDER BY INVOICE

-- fixture sql-anywhere-ee4e07fbf7263c1731dc
SELECT TOP 2 START AT 3 * FROM WTRANS ORDER BY INVOICE

