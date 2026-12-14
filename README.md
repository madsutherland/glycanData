# glycanData
This biochemistry package is under development. The glycanData package allows users to build Molecule[]'s of carbohydrates containing all SNFG monosaccharides, and in service of that, glycanData encodes the SNFG monosaccharides as Molecules. 

## Status
This package is in early development and testing. It is not yet a Paclet.

## Requirements
Tested in 15.0.1 for Mac OS X ARM (64-bit). 

## Quickstart/Installation
Copy the glycanData folder to your Wolfram Applications folder. 

Run `Get[FileNameJoin[{$UserBaseDirectory, "Applications", "glycanData", "glycanData.m"}]]`.

For a quick overview of the functions available, run glycanDataHelp[].

## Examples
Make a Reaction SMARTS pattern for a new glycosidic linkage where the acceptor is a hexopyranose at the C2-OH, and the donor is arbitrary.
`makeGlycosidicLinkageSMARTSfromAcceptor@acceptorSMARTSforSNFG["Hexopyranose"]["N-2"]`

Make DGlcp(a1-2)DManp(1-OH):
```ApplyReaction[PatternReaction[hexopyranoseRxnExample], {glycanData`aDGlcp,glycanData`aDManp}, All]```

## Development flag
When Global $glycanDataDev = True, glycanData loads the file glycanDataTestData.m, which contains Associations of SMILES strings of monosaccharide derivatives and disaccharides used to verify correct placement of glycosidic linkages between monosaccharides in reactions overseen by this package.

## Tests
TBA: test report function for a given linkage type.

