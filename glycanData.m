BeginPackage["glycanData`"];

(* Package Author: Dr. Madeleine Sutherland *)
(* LICENSE: Shared for Review purposes only, not for redistribution. *)

monosaccharideNames::usage = "monosaccharideNames[] prints a table of the SNFG style monosaccharide Symbols this package sets to Molecule objects, in columns for Pyranose and Furanose.";
monosaccharideSMILES::usage = "monosaccharideSMILES[] prints a table of the curated isomeric SMILES strings for each monosaccharide, pyranose and furanose where they exist.";
monosaccharideMolecules::usage = "monosaccharideMolecules[] prints a table of MoleculePlot for each monosaccharide pyranose and furanose.";
monosaccharideClasses::usage = "monosaccharideClasses[] prints a list of the structural classes of monosaccharides available for display, currently corresponding to rows of the NIH SNFG Table 1.";
monosaccharideDisplayClass::usage = "monosaccharideDisplayClass[class] displays a formatted table with symbols, SMILES strings and graphics associated with all the residues in the specified class.";
monosaccharideDisplayAll::usage = "monosaccharideDisplayAll[] displays for all classes of residues a formatted table with the symbols, SMILES strings, and associated SNFG graphics.";
makeGlycosidicLinkageSMARTSfromAcceptor::usage = "makeGlycosidicLinkageSMARTSfromAcceptor[acceptor] takes in a SMARTS pattern for an acceptor monosaccharide (defined within the rules for this program) 
and transforms it into a Reaction SMARTS Pattern for the formation of a glycosidic linkage at that acceptor's exposed nucleophile, with aldose or ketose donor.";
(* TODO Error messages to go here *)

$glycanDataVersion = 1.0; 
(* Comment on changes *)

(* This tag is used for Symbols set to Molecules by this package, so glycanData`aDGlcp = a Molecule of alpha-D-glycopyranose. *)
$publicContext = "glycanData`";

(* Types of glycans *)
(* TODO: needs actual data for "example furanose" filled in *)
monosaccharideTypesData = <|
    "Hexose" -> <|
        "SNFG Shape Description" -> "Filled Circle",
        "Abbreviation" -> "Hex",
        "Furanose Forms Possible" -> True,
        "General Pyranose 2D" -> MoleculePlot[Molecule["C(C1C(C(C(C(O1)O)O)O)O)O"]],
        "General Furanose 2D" -> MoleculePlot[Molecule["C(C(C1C(C(C(O1)O)O)O)O)O "]],
        (* These are the SMILES in the respective PubChem pages LINKED FROM THE SNFG PAGE https://www.ncbi.nlm.nih.gov/glycans/snfg.html *)
        (* So far these seem to have every stereocenter except the anomeric C, 
        which may allow me to just make two derivatives from each of these for my library *)
        "SNFG Members PubChem" -> <|
            "D-Glucose (DGlc)" -> MoleculePlot[Molecule["C([C@@H]1[C@H]([C@@H]([C@H](C(O1)O)O)O)O)O"]],
            "D-Mannose (DMan)" -> MoleculePlot[Molecule["C([C@@H]1[C@H]([C@@H]([C@@H](C(O1)O)O)O)O)O"]],
            "D-Galactose (DGal)" -> MoleculePlot[Molecule["C([C@@H]1[C@@H]([C@@H]([C@H](C(O1)O)O)O)O)O"]], 
            "D-Gulose (DGul)" -> MoleculePlot[Molecule["C([C@@H]1[C@@H]([C@H]([C@H](C(O1)O)O)O)O)O"]], 
            "L-Altrose (LAlt)" -> MoleculePlot[Molecule["C([C@H]1[C@@H]([C@@H]([C@H](C(O1)O)O)O)O)O"]], 
            "D-Allose (DAll)" -> MoleculePlot[Molecule["C([C@@H]1[C@H]([C@H]([C@H](C(O1)O)O)O)O)O"]],
            "D-Talose (DTal)" -> MoleculePlot[Molecule["C([C@@H]1[C@@H]([C@@H]([C@@H](C(O1)O)O)O)O)O"]],
            "L-Idose (LIdo)" -> MoleculePlot[Molecule["C([C@H]1[C@H]([C@@H]([C@H](C(O1)O)O)O)O)O"]]
        |>
    |>,
    "N-Acetyl-Hexosamine" -> <|
        "SNFG Shape Description" -> "Filled Square",
        "Abbreviation" -> "HexNAc",
        "Furanose Forms Possible" -> True,
        "General Pyranose 2D" -> MoleculePlot[Molecule["CC(=O)NC1C(C(C(OC1O)CO)O)O"]],
        (* Furanose source: Drew by hand, searched in PubChem by structure, got #18628332, "GlyTouCan:G77461IZ" which matched *)
        "General Furanose 2D" -> MoleculePlot[Molecule["CC(=O)NC1C(C(OC1O)C(CO)O)O"]],
        "SNFG Members PubChem" -> <|
            "N-Acetyl-D-Glucosamine (DGlcNAc)" -> MoleculePlot[Molecule["CC(=O)N[C@@H]1[C@H]([C@@H]([C@H](OC1O)CO)O)O"]],
            "N-Acetyl-D-Mannosamine (DManNAc)" -> MoleculePlot[Molecule["CC(=O)N[C@H]1[C@H]([C@@H]([C@H](OC1O)CO)O)O"]],
            "N-Acetyl-D-Galactosamine (DGalNAc)" -> MoleculePlot[Molecule["CC(=O)N[C@@H]1[C@H]([C@H]([C@H](OC1O)CO)O)O"]],
            "N-Acetyl-D-Gulosamine (DGulNAc)" -> MoleculePlot[Molecule["CC(=O)N[C@@H]1[C@@H]([C@H]([C@H](OC1O)CO)O)O"]],
            "N-Acetyl-L-Altrosamine (LAltNAc)" -> MoleculePlot[Molecule["CC(=O)N[C@@H]1[C@H]([C@H]([C@@H](OC1O)CO)O)O"]],
            "N-Acetyl-D-Allosamine (DAllNAc)" -> MoleculePlot[Molecule["CC(=O)N[C@@H]1[C@@H]([C@@H]([C@H](OC1O)CO)O)O"]],
            "N-Acetyl-D-Talosamine (DTalNAc)" -> MoleculePlot[Molecule["CC(=O)N[C@H]1[C@H]([C@H]([C@H](OC1O)CO)O)O"]],
            "N-Acetyl-L-Idosamine (LIdoNAc)" -> MoleculePlot[Molecule["CC(=O)N[C@@H]1[C@H]([C@@H]([C@@H](OC1O)CO)O)O"]]
        |>
    |>,
    "Hexosamine"  -> <|
        "SNFG Shape Description" -> "Crossed Square",
        "Abbreviation" -> "HexN",
        "Furanose Forms Possible" -> True,
        (* PubChem ID: 739 *)
        "General Pyranose 2D" -> MoleculePlot[Molecule["C(C1C(C(C(C(O1)O)N)O)O)O"]],
        (* Draw Structure Search in PubChem which got no results but they nicely rendered the SMILES string for me: *)
        "General Furanose 2D" -> MoleculePlot[Molecule["C1(C(C(C(O1)(C(C(O[H])([H])[H])(O[H])[H])[H])(O[H])[H])(N([H])[H])[H])(O[H])[H]"]],
        "SNFG Members PubChem" -> <|
            "D-Glucosamine (DGlcN)" -> MoleculePlot[Molecule["C([C@@H]1[C@H]([C@@H]([C@H](C(O1)O)N)O)O)O"]],
            "D-Mannosamine (DManN)" -> MoleculePlot[Molecule["C([C@@H]1[C@H]([C@@H]([C@@H](C(O1)O)N)O)O)O"]],
            "D-Galactosamine (DGalN)" -> MoleculePlot[Molecule["C([C@@H]1[C@@H]([C@@H]([C@H](C(O1)O)N)O)O)O"]],
            "D-Gulosamine (DGulN)" -> MoleculePlot[Molecule["C([C@@H]1[C@@H]([C@H]([C@H](C(O1)O)N)O)O)O"]],
            "L-Altrosamine (LAltN)" -> MoleculePlot[Molecule["C([C@H]1[C@@H]([C@@H]([C@H](C(O1)O)N)O)O)O"]],
            "D-Allosamine (DAllN)" -> MoleculePlot[Molecule["C([C@@H]1[C@H]([C@H]([C@H](C(O1)O)N)O)O)O"]],
            "D-Talosamine (DTalN)" -> MoleculePlot[Molecule["C([C@@H]1[C@@H]([C@@H]([C@@H](C(O1)O)N)O)O)O"]],
            "L-Idosamine (LIdoN)" -> MoleculePlot[Molecule["C([C@H]1[C@H]([C@@H]([C@H](C(O1)O)N)O)O)O"]]
        |>
    |>,
    "Hexuronic Acid" -> <|
        "SNFG Shape Description" -> "Divided Diamond",
        "Abbreviation" -> "HexA",
        "Furanose Forms Possible" -> True,
        (* PubChem ID: 610 *)
        "General Pyranose 2D" -> MoleculePlot[Molecule["C1(C(C(OC(C1O)O)C(=O)O)O)O"]],
        (* Do Later *)
        "General Furanose 2D" -> MoleculePlot[Molecule["C(C(C1C(C(C(O1)O)O)O)O)O"]],
        "SNFG Members PubChem" -> <|
            "D-Glucuronic Acid (DGlcA)" -> MoleculePlot[Molecule["[C@@H]1([C@@H]([C@H](OC([C@@H]1O)O)C(=O)O)O)O"]],
            "D-Mannuronic Acid (DManA)" -> MoleculePlot[Molecule["[C@@H]1([C@@H]([C@H](OC([C@H]1O)O)C(=O)O)O)O"]],
            "D-Galacturonic Acid (DGalA)" -> MoleculePlot[Molecule["[C@@H]1([C@H]([C@H](OC([C@@H]1O)O)C(=O)O)O)O"]],
            "D-Guluronic Acid (DGulA)" -> MoleculePlot[Molecule["[C@H]1([C@H]([C@H](OC([C@@H]1O)O)C(=O)O)O)O"]],
            "L-Altruronic Acid (LAltA)" -> MoleculePlot[Molecule["[C@@H]1([C@H]([C@@H](OC([C@@H]1O)O)C(=O)O)O)O"]],
            "D-Alluronic Acid (DAllA)" -> MoleculePlot[Molecule["[C@H]1([C@@H]([C@H](OC([C@@H]1O)O)C(=O)O)O)O"]],
            "D-Taluronic Acid (DTalA)" -> MoleculePlot[Molecule["[C@@H]1([C@H]([C@H](OC([C@H]1O)O)C(=O)O)O)O"]],
            "L-Iduronic Acid (LIdoA)" -> MoleculePlot[Molecule["[C@@H]1([C@@H]([C@@H](OC([C@@H]1O)O)C(=O)O)O)O"]]
        |>
    |>,
    "Deoxyhexose" -> <|
        "SNFG Shape Description" -> "Filled Triangle",
        "Abbreviation" -> "6d-Hex",
        "Furanose Forms Possible" -> True,
        (* PubChem ID: 840 ; "6-Deoxy-Hexose" *)
        "General Pyranose 2D" -> MoleculePlot[Molecule["CC1C(C(C(C(O1)O)O)O)O"]],
        (* Do soon *)
        "General Furanose 2D" -> MoleculePlot[Molecule["C(C(C1C(C(C(O1)O)O)O)O)O"]],
        "SNFG Members PubChem" -> <|
            "D-Quinovose (DQui)" -> MoleculePlot[Molecule["C[C@@H]1[C@H]([C@@H]([C@H](C(O1)O)O)O)O"]],
            "L-Rhamnose (LRha)" -> MoleculePlot[Molecule["C[C@H]1[C@@H]([C@H]([C@H](C(O1)O)O)O)O"]],
            "6-Deoxy-D-Gulose (6d-DGul)" -> MoleculePlot[Molecule["C[C@@H]1[C@@H]([C@H]([C@H](C(O1)O)O)O)O"]],
            "6-Deoxy-L-Altrose (6d-LAlt)" -> MoleculePlot[Molecule["C[C@H]1[C@@H]([C@@H]([C@H](C(O1)O)O)O)O"]],
            "6-Deoxy-D-Talose (6d-DTal)" -> MoleculePlot[Molecule["C[C@@H]1[C@@H]([C@@H]([C@@H](C(O1)O)O)O)O"]],
            "L-Fucose (LFuc)" -> MoleculePlot[Molecule["C[C@H]1[C@H]([C@H]([C@@H](C(O1)O)O)O)O"]]
        |>
    |>,
    "N-Acetyl-Deoxyhexose" -> <|
        "SNFG Shape Description" -> "Divided Triangle",
        "Abbreviation" -> "6d-HexNAc",
        "Furanose Forms Possible" -> True,
        "General Pyranose 2D" -> MoleculePlot[Molecule["CC1C(C(C(C(O1)O)NC(=O)C)O)O"]],
        (* do soon *)
        "General Furanose 2D" -> MoleculePlot[Molecule["C(C(C1C(C(C(O1)O)O)O)O)O"]],
        "SNFG Members PubChem" -> <|
            "N-Acetyl-D-Quinovosamine (DQuiNAc)" -> MoleculePlot[Molecule["C[C@@H]1[C@H]([C@@H]([C@H](C(O1)O)NC(=O)C)O)O"]],
            "N-Acetyl-L-Rhamnosamine (LRhaNAc)" -> MoleculePlot[Molecule["C[C@H]1[C@@H]([C@H]([C@H](C(O1)O)NC(=O)C)O)O"]],
            "N-Acetyl-6-Deoxy-L-Altrosamine (6d-LAltNAc)" -> MoleculePlot[Molecule["C[C@H]1[C@@H]([C@@H]([C@H](C(O1)O)NC(=O)C)O)O"]],
            "N-Acetyl-6-Deoxy-D-Talosamine (6d-DTalNAc)" -> MoleculePlot[Molecule["C[C@@H]1[C@@H]([C@@H]([C@@H](C(O1)O)NC(=O)C)O)O"]],
            "N-Acetyl-L-Fucosamine (LFucNAc)" -> MoleculePlot[Molecule["C[C@H]1[C@H]([C@H]([C@@H](C(O1)O)NC(=O)C)O)O"]]
        |>
    |>,
    "Di-Deoxyhexose" -> <|
        "SNFG Shape Description" -> "Flat Rectangle",
        "Abbreviation" -> "2,6d-Hex",
        "Furanose Forms Possible" -> True,
        "General Pyranose 2D" -> MoleculePlot[Molecule["CC1C(C(CC(O1)O)O)O"]],
        "General Furanose 2D" -> MoleculePlot[Molecule["C(C(C1C(C(C(O1)O)O)O)O)O "]],
        "SNFG Members PubChem" -> <|
            "D-Olivose (DOli)" -> MoleculePlot[Molecule["C[C@@H]1[C@H]([C@@H](CC(O1)O)O)O"]],
            "D-Tyvelose (DTyv)" -> MoleculePlot[Molecule["C[C@@H]1[C@H](C[C@@H](C(O1)O)O)O"]],
            "D-Avequose (DAbe)" -> MoleculePlot[Molecule["C[C@@H]1[C@@H](C[C@H](C(O1)O)O)O"]],
            "D-Paratose (DPar)" -> MoleculePlot[Molecule["C[C@@H]1[C@H](C[C@H](C(O1)O)O)O"]],
            "D-Digitoxose (DDig)" -> MoleculePlot[Molecule["C[C@@H]1[C@H]([C@H](CC(O1)O)O)O"]],
            "L-Colitose (LCol)" -> MoleculePlot[Molecule["C[C@H]1[C@H](C[C@@H](C(O1)O)O)O"]]
        |>
    |>,
    "Pentose" -> <|
        "SNFG Shape Description" -> "Filled Star",
        "Abbreviation" -> "Pen",
        "Furanose Forms Possible" -> True,
        "General Pyranose 2D" -> MoleculePlot[Molecule["C1C(C(C(C(O1)O)O)O)O"]],
        (* do soon *)
        "General Furanose 2D" -> MoleculePlot[Molecule["C(C(C1C(C(C(O1)O)O)O)O)O"]],
        "SNFG Members PubChem" -> <|
            "L-Arabinose (LAra)" -> MoleculePlot[Molecule["C1[C@@H]([C@@H]([C@H](C(O1)O)O)O)O"]],
            "D-Lyxose (DLyx)" -> MoleculePlot[Molecule["C1[C@H]([C@@H]([C@@H](C(O1)O)O)O)O"]],
            "D-Xylose (DXyl)" -> MoleculePlot[Molecule["C1[C@H]([C@@H]([C@H](C(O1)O)O)O)O"]],
            "D-Ribose (DRib)" -> MoleculePlot[Molecule["C1[C@H]([C@H]([C@H](C(O1)O)O)O)O"]]
        |>
    |>,
    "3d-Nonulosonic Acid" -> <|
        "SNFG Shape Description" -> "Filled Diamond",
        "Abbreviation" -> "3d-Non2ulo-onic",
        "Furanose Forms Possible" -> True,
        "General Pyranose 2D" -> MoleculePlot[Molecule["C1C(C(C(OC1(C(=O)O)O)C(C(CO)O)O)O)O"]],
        (* do soon *)
        "General Furanose 2D" -> MoleculePlot[Molecule["C(C(C1C(C(C(O1)O)O)O)O)O"]],
        "SNFG Members PubChem" -> <|
            "3-Deoxy-D-Glycero-D-Galacto-Nonulosonic acid (Kdn)" -> MoleculePlot[Molecule["C1[C@@H]([C@H]([C@@H](OC1(C(=O)O)O)[C@@H]([C@@H](CO)O)O)O)O"]],
            "N-Acetyl-Neuraminic acid (Neu5Ac)" -> MoleculePlot[Molecule["CC(=O)N[C@@H]1[C@H](CC(O[C@H]1[C@@H]([C@@H](CO)O)O)(C(=O)O)O)O"]],
            "N-Glycolyl-Neuraminic acid (Neu5Gc)" -> MoleculePlot[Molecule["C1[C@@H]([C@H]([C@@H](OC1(C(=O)O)O)[C@@H]([C@@H](CO)O)O)NC(=O)CO)O"]],
            "Neuraminic acid" -> MoleculePlot[Molecule["C1[C@@H]([C@H]([C@@H](OC1(C(=O)O)O)[C@@H]([C@@H](CO)O)O)N)O"]],
            (* Search for basically "Flat Neu" with no stereocenters got me PubChemID 5229254 *)
            "Unspecified Sialic Aci (Sia)" -> MoleculePlot[Molecule["C1(C(C(C(C(O1)(C(=O)O[H])O[H])([H])[H])(O[H])[H])(N([H])[H])[H])(C(C(C(O[H])([H])[H])(O[H])[H])(O[H])[H])[H]"]]
        |>
    |>,
    "3,9d-Nonulosonic Acid" -> <|
        "SNFG Shape Description" -> "Flat Diamond",
        "Abbreviation" -> "3,9d-Non2ulo-onic",
        "Furanose Forms Possible" -> False,
        "General Pyranose 2D" -> MoleculePlot[Molecule["CC(C(C1C(C(CC(O1)(C(=O)O)O)O)N)N)O"]],
        (* do soon *)
        "General Furanose 2D" -> MoleculePlot[Molecule["C(C(C1C(C(C(O1)O)O)O)O)O"]],
        "SNFG Members PubChem" -> <|
            "Pseudaminic acid (LPse)" -> MoleculePlot[Molecule["C[C@@H]([C@@H]([C@H]1[C@H]([C@H](C[C@](O1)(C(=O)O)O)O)N)N)O"]],
            (* Leg: E, #70678967 https://pubchem.ncbi.nlm.nih.gov/compound/Leg *)
            "Legionaminic acid (DLeg)" -> MoleculePlot[Molecule["C[C@H]([C@H]([C@H]1[C@@H]([C@H](C[C@](O1)(C(=O)O)O)O)N)N)O"]],
            "Acinetaminic acid (LAci)" -> MoleculePlot[Molecule["C[C@@H]([C@@H]([C@H]1[C@@H]([C@H](C[C@](O1)(C(=O)O)O)O)N)N)O"]],
            "4-epi-Legionaminic acid (D4eLeg)" -> MoleculePlot[Molecule["C[C@H]([C@H]([C@H]1[C@@H]([C@@H](C[C@](O1)(C(=O)O)O)O)N)N)O"]]
        |>
    |>,
    "Special" -> <|
        "SNFG Shape Description" -> "Flat Hexagon",
        "Abbreviation" -> "SpecialMix",
        "Furanose Forms Possible" -> True,
        "SNFG Members PubChem" -> <|
            "D-Bacillosamine (DBac)" ->  MoleculePlot[Molecule["C[C@@H]1[C@H]([C@@H]([C@H](C(O1)O)N)O)N"]],
            "L-Glycero-D-Manno-Heptose (LDmanHep)" ->  MoleculePlot[Molecule["C([C@@H]([C@@H]1[C@H]([C@@H]([C@@H](C(O1)O)O)O)O)O)O"]],
            "2-Keto-3-Deoxy-D-Mannooctanoic acid (DKdo)" ->  MoleculePlot[Molecule["C1[C@H]([C@H]([C@H](OC1(C(=O)O)O)[C@@H](CO)O)O)O"]],
            "3-Deoxy-D-Lyxo-Heptapyran-2-ularic acid (DDha)" -> MoleculePlot[Molecule["C1[C@H]([C@H]([C@H](OC1(C(=O)O)O)C(=O)O)O)O"]],
            "D-Glycero-D-Manno-Heptose (DDmanHep)" -> MoleculePlot[Molecule["C([C@H]([C@@H]1[C@H]([C@@H]([C@@H](C(O1)O)O)O)O)O)O"]],
            "N-Acetyl-D-Muramic acid (DMurNAc)" -> MoleculePlot[Molecule["C[C@H](C(=O)O)O[C@H]1[C@@H]([C@H](OC([C@@H]1NC(=O)C)O)CO)O"]],
            "N-Glycolyl-Muramic acid (DMurNGc)" -> MoleculePlot[Molecule["C[C@H](C(=O)O)O[C@H]1[C@@H]([C@H](OC([C@@H]1NC(=O)CO)O)CO)O"]],
            "Muramic acid (DMur)" -> MoleculePlot[Molecule["C[C@H](C(=O)O)O[C@H]1[C@@H]([C@H](OC([C@@H]1N)O)CO)O"]]
        |>
    |>,
    "Furanose-Leaning" -> <|
        "SNFG Shape Description" -> "Pentagon",
        "Abbreviation" -> "FuranoseMix",
        "Furanose Forms Possible" -> True,
        "SNFG Members PubChem" -> <|
            "L-Apiose (LApi)" -> MoleculePlot[Molecule["C1[C@@]([C@H](C(O1)O)O)(CO)O"]],
            "D-Fructose (DFru)" -> MoleculePlot[Molecule["C1[C@H]([C@H]([C@@H](C(O1)(CO)O)O)O)O"]],
            "D-Tagatose (DTag)" -> MoleculePlot[Molecule["C1[C@H]([C@@H]([C@@H](C(O1)(CO)O)O)O)O"]],
            "L-Sorbose (LSor)" -> MoleculePlot[Molecule["C1[C@@H]([C@H]([C@@H](C(O1)(CO)O)O)O)O"]],
            "D-Psicose (DPsi)" -> MoleculePlot[Molecule["C1[C@H]([C@H]([C@H](C(O1)(CO)O)O)O)O"]]
        |>
    |>
|>;

(* monosaccharideData = detailed data for each residue we can build with! *)
(* The namespace of residues is based on CSDB: https://csdb.glycoscience.ru/database/index.html?help=rules *)
(* Many residues esp. furanoses came from CSDB API: "https://csdb.glycoscience.ru/database/core/convert_api.php?csdb=" ~~ glycan ~~ "&format=smiles" *)
monosaccharideData = <|
    "Hexose" -> <|
        "D-Glucose" -> <|
            "CodeName" -> "DGlc", 
            "SmilesFromSNFG" -> "C([C@@H]1[C@H]([C@@H]([C@H](C(O1)O)O)O)O)O", 
            "Pyranose" -> <|
                "SymbolDescription" -> "Blue Filled Circle", 
                "SymbolCode" -> {
                    CMYKColor[{1, Rational[1, 2], 0, 0}], 
                    Disk[{0, 0}, 1]
                }, 
                "AnomericCarbonNumber" -> "C1", 
                "NucleophilePositions" -> {"C2", "C3", "C4", "C6"}, 
                "\[Alpha]" -> <|
                    "PyranoseCodeName" -> "aDGlcp", 
                    "IsomericSMILES" -> "C([C@@H]1[C@H]([C@@H]([C@H]([C@H](O1)O)O)O)O)O", 
                    "IsomericSMILESSource" -> "https://resources.wolframcloud.com/ExampleRepository/resources/Pyranose-Monosaccharides/"
                |>, 
                "\[Beta]" -> <|
                    "PyranoseCodeName" -> "bDGlcp", 
                    "IsomericSMILES" -> "C([C@@H]1[C@H]([C@@H]([C@H]([C@@H](O1)O)O)O)O)O", 
                    "IsomericSMILESSource" -> "https://resources.wolframcloud.com/ExampleRepository/resources/Pyranose-Monosaccharides/"
                |>
            |>,
            "Furanose" -> <|
                "SymbolDescription" -> "Blue Filled Circle with Inscribed f",
                "SymbolCode" -> {
                    CMYKColor[{1, Rational[1, 2], 0, 0}], 
                    Disk[{0, 0}, 1], 
                    CMYKColor[1, 1, 1, 1], 
                    Inset[Style["f", FontSize->Scaled[0.55]]]
                }, 
                "\[Alpha]" -> <|
                    "FuranoseCodeName" -> "aDGlcf", 
                    "IsomericSMILES" -> "OC[C@@H](O)[C@H]1O[C@H](O)[C@H](O)[C@H]1O", 
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=aDGlcf&format=smiles"
                |>, 
                "\[Beta]" -> <|
                    "FuranoseCodeName" -> "bDGlcf", 
                    "IsomericSMILES" -> "OC[C@@H](O)[C@H]1O[C@@H](O)[C@H](O)[C@H]1O", 
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=bDGlcf&format=smiles"
                |>
            |>
        |>, 
        "D-Mannose" -> <|
            "CodeName" -> "DMan", 
            "SmilesFromSNFG" -> "C([C@@H]1[C@H]([C@@H]([C@@H](C(O1)O)O)O)O)O", 
            "Pyranose" -> <|
                "SymbolDescription" -> "Green Filled Circle", 
                "SymbolCode" -> {
                    CMYKColor[{1, 0, 1, 0}], 
                    Disk[{0, 0}, 1]
                }, 
                "AnomericCarbonNumber" -> "C1", 
                "NucleophilePositions" -> {"C2", "C3", "C4", "C6"}, 
                "\[Alpha]" -> <|
                    "PyranoseCodeName" -> "aDManp", 
                    "IsomericSMILES" -> "C([C@@H]1[C@H]([C@@H]([C@@H]([C@H](O1)O)O)O)O)O", 
                    "IsomericSMILESSource" -> "https://resources.wolframcloud.com/ExampleRepository/resources/Pyranose-Monosaccharides/"
                |>,
                "\[Beta]" -> <|
                    "PyranoseCodeName" -> "bDManp", 
                    "IsomericSMILES" -> "C([C@@H]1[C@H]([C@@H]([C@@H]([C@@H](O1)O)O)O)O)O", 
                    "IsomericSMILESSource" -> "https://resources.wolframcloud.com/ExampleRepository/resources/Pyranose-Monosaccharides/"
                |>
            |>,
            "Furanose" -> <|
                "SymbolDescription" -> "Green Filled Circle with Inscribed f",
                "SymbolCode" -> {
                    CMYKColor[{1, 0, 1, 0}], 
                    Disk[{0, 0}, 1], 
                    CMYKColor[1, 1, 1, 1],
                    Inset[Style["f", FontSize -> Scaled[0.55]]]
                }, 
                "\[Alpha]" -> <|
                    "FuranoseCodeName" -> "aDManf", 
                    "IsomericSMILES" -> "OC[C@@H](O)[C@H]1O[C@H](O)[C@@H](O)[C@H]1O", 
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=aDManf&format=smiles"
                |>, 
                "\[Beta]" -> <|
                    "FuranoseCodeName" -> "bDManf", 
                    "IsomericSMILES" -> "OC[C@@H](O)[C@H]1O[C@@H](O)[C@@H](O)[C@H]1O", 
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=bDManf&format=smiles"
                |>
            |>
        |>, 
        "D-Galactose" -> <|
            "CodeName" -> "DGal", 
            "SmilesFromSNFG" -> "C([C@@H]1[C@@H]([C@@H]([C@H](C(O1)O)O)O)O)O", 
            "Pyranose" -> <|
                "SymbolDescription" -> "Yellow Filled Circle", 
                "SymbolCode" -> {
                    CMYKColor[{0, Rational[3, 20], 1, 0}], 
                    Disk[{0, 0}, 1]
                }, 
                "AnomericCarbonNumber" -> "C1", 
                "NucleophilePositions" -> {"C2", "C3", "C4", "C6"}, 
                "\[Alpha]" -> <|
                    "PyranoseCodeName" -> "aDGalp", 
                    "IsomericSMILES" -> "C([C@@H]1[C@@H]([C@@H]([C@H]([C@H](O1)O)O)O)O)O", 
                    "IsomericSMILESSource" -> "https://resources.wolframcloud.com/ExampleRepository/resources/Pyranose-Monosaccharides/"
                |>, 
                "\[Beta]" -> <|
                    "PyranoseCodeName" -> "bDGalp", 
                    "IsomericSMILES" -> "C([C@@H]1[C@@H]([C@@H]([C@H]([C@@H](O1)O)O)O)O)O", 
                    "IsomericSMILESSource" -> "https://resources.wolframcloud.com/ExampleRepository/resources/Pyranose-Monosaccharides/"
                |>
            |>,
            "Furanose" -> <|
                "SymbolDescription" -> "Yellow Filled Circle with Inscribed f",
                "SymbolCode" -> {
                    CMYKColor[{0, 3/20, 1, 0}], 
                    Disk[{0, 0}, 1], 
                    CMYKColor[1, 1, 1, 1], 
                    Inset[Style["f", FontSize -> Scaled[0.55]]]
                }, 
                "\[Alpha]" -> <|
                    "FuranoseCodeName" -> "aDGalf", 
                    "IsomericSMILES" -> "OC[C@@H](O)[C@@H]1O[C@H](O)[C@H](O)[C@H]1O",
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=aDGalf&format=smiles"
                |>, 
                "\[Beta]" -> <|
                    "FuranoseCodeName" -> "bDGalf", 
                    "IsomericSMILES" -> "OC[C@@H](O)[C@@H]1O[C@@H](O)[C@H](O)[C@H]1O", 
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=bDGalf&format=smiles"
                |>
            |>
        |>, 
        "D-Gulose" -> <|
            "CodeName" -> "DGul", 
            "SmilesFromSNFG" -> "C([C@@H]1[C@@H]([C@H]([C@H](C(O1)O)O)O)O)O", 
            "Pyranose" -> <|
                "SymbolDescription" -> "Orange Filled Circle", 
                "SymbolCode" -> {
                    CMYKColor[{0, Rational[13, 20], 1, 0}], 
                    Disk[{0, 0}, 1]
                }, 
                "AnomericCarbonNumber" -> "C1", 
                "NucleophilePositions" -> {"C2", "C3", "C4", "C6"}, 
                "\[Alpha]" -> <|
                    "PyranoseCodeName" -> "aDGulp", 
                    "IsomericSMILES" -> "C([C@@H]1[C@@H]([C@H]([C@H]([C@H](O1)O)O)O)O)O", 
                    "IsomericSMILESSource" -> "https://resources.wolframcloud.com/ExampleRepository/resources/Pyranose-Monosaccharides/"
                |>, 
                "\[Beta]" -> <|
                    "PyranoseCodeName" -> "bDGulp", 
                    "IsomericSMILES" -> "C([C@@H]1[C@@H]([C@H]([C@H]([C@@H](O1)O)O)O)O)O", 
                    "IsomericSMILESSource" -> "https://resources.wolframcloud.com/ExampleRepository/resources/Pyranose-Monosaccharides/"
                |>
            |>,
            "Furanose" -> <|
                "SymbolDescription" -> "Orange Filled Circle with Inscribed f",
                "SymbolCode" -> {
                    CMYKColor[{0, Rational[13, 20], 1, 0}], 
                    Disk[{0, 0}, 1], 
                    CMYKColor[1, 1, 1, 1], 
                    Inset[Style["f", FontSize -> Scaled[0.55]]]
                }, 
                "\[Alpha]" -> <|
                    "FuranoseCodeName" -> "aDGulf", 
                    "IsomericSMILES" -> "OC[C@@H](O)[C@@H]1O[C@H](O)[C@H](O)[C@@H]1O", 
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=aDGulf&format=smiles"
                |>, 
                "\[Beta]" -> <|
                    "FuranoseCodeName" -> "bDGulf", 
                    "IsomericSMILES" -> "OC[C@@H](O)[C@@H]1O[C@@H](O)[C@H](O)[C@@H]1O", 
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=bDGulf&format=smiles"
                |>
            |>
        |>, 
        "L-Altrose" -> <|
            "CodeName" -> "LAlt", 
            "SmilesFromSNFG" -> "C([C@H]1[C@@H]([C@@H]([C@H](C(O1)O)O)O)O)O", 
            "Pyranose" -> <|
                "SymbolDescription" -> "Pink Filled Circle", 
                "SymbolCode" -> {
                    CMYKColor[{0, Rational[47, 100], Rational[6, 25], 0}], 
                    Disk[{0, 0}, 1]
                }, 
                "AnomericCarbonNumber" -> "C1",
                "NucleophilePositions" -> {"C2", "C3", "C4", "C6"}, 
                "\[Alpha]" -> <|
                    "PyranoseCodeName" -> "aLAltp", 
                    "IsomericSMILES" -> "C([C@H]1[C@@H]([C@@H]([C@H]([C@@H](O1)O)O)O)O)O", 
                    "IsomericSMILESSource" -> "https://resources.wolframcloud.com/ExampleRepository/resources/Pyranose-Monosaccharides/"
                |>, 
                "\[Beta]" -> <|
                    "PyranoseCodeName" -> "bLAltp", 
                    "IsomericSMILES" -> "C([C@H]1[C@@H]([C@@H]([C@H]([C@H](O1)O)O)O)O)O", 
                    "IsomericSMILESSource" -> "https://resources.wolframcloud.com/ExampleRepository/resources/Pyranose-Monosaccharides/"
                |>
            |>,
            "Furanose" -> <|
                "SymbolDescription" -> "Pink Filled Circle with Inscribed f",
                "SymbolCode" -> {
                    CMYKColor[{0, 47/100, 6/25, 0}], 
                    Disk[{0, 0}, 1], 
                    CMYKColor[1, 1, 1, 1], 
                    Inset[Style["f", FontSize -> Scaled[0.55]]]
                }, 
                "\[Alpha]" -> <|
                    "FuranoseCodeName" -> "aLAltf", 
                    "IsomericSMILES" -> "OC[C@H](O)[C@@H]1O[C@@H](O)[C@H](O)[C@H]1O",
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=aLAltf&format=smiles"
                |>, 
                "\[Beta]" -> <|
                    "FuranoseCodeName" -> "bLAltf", 
                    "IsomericSMILES" -> "OC[C@H](O)[C@@H]1O[C@H](O)[C@H](O)[C@H]1O", 
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=bLAltf&format=smiles"
                |>
            |>
        |>, 
        "D-Allose" -> <|
            "CodeName" -> "DAll", 
            "SmilesFromSNFG" -> "C([C@@H]1[C@H]([C@H]([C@H](C(O1)O)O)O)O)O", 
            "Pyranose" -> <|
                "SymbolDescription" -> "Purple Filled Circle", 
                "SymbolCode" -> {
                    CMYKColor[{Rational[19, 50], Rational[22, 25], 0, 0}], 
                    Disk[{0, 0}, 1]
                }, 
                "AnomericCarbonNumber" -> "C1", 
                "NucleophilePositions" -> {"C2", "C3", "C4", "C6"}, 
                "\[Alpha]" -> <|
                    "PyranoseCodeName" -> "aDAllp", 
                    "IsomericSMILES" -> "C([C@@H]1[C@H]([C@H]([C@H]([C@H](O1)O)O)O)O)O", 
                    "IsomericSMILESSource" -> "https://resources.wolframcloud.com/ExampleRepository/resources/Pyranose-Monosaccharides/"
                |>, 
                "\[Beta]" -> <|
                    "PyranoseCodeName" -> "bDAllp", 
                    "IsomericSMILES" -> "C([C@@H]1[C@H]([C@H]([C@H]([C@@H](O1)O)O)O)O)O", 
                    "IsomericSMILESSource" -> "https://resources.wolframcloud.com/ExampleRepository/resources/Pyranose-Monosaccharides/"
                |>
            |>,
            "Furanose" -> <|
                "SymbolDescription" -> "Purple Filled Circle with Inscribed f",
                "SymbolCode" -> {
                    CMYKColor[{19/50, 22/25, 0, 0}], 
                    Disk[{0, 0}, 1], 
                    CMYKColor[1, 1, 1, 1], 
                    Inset[Style["f", FontSize -> Scaled[0.55]]]
                }, 
                "\[Alpha]" -> <|
                    "FuranoseCodeName" -> "aDAllf", 
                    "IsomericSMILES" -> "OC[C@@H](O)[C@H]1O[C@H](O)[C@H](O)[C@@H]1O",
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=aDAllf&format=smiles"
                |>, 
                "\[Beta]" -> <|
                    "FuranoseCodeName" -> "bDAllf", 
                    "IsomericSMILES" -> "OC[C@@H](O)[C@H]1O[C@@H](O)[C@H](O)[C@@H]1O", 
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=bDAllf&format=smiles"
                |>
            |>
        |>, 
        "D-Talose" -> <|
            "CodeName" -> "DTal", 
            "SmilesFromSNFG" -> "C([C@@H]1[C@@H]([C@@H]([C@@H](C(O1)O)O)O)O)O",
            "Pyranose" -> <|
                "SymbolDescription" -> "Light Blue Filled Circle",
                "SymbolCode" -> {
                    CMYKColor[{Rational[41, 100], Rational[1, 20], Rational[3, 100], 0}], 
                    Disk[{0, 0}, 1]
                }, 
                "AnomericCarbonNumber" -> "C1", 
                "NucleophilePositions" -> {"C2", "C3", "C4", "C6"},
                "\[Alpha]" -> <|
                    "PyranoseCodeName" -> "aDTalp", 
                    "IsomericSMILES" -> "C([C@@H]1[C@@H]([C@@H]([C@@H]([C@H](O1)O)O)O)O)O", 
                    "IsomericSMILESSource" -> "https://resources.wolframcloud.com/ExampleRepository/resources/Pyranose-Monosaccharides/"
                |>, 
                "\[Beta]" -> <|
                    "PyranoseCodeName" -> "bDTalp", 
                    "IsomericSMILES" -> "C([C@@H]1[C@@H]([C@@H]([C@@H]([C@@H](O1)O)O)O)O)O", 
                    "IsomericSMILESSource" -> "https://resources.wolframcloud.com/ExampleRepository/resources/Pyranose-Monosaccharides/"
                |>
            |>,
            "Furanose" -> <|
                "SymbolDescription" -> "Light Blue Filled Circle with Inscribed f",
                "SymbolCode" -> {
                    CMYKColor[{Rational[41, 100], Rational[1, 20], Rational[3, 100], 0}],
                    Disk[{0, 0}, 1], 
                    CMYKColor[1, 1, 1, 1], 
                    Inset[Style["f", FontSize -> Scaled[0.55]]]
                }, 
                "\[Alpha]" -> <|
                    "FuranoseCodeName" -> "aDTalf", 
                    "IsomericSMILES" -> "OC[C@@H](O)[C@@H]1O[C@H](O)[C@@H](O)[C@H]1O", 
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=aDTalf&format=smiles"
                |>, 
                "\[Beta]" -> <|
                    "FuranoseCodeName" -> "bDTalf", 
                    "IsomericSMILES" -> "OC[C@@H](O)[C@@H]1O[C@@H](O)[C@@H](O)[C@H]1O", 
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=bDTalf&format=smiles"
                |>
            |>
        |>, 
        "L-Idose" -> <|
            "CodeName" -> "LIdo", 
            "SmilesFromSNFG" -> "C([C@H]1[C@H]([C@@H]([C@H](C(O1)O)O)O)O)O",
            "Pyranose" -> <|
                "SymbolDescription" -> "Brown Filled Circle", 
                "SymbolCode" -> {
                    CMYKColor[{Rational[8, 25], Rational[12, 25], Rational[19, 25], Rational[13, 100]}], 
                    Disk[{0, 0}, 1]
                }, 
                "AnomericCarbonNumber" -> "C1",
                "NucleophilePositions" -> {"C2", "C3", "C4", "C6"}, 
                "\[Alpha]" -> <|
                    "PyranoseCodeName" -> "aLIdop", 
                    "IsomericSMILES" ->  "C([C@H]1[C@H]([C@@H]([C@H]([C@@H](O1)O)O)O)O)O", 
                    "IsomericSMILESSource" -> "https://resources.wolframcloud.com/ExampleRepository/resources/Pyranose-Monosaccharides/"
                |>, 
                "\[Beta]" -> <|
                    "PyranoseCodeName" -> "bLIdop", 
                    "IsomericSMILES" -> "C([C@H]1[C@H]([C@@H]([C@H]([C@H](O1)O)O)O)O)O", 
                    "IsomericSMILESSource" -> "https://resources.wolframcloud.com/ExampleRepository/resources/Pyranose-Monosaccharides/"
                |>
            |>,
            "Furanose" -> <|
                "SymbolDescription" -> "Brown Filled Circle with Inscribed f",
                "SymbolCode" -> {
                    CMYKColor[{Rational[8, 25], Rational[12, 25], Rational[19, 25], Rational[13, 100]}], 
                    Disk[{0, 0}, 1], 
                    CMYKColor[1, 1, 1, 1], 
                    Inset[Style["f", FontSize -> Scaled[0.55]]]
                }, 
                "\[Alpha]" -> <|
                    "FuranoseCodeName" -> "aLIdof", 
                    "IsomericSMILES" -> "OC[C@H](O)[C@H]1O[C@@H](O)[C@H](O)[C@H]1O",
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=aLIdof&format=smiles"
                |>, 
                "\[Beta]" -> <|
                    "FuranoseCodeName" -> "bLIdof", 
                    "IsomericSMILES" -> "OC[C@H](O)[C@H]1O[C@H](O)[C@H](O)[C@H]1O", 
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=bLIdof&format=smiles"
                |>
            |>
        |>
    |>, 
    "N-Acetyl-Hexosamine" -> <|
        "N-Acetyl-D-Glucosamine" -> <|
            "CodeName" -> "DGlcNAc", 
            "SmilesFromSNFG" -> "CC(=O)N[C@@H]1[C@H]([C@@H]([C@H](OC1O)CO)O)O", 
            "Pyranose" -> <|
                "SymbolDescription" -> "Blue Filled Square", 
                "SymbolCode" -> {
                    CMYKColor[{1, Rational[1, 2], 0, 0}], 
                    Rectangle[{0, 0}, {1, 1}]
                }, 
                "AnomericCarbonNumber" -> "C1",
                "NucleophilePositions" -> {"C3", "C4", "C6"}, 
                "\[Alpha]" -> <|
                    "PyranoseCodeName" -> "aDGlcpNAc", 
                    "IsomericSMILES" -> "CC(=O)N[C@@H]1[C@@H](O)[C@H](O)[C@@H](CO)O[C@@H]1O",
                    "IsomericSMILESSource" -> "https://www.chemspider.com/Chemical-Structure.74284.html"
                |>, 
                "\[Beta]" -> <|
                    "PyranoseCodeName" -> "bDGlcpNAc", 
                    "IsomericSMILES" -> "CC(=O)N[C@@H]1[C@@H](O)[C@H](O)[C@@H](CO)O[C@H]1O", 
                    "IsomericSMILESSource" -> "https://www.chemspider.com/Chemical-Structure.22563.html"
                |>
            |>,
            "Furanose" -> <|
                "SymbolDescription" -> "Blue Filled Square with Inscribed f", 
                "SymbolCode" -> {
                    CMYKColor[{1, Rational[1, 2], 0, 0}], 
                    Rectangle[{0, 0}, {1, 1}],
                    CMYKColor[1, 1, 1, 1], 
                    Inset[Style["f", FontSize -> Scaled[0.55]]]
                }, 
                "\[Alpha]" -> <|
                    "FuranoseCodeName" -> "aDGlcfNAc", 
                    "IsomericSMILES" -> "CC(=O)N[C@@H]1[C@@H](O)[C@@H]([C@H](O)CO)O[C@@H]1O",  
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=Ac(1-2)aDGlcfN&format=smiles"
                |>, 
                "\[Beta]" -> <|
                    "FuranoseCodeName" -> "bDGlcfNAc", 
                    "IsomericSMILES" -> "CC(=O)N[C@@H]1[C@@H](O)[C@@H]([C@H](O)CO)O[C@H]1O", 
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=Ac(1-2)bDGlcfN&format=smiles"
                |>
            |>
        |>,
        "N-Acetyl-D-Mannosamine" -> <|
            "CodeName" -> "DManNAc", 
            "SmilesFromSNFG" -> "CC(=O)N[C@H]1[C@H]([C@@H]([C@H](OC1O)CO)O)O", 
            "Pyranose" -> <|
                "SymbolDescription" -> "Green Filled Square", 
                "SymbolCode" -> {
                    CMYKColor[{1, 0, 1, 0}], 
                    Rectangle[{0, 0}, {1, 1}]
                }, 
                "AnomericCarbonNumber" -> "C1", 
                "NucleophilePositions" -> {"C3", "C4", "C6"}, 
                "\[Alpha]" -> <|
                    "PyranoseCodeName" -> "aDManpNAc",
                    "IsomericSMILES" -> "CC(=O)N[C@@H]1([C@@H](O)O[C@H](CO)[C@@H](O)[C@H](O)1)",
                    "IsomericSMILESSource" -> "https://www.biocyc.org/compound?orgid=META&id=CPD-13462"\
                |>, 
                "\[Beta]" -> <|
                    "PyranoseCodeName" -> "bDManpNAc", 
                    "IsomericSMILES" -> "CC(=O)N[C@@H]1([C@H](O)O[C@H](CO)[C@@H](O)[C@H](O)1)", 
                    "IsomericSMILESSource" -> "https://www.biocyc.org/compound?orgid=META&id=N-ACETYL-BETA-D-MANNOSAMINE"
                |>
            |>,
            "Furanose" -> <|
                "SymbolDescription" -> "Green Filled Square with Inscribed f", 
                "SymbolCode" -> {
                    CMYKColor[{1, 0, 1, 0}], 
                    Rectangle[{0, 0}, {1, 1}],
                    CMYKColor[1, 1, 1, 1], 
                    Inset[Style["f", FontSize -> Scaled[0.55]]]
                }, 
                "\[Alpha]" -> <|
                    "FuranoseCodeName" -> "aDManfNAc", 
                    "IsomericSMILES" -> "CC(=O)N[C@H]1[C@@H](O)[C@@H]([C@H](O)CO)O[C@@H]1O", 
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=Ac(1-2)aDManfN&format=smiles"
                |>, 
                "\[Beta]" -> <|
                    "FuranoseCodeName" -> "bDManfNAc", 
                    "IsomericSMILES" -> "CC(=O)N[C@H]1[C@@H](O)[C@@H]([C@H](O)CO)O[C@H]1O", 
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=Ac(1-2)bDManfN&format=smiles"
                |>
            |>
        |>, 
        "N-Acetyl-D-Galactosamine" -> <|
            "CodeName" -> "DGalNAc", 
            "SmilesFromSNFG" -> "CC(=O)N[C@@H]1[C@H]([C@H]([C@H](OC1O)CO)O)O", 
            "Pyranose" -> <|
                "SymbolDescription" -> "Yellow Filled Square", 
                "SymbolCode" -> {
                    CMYKColor[{0, Rational[3, 20], 1, 0}], 
                    Rectangle[{0, 0}, {1, 1}]
                }, 
                "AnomericCarbonNumber" -> "C1",
                "NucleophilePositions" -> {"C3", "C4", "C6"}, 
                "\[Alpha]" -> <|
                    "PyranoseCodeName" -> "aDGalpNAc", 
                    "IsomericSMILES" -> "CC(=O)N[C@@H]1[C@H]([C@H]([C@H](O[C@@H]1O)CO)O)O",
                    "IsomericSMILESSource" -> "https://pubchem.ncbi.nlm.nih.gov/compound/N-acetyl-alpha-D-galactosamine"
                |>, 
                "\[Beta]" -> <|
                    "PyranoseCodeName" -> "bDGalpNAc", 
                    "IsomericSMILES" -> "CC(=O)N[C@@H]1[C@H]([C@H]([C@H](O[C@H]1O)CO)O)O", 
                    "IsomericSMILESSource" -> "https://pubchem.ncbi.nlm.nih.gov/compound/440552"
                |>
            |>,
            "Furanose" -> <|
                "SymbolDescription" -> "Yellow Filled Square with Inscribed f", 
                "SymbolCode" -> {
                    CMYKColor[{0, Rational[3, 20], 1, 0}], 
                    Rectangle[{0, 0}, {1, 1}],
                    CMYKColor[1, 1, 1, 1], 
                    Inset[Style["f", FontSize -> Scaled[0.55]]]
                }, 
                "\[Alpha]" -> <|
                    "FuranoseCodeName" -> "aDGalfNAc", 
                    "IsomericSMILES" -> "CC(=O)N[C@@H]1[C@@H](O)[C@H]([C@H](O)CO)O[C@@H]1O", 
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=Ac(1-2)aDGalfN&format=smiles"
                |>, 
                "\[Beta]" -> <|
                    "FuranoseCodeName" -> "bDGalfNAc", 
                    "IsomericSMILES" -> "CC(=O)N[C@@H]1[C@@H](O)[C@H]([C@H](O)CO)O[C@H]1O", 
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=Ac(1-2)bDGalfN&format=smiles"
                |>
            |>
        |>, 
        "N-Acetyl-D-Gulosamine" -> <|
            "CodeName" -> "DGulNAc", 
            "SmilesFromSNFG" -> "CC(=O)N[C@@H]1[C@@H]([C@H]([C@H](OC1O)CO)O)O",
            "Pyranose" -> <|
                "SymbolDescription" -> "Orange Filled Square", 
                "SymbolCode" -> {
                    CMYKColor[{0, Rational[13, 20], 1, 0}], 
                    Rectangle[{0, 0}, {1, 1}]
                }, 
                "AnomericCarbonNumber" -> "C1", 
                "NucleophilePositions" -> {"C3", "C4", "C6"}, 
                "\[Alpha]" -> <|
                    "PyranoseCodeName" -> "aDGulpNAc", 
                    "IsomericSMILES" -> "CC(=O)N[C@@H]1[C@@H]([C@H]([C@H](O[C@@H]1O)CO)O)O", 
                    "IsomericSMILESSource" -> "https://pubchem.ncbi.nlm.nih.gov/compound/6971258"
                |>, 
                "\[Beta]" -> <|
                    "PyranoseCodeName" -> "bDGulpNAc", 
                    "IsomericSMILES" -> "CC(=O)N[C@@H]1[C@@H]([C@H]([C@H](O[C@H]1O)CO)O)O",
                    "IsomericSMILESSource" -> "https://pubchem.ncbi.nlm.nih.gov/compound/11861121"
                |>
            |>,
            "Furanose" -> <|
                "SymbolDescription" -> "Orange Filled Square with Inscribed f", 
                "SymbolCode" -> {
                    CMYKColor[{0, Rational[13, 20], 1, 0}], 
                    Rectangle[{0, 0}, {1, 1}],
                    CMYKColor[1, 1, 1, 1], 
                    Inset[Style["f", FontSize -> Scaled[0.55]]]
                }, 
                "\[Alpha]" -> <|
                    "FuranoseCodeName" -> "aDGulfNAc", 
                    "IsomericSMILES" -> "CC(=O)N[C@@H]1[C@H](O)[C@H]([C@H](O)CO)O[C@@H]1O", 
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=Ac(1-2)aDGulfN&format=smiles"
                |>, 
                "\[Beta]" -> <|
                    "FuranoseCodeName" -> "bDGulfNAc", 
                    "IsomericSMILES" -> "CC(=O)N[C@@H]1[C@H](O)[C@H]([C@H](O)CO)O[C@H]1O", 
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=Ac(1-2)bDGulfN&format=smiles"
                |>
            |>
        |>, 
        "N-Acetyl-L-Altrosamine" -> <|
            "CodeName" -> "LAltNAc", 
            "SmilesFromSNFG" -> "CC(=O)N[C@@H]1[C@H]([C@H]([C@@H](OC1O)CO)O)O", 
            "Pyranose" -> <|
                "SymbolDescription" -> "Pink Filled Square", 
                "SymbolCode" -> {
                    CMYKColor[{0, Rational[47, 100], 
                    Rational[6, 25], 0}], 
                    Rectangle[{0, 0}, {1, 1}]
                }, 
                "AnomericCarbonNumber" -> "C1", 
                "NucleophilePositions" -> {"C3", "C4", "C6"}, 
                "\[Alpha]" -> <|
                    "PyranoseCodeName" -> "aLAltpNAc", 
                    "IsomericSMILES" -> "CC(=O)N[C@@H]1[C@H]([C@H]([C@@H](O[C@H]1O)CO)O)O",
                    "IsomericSMILESSource" -> "https://pubchem.ncbi.nlm.nih.gov/compound/448896"
                |>, 
                "\[Beta]" -> <|
                    "PyranoseCodeName" -> "bLAltpNAc", 
                    "IsomericSMILES" -> "CC(=O)N[C@@H]1[C@H]([C@H]([C@@H](O[C@@H]1O)CO)O)O", 
                    "IsomericSMILESSource" -> "https://pubchem.ncbi.nlm.nih.gov/compound/6323396"
                |>
            |>,
            "Furanose" -> <|
                "SymbolDescription" -> "Pink Filled Square with Inscribed f", 
                "SymbolCode" -> {
                    CMYKColor[{0, Rational[47, 100], 
                    Rational[6, 25], 0}], 
                    Rectangle[{0, 0}, {1, 1}],
                    CMYKColor[1, 1, 1, 1], 
                    Inset[Style["f", FontSize -> Scaled[0.55]]]
                }, 
                "\[Alpha]" -> <|
                    "FuranoseCodeName" -> "aLAltfNAc", 
                    "IsomericSMILES" -> "CC(=O)N[C@@H]1[C@@H](O)[C@H]([C@@H](O)CO)O[C@H]1O", 
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=Ac(1-2)aLAltfN&format=smiles"
                |>, 
                "\[Beta]" -> <|
                    "FuranoseCodeName" -> "bLAltfNAc", 
                    "IsomericSMILES" -> "CC(=O)N[C@@H]1[C@@H](O)[C@H]([C@@H](O)CO)O[C@@H]1O", 
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=Ac(1-2)bLAltfN&format=smiles"
                |>
            |>
        |>, 
        "N-Acetyl-D-Allosamine" -> <|
            "CodeName" -> "DAllNAc", 
            "SmilesFromSNFG" -> "CC(=O)N[C@@H]1[C@@H]([C@@H]([C@H](OC1O)CO)O)O",
            "Pyranose" -> <|
                "SymbolDescription" -> "Purple Filled Square", 
                "SymbolCode" -> {
                    CMYKColor[{Rational[19, 50], Rational[22, 25], 0, 0}], 
                    Rectangle[{0, 0}, {1, 1}]
                }, 
                "AnomericCarbonNumber" -> "C1", 
                "NucleophilePositions" -> {"C3", "C4", "C6"}, 
                "\[Alpha]" -> <|
                    "PyranoseCodeName" -> "aDAllpNAc",
                    "IsomericSMILES" -> "CC(=O)N[C@@H]1[C@@H]([C@@H]([C@H](O[C@@H]1O)CO)O)O",
                    "IsomericSMILESSource" -> "https://pubchem.ncbi.nlm.nih.gov/compound/11869611"
                |>, 
                "\[Beta]" -> <|
                    "PyranoseCodeName" -> "bDAllpNAc", 
                    "IsomericSMILES" -> "CC(=O)N[C@@H]1[C@@H]([C@@H]([C@H](O[C@H]1O)CO)O)O", 
                    "IsomericSMILESSource" -> "https://pubchem.ncbi.nlm.nih.gov/compound/445246"
                |>
            |>,
            "Furanose" -> <|
                "SymbolDescription" -> "Purple Filled Square with Inscribed f", 
                "SymbolCode" -> {
                    CMYKColor[{Rational[19, 50], Rational[22, 25], 0, 0}], 
                    Rectangle[{0, 0}, {1, 1}],
                    CMYKColor[1, 1, 1, 1], 
                    Inset[Style["f", FontSize -> Scaled[0.55]]]
                }, 
                "\[Alpha]" -> <|
                    "FuranoseCodeName" -> "aDAllfNAc", 
                    "IsomericSMILES" -> "CC(=O)N[C@@H]1[C@H](O)[C@@H]([C@H](O)CO)O[C@@H]1O", 
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=Ac(1-2)aDAllfN&format=smiles"
                |>, 
                "\[Beta]" -> <|
                    "FuranoseCodeName" -> "bDAllfNAc", 
                    "IsomericSMILES" -> "CC(=O)N[C@@H]1[C@H](O)[C@@H]([C@H](O)CO)O[C@H]1O", 
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=Ac(1-2)bDAllfN&format=smiles"
                |>
            |>
        |>, 
        "N-Acetyl-D-Talosamine" -> <|
            "CodeName" -> "DTalNAc", 
            "SmilesFromSNFG" -> "CC(=O)N[C@H]1[C@H]([C@H]([C@H](OC1O)CO)O)O",
            "Pyranose" -> <|
                "SymbolDescription" -> "Light Blue Filled Square", 
                "SymbolCode" -> {
                    CMYKColor[{Rational[41, 100], Rational[1, 20], Rational[3, 100], 0}], 
                    Rectangle[{0, 0}, {1, 1}]
                }, 
                "AnomericCarbonNumber" -> "C1", 
                "NucleophilePositions" -> {"C3", "C4", "C6"}, 
                "\[Alpha]" -> <|
                    "PyranoseCodeName" -> "aDTalpNAc",
                    "IsomericSMILES" -> "CC(=O)N[C@H]1[C@H]([C@H]([C@H](O[C@@H]1O)CO)O)O",
                    "IsomericSMILESSource" -> "https://pubchem.ncbi.nlm.nih.gov/compound/11888574"
                |>, 
                "\[Beta]" -> <|
                    "PyranoseCodeName" -> "bDTalpNAc", 
                    "IsomericSMILES" -> "CC(=O)N[C@H]1[C@H]([C@H]([C@H](O[C@H]1O)CO)O)O", 
                    "IsomericSMILESSource" -> "https://pubchem.ncbi.nlm.nih.gov/compound/7177184"
                |>
            |>,
            "Furanose" -> <|
                "SymbolDescription" -> "Light Blue Filled Square with Inscribed f", 
                "SymbolCode" -> {
                    CMYKColor[{Rational[41, 100], Rational[1, 20], Rational[3, 100], 0}], 
                    Rectangle[{0, 0}, {1, 1}],
                    CMYKColor[1, 1, 1, 1], 
                    Inset[Style["f", FontSize -> Scaled[0.55]]]
                },  
                "\[Alpha]" -> <|
                    "FuranoseCodeName" -> "aDTalfNAc", 
                    "IsomericSMILES" -> "CC(=O)N[C@H]1[C@@H](O)[C@H]([C@H](O)CO)O[C@@H]1O", 
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=Ac(1-2)aDTalfN&format=smiles"
                |>, 
                "\[Beta]" -> <|
                    "FuranoseCodeName" -> "bDTalfNAc", 
                    "IsomericSMILES" -> "CC(=O)N[C@H]1[C@@H](O)[C@H]([C@H](O)CO)O[C@H]1O", 
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=Ac(1-2)bDTalfN&format=smiles"
                |>
            |>
        |>,
        "N-Acetyl-L-Idosamine" -> <|
            "CodeName" -> "LIdoNAc", 
            "SmilesFromSNFG" -> "CC(=O)N[C@@H]1[C@H]([C@@H]([C@@H](OC1O)CO)O)O", 
            "Pyranose" -> <|
                "SymbolDescription" -> "Brown Filled Square", 
                "SymbolCode" -> {
                    CMYKColor[{Rational[8, 25], Rational[12, 25], Rational[19, 25], Rational[13, 100]}], 
                    Rectangle[{0, 0}, {1, 1}]
                }, 
                "AnomericCarbonNumber" -> "C1", 
                "NucleophilePositions" -> {"C3", "C4", "C6"}, 
                "\[Alpha]" -> <|
                    "PyranoseCodeName" -> "aLIdopNAc",
                    "IsomericSMILES" -> "CC(=O)N[C@@H]1[C@H]([C@@H]([C@@H](O[C@H]1O)CO)O)O",
                    "IsomericSMILESSource" -> "https://pubchem.ncbi.nlm.nih.gov/compound/7059432"
                |>, 
                "\[Beta]" -> <|
                    "PyranoseCodeName" -> "bLIdopNAc", 
                    "IsomericSMILES" -> "CC(=O)N[C@@H]1[C@H]([C@@H]([C@@H](O[C@@H]1O)CO)O)O", 
                    "IsomericSMILESSource" -> "https://pubchem.ncbi.nlm.nih.gov/compound/11869380"
                |>
            |>,
            "Furanose" -> <|
                "SymbolDescription" -> "Brown Filled Square with Inscribed f", 
                "SymbolCode" -> {
                    CMYKColor[{Rational[8, 25], Rational[12, 25], Rational[19, 25], Rational[13, 100]}], 
                    Rectangle[{0, 0}, {1, 1}],
                    CMYKColor[1, 1, 1, 1], 
                    Inset[Style["f", FontSize -> Scaled[0.55]]]
                }, 
                "\[Alpha]" -> <|
                    "FuranoseCodeName" -> "aLIdofNAc", 
                    "IsomericSMILES" -> "CC(=O)N[C@@H]1[C@@H](O)[C@@H]([C@@H](O)CO)O[C@H]1O", 
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=Ac(1-2)aLIdofN&format=smiles"
                |>, 
                "\[Beta]" -> <|
                    "FuranoseCodeName" -> "bLIdofNAc", 
                    "IsomericSMILES" -> "CC(=O)N[C@@H]1[C@@H](O)[C@@H]([C@@H](O)CO)O[C@@H]1O", 
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=Ac(1-2)bLIdofN&format=smiles"
                |>
            |>
        |>
    |>, 
    "Hexosamine" -> <|
        "D-Glucosamine" -> <|
            "CodeName" -> "DGlcN", 
            "SmilesFromSNFG" -> "C([C@@H]1[C@H]([C@@H]([C@H](C(O1)O)N)O)O)O",
            "Pyranose" -> <|
                "SymbolDescription" -> "Blue Crossed Square", 
                "SymbolCode" -> {
                    CMYKColor[{1, Rational[1, 2], 0, 0}], 
                    Rectangle[{0, 0}, {1, 1}],
                    CMYKColor[{0, 0, 0, 0}], 
                    Triangle[{{0, 0}, {1, 0}, {0, 1}}]
                }, 
                "AnomericCarbonNumber" -> "C1", 
                "NucleophilePositions" -> {"C2N", "C3", "C4", "C6"}, 
                "\[Alpha]" -> <|
                    "PyranoseCodeName" -> "aDGlcpN", 
                    "IsomericSMILES" -> "C([C@@H]1[C@H]([C@@H]([C@H]([C@H](O1)O)N)O)O)O",
                    "IsomericSMILESSource" -> "https://pubchem.ncbi.nlm.nih.gov/compound/445621"
                |>, 
                "\[Beta]" -> <|
                    "PyranoseCodeName" -> "bDGlcpN", 
                    "IsomericSMILES" -> "C([C@@H]1[C@H]([C@@H]([C@H]([C@@H](O1)O)N)O)O)O", 
                    "IsomericSMILESSource" -> "https://pubchem.ncbi.nlm.nih.gov/compound/441477"
                |>
            |>,
            "Furanose" -> <|
                "SymbolDescription" -> "Blue Crossed Square with Inscribed f", 
                "SymbolCode" -> {
                    CMYKColor[{1, Rational[1, 2], 0, 0}], 
                    Rectangle[{0, 0}, {1, 1}],
                    CMYKColor[{0, 0, 0, 0}], 
                    Triangle[{{0, 0}, {1, 0}, {0, 1}}],
                    CMYKColor[1, 1, 1, 1], 
                    Inset[Style["f", FontSize -> Scaled[0.55]]]
                }, 
                "\[Alpha]" -> <|
                    "FuranoseCodeName" -> "aDGlcfN", 
                    "IsomericSMILES" -> "N[C@@H]1[C@@H](O)[C@@H]([C@H](O)CO)O[C@@H]1O", 
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=aDGlcfN&format=smiles"
                |>, 
                "\[Beta]" -> <|
                    "FuranoseCodeName" -> "bDGlcfN", 
                    "IsomericSMILES" -> "N[C@@H]1[C@@H](O)[C@@H]([C@H](O)CO)O[C@H]1O", 
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=bDGlcfN&format=smiles"
                |>
            |>
        |>,
        "D-Mannosamine" -> <|
            "CodeName"->"DManN",
            "SmilesFromSNFG"->"C([C@@H]1[C@H]([C@@H]([C@@H](C(O1)O)N)O)O)O",
            "Pyranose"-> <|
                "SymbolDescription" -> "Green Crossed Square",
                "SymbolCode" -> {
                    CMYKColor[{1,0,1,0}],
                    Rectangle[{0,0},{1,1}],
                    CMYKColor[{0,0,0,0}],
                    Triangle[{{0,0},{1,0},{0,1}}]
                },
                "AnomericCarbonNumber" -> "C1",
                "NucleophilePositions" -> {"C2N","C3","C4","C6"},
                "\[Alpha]" -> <|
                    "PyranoseCodeName" -> "aDManpN",
                    "IsomericSMILES" -> "C([C@@H]1[C@H]([C@@H]([C@@H]([C@H](O1)O)N)O)O)O",
                    "IsomericSMILESSource" -> "https://pubchem.ncbi.nlm.nih.gov/compound/12302999"
                |>,
                "\[Beta]" -> <|
                    "PyranoseCodeName" -> "bDManpN",
                    "IsomericSMILES" -> "C([C@@H]1[C@H]([C@@H]([C@@H]([C@@H](O1)O)N)O)O)O",
                    "IsomericSMILESSource" -> "https://pubchem.ncbi.nlm.nih.gov/compound/7048681"
                |>
            |>,
            "Furanose" -> <|
                "SymbolDescription" -> "Green Crossed Square with Inscribed f",
                "SymbolCode" -> {
                    CMYKColor[{1,0,1,0}],
                    Rectangle[{0,0},{1,1}],
                    CMYKColor[{0,0,0,0}],
                    Triangle[{{0,0},{1,0},{0,1}}],
                    CMYKColor[1, 1, 1, 1], 
                    Inset[Style["f", FontSize -> Scaled[0.55]]]
                },
                "\[Alpha]" -> <|
                    "FuranoseCodeName" -> "aDManfN", 
                    "IsomericSMILES" -> "N[C@H]1[C@@H](O)[C@@H]([C@H](O)CO)O[C@@H]1O", 
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=aDManfN&format=smiles"
                |>, 
                "\[Beta]" -> <|
                    "FuranoseCodeName" -> "bDManfN", 
                    "IsomericSMILES" -> "N[C@H]1[C@@H](O)[C@@H]([C@H](O)CO)O[C@H]1O", 
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=bDManfN&format=smiles"
                |>
            |>
        |>,
        "D-Galactosamine" -> <|
            "CodeName" -> "DGalN", 
            "SmilesFromSNFG" -> "C([C@@H]1[C@@H]([C@@H]([C@H](C(O1)O)N)O)O)O",
            "Pyranose" -> <|
                "SymbolDescription" -> "Yellow Crossed Square", 
                "SymbolCode" -> {
                    CMYKColor[{0, Rational[3, 20], 1, 0}], 
                    Rectangle[{0, 0}, {1, 1}],
                    CMYKColor[{0, 0, 0, 0}], 
                    Triangle[{{0, 0}, {1, 0}, {0, 1}}]
                }, 
                "AnomericCarbonNumber" -> "C1", 
                "NucleophilePositions" -> {"C2N", "C3", "C4", "C6"}, 
                "\[Alpha]" -> <|
                    "PyranoseCodeName" -> "aDGalpN", 
                    "IsomericSMILES" -> "C([C@@H]1[C@@H]([C@@H]([C@H]([C@H](O1)O)N)O)O)O",
                    "IsomericSMILESSource" -> "https://pubchem.ncbi.nlm.nih.gov/compound/alpha-D-galactosamine"
                |>, 
                "\[Beta]" -> <|
                    "PyranoseCodeName" -> "bDGalpN", 
                    "IsomericSMILES" -> "C([C@@H]1[C@@H]([C@@H]([C@H]([C@@H](O1)O)N)O)O)O", 
                    "IsomericSMILESSource" -> "https://pubchem.ncbi.nlm.nih.gov/compound/449462"
                |>
            |>,
            "Furanose" -> <|
                "SymbolDescription" -> "Yellow Crossed Square with Inscribed f", 
                "SymbolCode" -> {
                    CMYKColor[{0, Rational[3, 20], 1, 0}], 
                    Rectangle[{0, 0}, {1, 1}],
                    CMYKColor[{0, 0, 0, 0}], 
                    Triangle[{{0, 0}, {1, 0}, {0, 1}}],
                    CMYKColor[1, 1, 1, 1], 
                    Inset[Style["f", FontSize -> Scaled[0.55]]]
                }, 
                "\[Alpha]" -> <|
                    "FuranoseCodeName" -> "aDGalfN", 
                    "IsomericSMILES" -> "N[C@@H]1[C@@H](O)[C@H]([C@H](O)CO)O[C@@H]1O", 
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=aDGalfN&format=smiles"
                |>, 
                "\[Beta]" -> <|
                    "FuranoseCodeName" -> "bDGalfN", 
                    "IsomericSMILES" -> "N[C@@H]1[C@@H](O)[C@H]([C@H](O)CO)O[C@H]1O", 
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=bDGalfN&format=smiles"
                |>
            |>
        |>,
        "D-Gulosamine" -> <|
            "CodeName" -> "DGulN", 
            "SmilesFromSNFG" -> "C([C@@H]1[C@@H]([C@H]([C@H](C(O1)O)N)O)O)O",
            "Pyranose" -> <|
                "SymbolDescription" -> "Orange Crossed Square", 
                "SymbolCode" -> {
                    CMYKColor[{0, Rational[13, 20], 1, 0}], 
                    Rectangle[{0, 0}, {1, 1}], 
                    CMYKColor[{0, 0, 0, 0}], 
                    Triangle[{{0, 0}, {1, 0}, {0, 1}}]
                }, 
                "AnomericCarbonNumber" -> "C1", 
                "NucleophilePositions" -> {"C2N", "C3", "C4", "C6"},
                "\[Alpha]" -> <|
                    "PyranoseCodeName" -> "aDGulpN", 
                    "IsomericSMILES" -> "[CH2](O)[C@@H](O1)[C@H](O)[C@@H](O)[C@@H](N)[C@@H](O)1", 
                    "IsomericSMILESSource" -> "https://csdb.glycoscience.ru/database/core/residues.php"
                |>, 
                "\[Beta]" -> <|
                    "PyranoseCodeName" -> "bDGulpN", 
                    "IsomericSMILES" -> "[CH2](O)[C@@H](O1)[C@H](O)[C@@H](O)[C@@H](N)[C@H](O)1", 
                    "IsomericSMILESSource" -> "https://csdb.glycoscience.ru/database/core/residues.php"
                |>
            |>,
            "Furanose" -> <|
                "SymbolDescription" -> "Orange Crossed Square with Inscribed f", 
                "SymbolCode" -> {
                    CMYKColor[{0, Rational[13, 20], 1, 0}], 
                    Rectangle[{0, 0}, {1, 1}], 
                    CMYKColor[{0, 0, 0, 0}], 
                    Triangle[{{0, 0}, {1, 0}, {0, 1}}],
                    CMYKColor[1, 1, 1, 1], 
                    Inset[Style["f", FontSize -> Scaled[0.55]]]
                }, 
                "\[Alpha]" -> <|
                    "FuranoseCodeName" -> "aDGulfN", 
                    "IsomericSMILES" -> "N[C@@H]1[C@H](O)[C@H]([C@H](O)CO)O[C@@H]1O", 
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=aDGulfN&format=smiles"
                |>, 
                "\[Beta]" -> <|
                    "FuranoseCodeName" -> "bDGulfN", 
                    "IsomericSMILES" -> "N[C@@H]1[C@H](O)[C@H]([C@H](O)CO)O[C@H]1O", 
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=bDGulfN&format=smiles"
                |>
            |>
        |>,
        "L-Altrosamine" -> <|
            "CodeName" -> "LAltN", 
            "SmilesFromSNFG" -> "C([C@H]1[C@@H]([C@@H]([C@H](C(O1)O)N)O)O)O", 
            "Pyranose" -> <|
                "SymbolDescription" -> "Pink Crossed Square", 
                "SymbolCode" -> {
                    CMYKColor[{0, Rational[47, 100], Rational[6, 25], 0}], 
                    Rectangle[{0, 0}, {1, 1}], 
                    CMYKColor[{0, 0, 0, 0}], 
                    Triangle[{{0, 0}, {1, 0}, {0, 1}}]
                }, 
                "AnomericCarbonNumber" -> "C1", 
                "NucleophilePositions" -> {"C2N", "C3", "C4", "C6"}, 
                "\[Alpha]" -> <|
                    "PyranoseCodeName" -> "aLAltpN", 
                    "IsomericSMILES" -> "C([C@H]1[C@@H]([C@@H]([C@H]([C@@H](O1)O)N)O)O)O", 
                    "IsomericSMILESSource" -> "https://pubchem.ncbi.nlm.nih.gov/compound/7568490"
                |>, 
                "\[Beta]" -> <|
                    "PyranoseCodeName" -> "bLAltpN", 
                    "IsomericSMILES" -> "C([C@H]1[C@@H]([C@@H]([C@H]([C@H](O1)O)N)O)O)O", 
                    "IsomericSMILESSource" -> "https://pubchem.ncbi.nlm.nih.gov/compound/5748585"
                |>
            |>,
            "Furanose" -> <|
                "SymbolDescription" -> "Pink Crossed Square with Inscribed f", 
                "SymbolCode" -> {
                    CMYKColor[{0, Rational[47, 100], Rational[6, 25], 0}], 
                    Rectangle[{0, 0}, {1, 1}], 
                    CMYKColor[{0, 0, 0, 0}], 
                    Triangle[{{0, 0}, {1, 0}, {0, 1}}],
                    CMYKColor[1, 1, 1, 1], 
                    Inset[Style["f", FontSize -> Scaled[0.55]]]
                }, 
                "\[Alpha]" -> <|
                    "FuranoseCodeName" -> "aLAltfN", 
                    "IsomericSMILES" -> "N[C@@H]1[C@@H](O)[C@H]([C@@H](O)CO)O[C@H]1O", 
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=aLAltfN&format=smiles"
                |>, 
                "\[Beta]" -> <|
                    "FuranoseCodeName" -> "bLAltfN", 
                    "IsomericSMILES" -> "N[C@@H]1[C@@H](O)[C@H]([C@@H](O)CO)O[C@@H]1O", 
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=bLAltfN&format=smiles"
                |>
            |>
        |>,
        "D-Allosamine" -> <|
            "CodeName" -> "DAllN", 
            "SmilesFromSNFG" -> "C([C@@H]1[C@H]([C@H]([C@H](C(O1)O)N)O)O)O", 
            "Pyranose" -> <|
                "SymbolDescription" -> "Purple Crossed Square", 
                "SymbolCode" -> {
                    CMYKColor[{Rational[19, 50], Rational[22, 25], 0, 0}], 
                    Rectangle[{0, 0}, {1, 1}], 
                    CMYKColor[{0, 0, 0, 0}], 
                    Triangle[{{0, 0}, {1, 0}, {0, 1}}]
                }, 
                "AnomericCarbonNumber" -> "C1", 
                "NucleophilePositions" -> {"C2N", "C3", "C4", "C6"}, 
                "\[Alpha]" -> <|
                    "PyranoseCodeName" -> "aDAllpN", 
                    "IsomericSMILES" -> "[CH2](O)[C@@H](O1)[C@@H](O)[C@@H](O)[C@@H](N)[C@@H](O)1", 
                    "IsomericSMILESSource" -> "https://csdb.glycoscience.ru/database/core/residues.php"
                |>, 
                "\[Beta]" -> <|
                    "PyranoseCodeName" -> "bDAllpN", 
                    "IsomericSMILES" -> "[CH2](O)[C@@H](O1)[C@@H](O)[C@@H](O)[C@@H](N)[C@H](O)1",
                    "IsomericSMILESSource" -> "https://csdb.glycoscience.ru/database/core/residues.php"
                |>
            |>,
            "Furanose" -> <|
                "SymbolDescription" -> "Purple Crossed Square with Inscribed f", 
                "SymbolCode" -> {
                    CMYKColor[{Rational[19, 50], Rational[22, 25], 0, 0}], 
                    Rectangle[{0, 0}, {1, 1}], 
                    CMYKColor[{0, 0, 0, 0}], 
                    Triangle[{{0, 0}, {1, 0}, {0, 1}}],
                    CMYKColor[1, 1, 1, 1], 
                    Inset[Style["f", FontSize -> Scaled[0.55]]]
                },
                "\[Alpha]" -> <|
                    "FuranoseCodeName" -> "aDAllfN", 
                    "IsomericSMILES" -> "N[C@@H]1[C@H](O)[C@@H]([C@H](O)CO)O[C@@H]1O", 
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=aDAllfN&format=smiles"
                |>, 
                "\[Beta]" -> <|
                    "FuranoseCodeName" -> "bDAllfN",
                    "IsomericSMILES" -> "N[C@@H]1[C@H](O)[C@@H]([C@H](O)CO)O[C@H]1O", 
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=bDAllfN&format=smiles"
                |>
            |>
        |>,
        "D-Talosamine" -> <|
            "CodeName" -> "DTalN", 
            "SmilesFromSNFG" -> "C([C@@H]1[C@@H]([C@@H]([C@@H](C(O1)O)N)O)O)O",
            "Pyranose" -> <|
                "SymbolDescription" -> "Light Blue Crossed Square",
                "SymbolCode" -> {
                    CMYKColor[{Rational[41, 100], Rational[1, 20], Rational[3, 100], 0}], 
                    Rectangle[{0, 0}, {1, 1}], 
                    CMYKColor[{0, 0, 0, 0}], 
                    Triangle[{{0, 0}, {1, 0}, {0, 1}}]
                }, 
                "AnomericCarbonNumber" -> "C1", 
                "NucleophilePositions" -> {"C2N", "C3", "C4", "C6"}, 
                "\[Alpha]" -> <|
                    "PyranoseCodeName" -> "aDTalpN", 
                    "IsomericSMILES" -> "C([C@@H]1[C@@H]([C@@H]([C@@H]([C@H](O1)O)N)O)O)O", 
                    "IsomericSMILESSource" -> "https://pubchem.ncbi.nlm.nih.gov/compound/57131935"
                |>, 
                "\[Beta]" -> <|
                    "PyranoseCodeName" -> "bDTalpN", 
                    "IsomericSMILES" -> "C([C@@H]1[C@@H]([C@@H]([C@@H]([C@@H](O1)O)N)O)O)O", 
                    "IsomericSMILESSource" -> "https://pubchem.ncbi.nlm.nih.gov/compound/7048679"
                |>
            |>,
            "Furanose" -> <|
                "SymbolDescription" -> "Light Blue Crossed Square with Inscribed f",
                "SymbolCode" -> {
                    CMYKColor[{Rational[41, 100], Rational[1, 20], Rational[3, 100], 0}], 
                    Rectangle[{0, 0}, {1, 1}], 
                    CMYKColor[{0, 0, 0, 0}], 
                    Triangle[{{0, 0}, {1, 0}, {0, 1}}],
                    CMYKColor[1, 1, 1, 1], 
                    Inset[Style["f", FontSize -> Scaled[0.55]]]
                }, 
                "\[Alpha]" -> <|
                    "FuranoseCodeName" -> "aDTalfN", 
                    "IsomericSMILES" -> "N[C@H]1[C@@H](O)[C@H]([C@H](O)CO)O[C@@H]1O", 
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=aDTalfN&format=smiles"
                |>, 
                "\[Beta]" -> <|
                    "FuranoseCodeName" -> "bDTalfN", 
                    "IsomericSMILES" -> "N[C@H]1[C@@H](O)[C@H]([C@H](O)CO)O[C@H]1O", 
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=bDTalfN&format=smiles"
                |>
            |>
        |>,
        "L-Idosamine" -> <|
            "CodeName" -> "LIdoN", 
            "SmilesFromSNFG" -> "C([C@H]1[C@H]([C@@H]([C@H](C(O1)O)N)O)O)O", 
            "Pyranose" -> <|
                "SymbolDescription" -> "Brown Crossed Square", 
                "SymbolCode" -> {
                    CMYKColor[{Rational[8, 25], Rational[12, 25], Rational[19, 25], Rational[13, 100]}], 
                    Rectangle[{0, 0}, {1, 1}], 
                    CMYKColor[{0, 0, 0, 0}], 
                    Triangle[{{0, 0}, {1, 0}, {0, 1}}]
                }, 
                "AnomericCarbonNumber" -> "C1", 
                "NucleophilePositions" -> {"C2N", "C3", "C4", "C6"}, 
                "\[Alpha]" -> <|
                    "PyranoseCodeName" -> "aLIdopN", 
                    "IsomericSMILES" -> "C([C@H]1[C@H]([C@@H]([C@H]([C@@H](O1)O)N)O)O)O", 
                    "IsomericSMILESSource" -> "https://pubchem.ncbi.nlm.nih.gov/compound/40550316"
                |>, 
                "\[Beta]" -> <|
                    "PyranoseCodeName" -> "bLIdopN", 
                    "IsomericSMILES" -> "[CH2](O)[C@H](O1)[C@@H](O)[C@H](O)[C@@H](N)[C@@H](O)1", 
                    "IsomericSMILESSource" -> "https://csdb.glycoscience.ru/database/core/residues.php"
                |>
            |>,
            "Furanose" -> <|
                "SymbolDescription" -> "Brown Crossed Square with Inscribed f", 
                "SymbolCode" -> {
                    CMYKColor[{Rational[8, 25], Rational[12, 25], Rational[19, 25], Rational[13, 100]}], 
                    Rectangle[{0, 0}, {1, 1}], 
                    CMYKColor[{0, 0, 0, 0}], 
                    Triangle[{{0, 0}, {1, 0}, {0, 1}}],
                    CMYKColor[1, 1, 1, 1], 
                    Inset[Style["f", FontSize -> Scaled[0.55]]]
                }, 
                "\[Alpha]" -> <|
                    "FuranoseCodeName" -> "aLIdofN", 
                    "IsomericSMILES" -> "N[C@@H]1[C@@H](O)[C@@H]([C@@H](O)CO)O[C@H]1O", 
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=aLIdofN&format=smiles"
                |>, 
                "\[Beta]" -> <|
                    "FuranoseCodeName" -> "bLIdofN", 
                    "IsomericSMILES" -> "N[C@@H]1[C@@H](O)[C@@H]([C@@H](O)CO)O[C@@H]1O", 
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=bLIdofN&format=smiles"
                |>
            |>
        |>
    |>, 
    "Hexuronic Acid" -> <|
        "D-Glucuronic Acid" -> <|
            "CodeName" -> "DGlcA",
            "SmilesFromSNFG" -> "[C@@H]1([C@@H]([C@H](OC([C@@H]1O)O)C(=O)O)O)O",
            "Pyranose" -> <|
                "SymbolDescription" -> "Blue Divided Diamond", 
                "SymbolCode" -> {
                    CMYKColor[{1, Rational[1, 2], 0, 0}], 
                    Polygon[{
                        {0, 0.5}, 
                        {0.5, 0}, 
                        {1, 0.5}, 
                        {0.5, 1}
                    }], 
                    CMYKColor[{0, 0, 0, 0}], 
                    Triangle[{{0, 0.5}, {0.5, 0}, {1, 0.5}}]
                },
                "AnomericCarbonNumber" -> "C1", 
                "NucleophilePositions" -> {"C2", "C3", "C4", "C6A"}, 
                "\[Alpha]" -> <|
                    "PyranoseCodeName" -> "aDGlcpA",
                    "IsomericSMILES" -> "O=C(O)[C@H]1O[C@H](O)[C@H](O)[C@@H](O)[C@@H]1O", 
                    "IsomericSMILESSource" -> "https://www.chemspider.com/Chemical-Structure.392615.html"
                |>,
                "\[Beta]" -> <|
                    "PyranoseCodeName" -> "bDGlcpA", 
                    "IsomericSMILES" -> "O=C(O)[C@H]1O[C@@H](O)[C@H](O)[C@@H](O)[C@@H]1O", 
                    "IsomericSMILESSource" -> "https://www.chemspider.com/Chemical-Structure.390202.html"
                |>
            |>,
            "Furanose" -> <|
                "SymbolDescription" -> "Blue Divided Diamond with Inscribed f", 
                "SymbolCode" -> {
                    CMYKColor[{1, Rational[1, 2], 0, 0}], 
                    Polygon[{
                        {0, 0.5}, 
                        {0.5, 0}, 
                        {1, 0.5}, 
                        {0.5, 1}
                    }], 
                    CMYKColor[{0, 0, 0, 0}], 
                    Triangle[{{0, 0.5}, {0.5, 0}, {1, 0.5}}],
                    CMYKColor[1, 1, 1, 1], 
                    Inset[Style["f", FontSize -> Scaled[0.55]]]
                },
                "\[Alpha]" -> <|
                    "FuranoseCodeName" -> "aDGlcfA", 
                    "IsomericSMILES" -> "O=C(O)[C@@H](O)[C@H]1O[C@H](O)[C@H](O)[C@H]1O",
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=" <> "aDGlcfA" <> "&format=smiles"
                |>, 
                "\[Beta]" -> <|
                    "FuranoseCodeName" -> "bDGlcfA", 
                    "IsomericSMILES" -> "O=C(O)[C@@H](O)[C@H]1O[C@@H](O)[C@H](O)[C@H]1O", 
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=" <> "bDGlcfA" <> "&format=smiles"
                |>
            |>
        |>,
        "D-Mannuronic Acid" -> <|
            "CodeName" -> "DManA", 
            "SmilesFromSNFG" -> "[C@@H]1([C@@H]([C@H](OC([C@H]1O)O)C(=O)O)O)O",
            "Pyranose" -> <|
                "SymbolDescription" -> "Green Divided Diamond", 
                "SymbolCode" -> {
                    CMYKColor[{1, 0, 1, 0}], 
                    Polygon[{
                        {0, 0.5}, 
                        {0.5, 0}, 
                        {1, 0.5},
                        {0.5, 1}
                    }], 
                    CMYKColor[{0, 0, 0, 0}], 
                    Triangle[{{0, 0.5}, {0.5, 0}, {1, 0.5}}]
                },
                "AnomericCarbonNumber" -> "C1", 
                "NucleophilePositions" -> {"C2", "C3", "C4", "C6A"}, 
                "\[Alpha]" -> <|
                    "PyranoseCodeName" -> "aDManpA", 
                    "IsomericSMILES" -> "[C@@H]1([C@@H]([C@H](O[C@@H]([C@H]1O)O)C(=O)O)O)O", 
                    "IsomericSMILESSource" -> "https://pubchem.ncbi.nlm.nih.gov/compound/657117"
                |>, 
                "\[Beta]" -> <|
                    "PyranoseCodeName" -> "bDManpA", 
                    "IsomericSMILES" -> "[C](=O)(O)[C@@H](O1)[C@@H](O)[C@H](O)[C@H](O)[C@H](O)1", 
                    "IsomericSMILESSource" -> "https://csdb.glycoscience.ru/database/core/residues.php"
                |>
            |>,
            "Furanose" -> <|
                "SymbolDescription" -> "Green Divided Diamond with Inscribed f", 
                "SymbolCode" -> {
                    CMYKColor[{1, 0, 1, 0}], 
                    Polygon[{
                        {0, 0.5}, 
                        {0.5, 0}, 
                        {1, 0.5},
                        {0.5, 1}
                    }], 
                    CMYKColor[{0, 0, 0, 0}], 
                    Triangle[{{0, 0.5}, {0.5, 0}, {1, 0.5}}],
                    CMYKColor[1, 1, 1, 1], 
                    Inset[Style["f", FontSize -> Scaled[0.55]]]
                },
                "\[Alpha]" -> <|
                    "FuranoseCodeName" -> "aDManfA", 
                    "IsomericSMILES" -> "O=C(O)[C@@H](O)[C@H]1O[C@H](O)[C@@H](O)[C@H]1O",
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=" <> "aDManfA" <> "&format=smiles"
                |>, 
                "\[Beta]" -> <|
                    "FuranoseCodeName" -> "bDManfA", 
                    "IsomericSMILES" -> "O=C(O)[C@@H](O)[C@H]1O[C@@H](O)[C@@H](O)[C@H]1O", 
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=" <> "bDManfA" <> "&format=smiles"
                |>
            |>
        |>,
        "D-Galacturonic Acid" -> <|
            "CodeName" -> "DGalA", 
            "SmilesFromSNFG" -> "[C@@H]1([C@H]([C@H](OC([C@@H]1O)O)C(=O)O)O)O",
            "Pyranose" -> <|
                "SymbolDescription" -> "Yellow Divided Diamond", 
                "SymbolCode" -> {
                    CMYKColor[{0, Rational[3, 20], 1, 0}], 
                    Polygon[{
                        {0, 0.5}, 
                        {0.5, 0}, 
                        {1, 0.5}, 
                        {0.5, 1}
                    }], 
                    CMYKColor[{0, 0, 0, 0}], 
                    Triangle[{{0, 0.5}, {0.5, 0}, {1, 0.5}}]
                },
                "AnomericCarbonNumber" -> "C1", 
                "NucleophilePositions" -> {"C2", "C3", "C4", "C6A"}, 
                "\[Alpha]" -> <|
                    "PyranoseCodeName" -> "aDGalpA", 
                    "IsomericSMILES" -> "[C@@H]1([C@H]([C@H](O[C@@H]([C@@H]1O)O)C(=O)O)O)O",
                    "IsomericSMILESSource" -> "https://pubchem.ncbi.nlm.nih.gov/compound/alpha-D-GALACTURONIC-ACID"
                |>, 
                "\[Beta]" -> <|
                    "PyranoseCodeName" -> "bDGalpA", 
                    "IsomericSMILES" -> "[C@@H]1([C@H]([C@H](O[C@H]([C@@H]1O)O)C(=O)O)O)O", 
                    "IsomericSMILESSource" -> "https://pubchem.ncbi.nlm.nih.gov/compound/441476"
                |>
            |>,
            "Furanose" -> <|
                "SymbolDescription" -> "Yellow Divided Diamond with Inscribed f", 
                "SymbolCode" -> {
                    CMYKColor[{0, Rational[3, 20], 1, 0}], 
                    Polygon[{
                        {0, 0.5}, 
                        {0.5, 0}, 
                        {1, 0.5}, 
                        {0.5, 1}
                    }], 
                    CMYKColor[{0, 0, 0, 0}], 
                    Triangle[{{0, 0.5}, {0.5, 0}, {1, 0.5}}],
                    CMYKColor[1, 1, 1, 1], 
                    Inset[Style["f", FontSize -> Scaled[0.55]]]
                },
                "\[Alpha]" -> <|
                    "FuranoseCodeName" -> "aDGalfA", 
                    "IsomericSMILES" -> "O=C(O)[C@@H](O)[C@@H]1O[C@H](O)[C@H](O)[C@H]1O",
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=" <> "aDGalfA" <> "&format=smiles"
                |>, 
                "\[Beta]" -> <|
                    "FuranoseCodeName" -> "bDGalfA", 
                    "IsomericSMILES" -> "O=C(O)[C@@H](O)[C@@H]1O[C@@H](O)[C@H](O)[C@H]1O", 
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=" <> "bDGalfA" <> "&format=smiles"
                |>
            |>
        |>,
        "D-Guluronic Acid" -> <|
            "CodeName" -> "DGulA", 
            "SmilesFromSNFG" -> "[C@H]1([C@H]([C@H](OC([C@@H]1O)O)C(=O)O)O)O", 
            "Pyranose" -> <|
                "SymbolDescription" -> "Orange Divided Diamond", 
                "SymbolCode" -> {
                    CMYKColor[{0, Rational[13, 20], 1, 0}], 
                    Polygon[{
                        {0, 0.5}, 
                        {0.5, 0}, 
                        {1, 0.5}, 
                        {0.5, 1}
                    }], 
                    CMYKColor[{0, 0, 0, 0}], 
                    Triangle[{{0, 0.5}, {0.5, 0}, {1, 0.5}}]
                },
                "AnomericCarbonNumber" -> "C1", 
                "NucleophilePositions" -> {"C2", "C3", "C4", "C6A"}, 
                "\[Alpha]" -> <|
                    "PyranoseCodeName" -> "aDGulpA", 
                    "IsomericSMILES" -> "[C@H]1([C@H]([C@H](O[C@@H]([C@@H]1O)O)C(=O)O)O)O",
                    "IsomericSMILESSource" -> "https://pubchem.ncbi.nlm.nih.gov/compound/53638648"
                |>, 
                "\[Beta]" -> <|
                    "PyranoseCodeName" -> "bDGulpA", 
                    "IsomericSMILES" -> "[C@H]1([C@H]([C@H](O[C@H]([C@@H]1O)O)C(=O)O)O)O", 
                    "IsomericSMILESSource" -> "https://pubchem.ncbi.nlm.nih.gov/compound/90932219"
                |>
            |>,
            "Furanose" -> <|
                "SymbolDescription" -> "Orange Divided Diamond with Inscribed f", 
                "SymbolCode" -> {
                    CMYKColor[{0, Rational[13, 20], 1, 0}], 
                    Polygon[{
                        {0, 0.5}, 
                        {0.5, 0}, 
                        {1, 0.5}, 
                        {0.5, 1}
                    }], 
                    CMYKColor[{0, 0, 0, 0}], 
                    Triangle[{{0, 0.5}, {0.5, 0}, {1, 0.5}}],
                    CMYKColor[1, 1, 1, 1], 
                    Inset[Style["f", FontSize -> Scaled[0.55]]]
                }, 
                "\[Alpha]" -> <|
                    "FuranoseCodeName" -> "aDGulfA", 
                    "IsomericSMILES" -> "O=C(O)[C@@H](O)[C@@H]1O[C@H](O)[C@H](O)[C@@H]1O",
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=" <> "aDGulfA" <> "&format=smiles"
                |>, 
                "\[Beta]" -> <|
                    "FuranoseCodeName" -> "bDGulfA", 
                    "IsomericSMILES" -> "O=C(O)[C@@H](O)[C@@H]1O[C@@H](O)[C@H](O)[C@@H]1O", 
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=" <> "bDGulfA" <> "&format=smiles"
                |>
            |>
        |>,
        "L-Altruronic Acid" -> <|
            "CodeName" -> "LAltA", 
            "SmilesFromSNFG" -> "[C@@H]1([C@H]([C@@H](OC([C@@H]1O)O)C(=O)O)O)O",
            "Pyranose" -> <|
                "SymbolDescription" -> "Pink Divided Diamond", 
                "SymbolCode" -> {
                    CMYKColor[{0, Rational[47, 100], Rational[6, 25], 0}], 
                    Polygon[{{0, 0.5}, {0.5, 0}, {1, 0.5}, {0.5, 1}}], 
                    CMYKColor[{0, 0, 0, 0}], 
                    Triangle[{{0, 0.5}, {0.5, 0}, {1, 0.5}}]
                },
                "AnomericCarbonNumber" -> "C1", 
                "NucleophilePositions" -> {"C2", "C3", "C4", "C6A"}, 
                "\[Alpha]" -> <|
                    "PyranoseCodeName" -> "aLAltpA", 
                    "IsomericSMILES" -> "[C](=O)(O)[C@H](O1)[C@H](O)[C@H](O)[C@@H](O)[C@H](O)1", 
                    "IsomericSMILESSource" -> "https://csdb.glycoscience.ru/database/core/residues.php"
                |>, 
                "\[Beta]" -> <|
                    "PyranoseCodeName" -> "bLAltpA", 
                    "IsomericSMILES" -> "[C@@H]1([C@H]([C@@H](O[C@@H]([C@@H]1O)O)C(=O)O)O)O",
                    "IsomericSMILESSource" -> "https://pubchem.ncbi.nlm.nih.gov/compound/11869377"
                |>
            |>,
            "Furanose" -> <|
                "SymbolDescription" -> "Pink Divided Diamond with Inscribed f", 
                "SymbolCode" -> {
                    CMYKColor[{0, Rational[47, 100], Rational[6, 25], 0}], 
                    Polygon[{{0, 0.5}, {0.5, 0}, {1, 0.5}, {0.5, 1}}], 
                    CMYKColor[{0, 0, 0, 0}], 
                    Triangle[{{0, 0.5}, {0.5, 0}, {1, 0.5}}],
                    CMYKColor[1, 1, 1, 1], 
                    Inset[Style["f", FontSize -> Scaled[0.55]]]
                }, 
                "\[Alpha]" -> <|
                    "FuranoseCodeName" -> "aLAltfA", 
                    "IsomericSMILES" -> "O=C(O)[C@H](O)[C@@H]1O[C@@H](O)[C@H](O)[C@H]1O",
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=" <> "aLAltfA" <> "&format=smiles"
                |>, 
                "\[Beta]" -> <|
                    "FuranoseCodeName" -> "bLAltfA", 
                    "IsomericSMILES" -> "O=C(O)[C@H](O)[C@@H]1O[C@H](O)[C@H](O)[C@H]1O", 
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=" <> "bLAltfA" <> "&format=smiles"
                |>
            |>
        |>,
        "D-Alluronic Acid" -> <|
            "CodeName" -> "DAllA", 
            "SmilesFromSNFG" -> "[C@H]1([C@@H]([C@H](OC([C@@H]1O)O)C(=O)O)O)O",
            "Pyranose" -> <|
                "SymbolDescription" -> "Purple Divided Diamond", 
                "SymbolCode" -> {
                    CMYKColor[{Rational[19, 50], Rational[22, 25], 0, 0}], 
                    Polygon[{
                        {0, 0.5}, 
                        {0.5, 0},
                        {1, 0.5}, 
                        {0.5, 1}
                    }], 
                    CMYKColor[{0, 0, 0, 0}], 
                    Triangle[{{0, 0.5}, {0.5, 0}, {1, 0.5}}]
                },
                "AnomericCarbonNumber" -> "C1", 
                "NucleophilePositions" -> {"C2", "C3", "C4", "C6A"}, 
                "\[Alpha]" -> <|
                    "PyranoseCodeName" -> "aDAllpA", 
                    "IsomericSMILES" -> "[C@H]1([C@@H]([C@H](O[C@@H]([C@@H]1O)O)C(=O)O)O)O", 
                    "IsomericSMILESSource" -> "https://pubchem.ncbi.nlm.nih.gov/compound/6336198"|>, 
                "\[Beta]" -> <|
                    "PyranoseCodeName" -> "bDAllpA", 
                    "IsomericSMILES" -> "[C@H]1([C@@H]([C@H](O[C@H]([C@@H]1O)O)C(=O)O)O)O", 
                    "IsomericSMILESSource" -> "https://pubchem.ncbi.nlm.nih.gov/compound/12305819"
                |>
            |>,
            "Furanose" -> <|
                "SymbolDescription" -> "Purple Divided Diamond with Inscribed f", 
                "SymbolCode" -> {
                    CMYKColor[{Rational[19, 50], Rational[22, 25], 0, 0}], 
                    Polygon[{
                        {0, 0.5}, 
                        {0.5, 0},
                        {1, 0.5}, 
                        {0.5, 1}
                    }], 
                    CMYKColor[{0, 0, 0, 0}], 
                    Triangle[{{0, 0.5}, {0.5, 0}, {1, 0.5}}],
                    CMYKColor[1, 1, 1, 1], 
                    Inset[Style["f", FontSize -> Scaled[0.55]]]
                }, 
                "\[Alpha]" -> <|
                    "FuranoseCodeName" -> "aDAllfA", 
                    "IsomericSMILES" -> "O[C@@H]1[C@H](O)[C@H](O)[C@H](O1)[C@H](O)C(=O)O",
                    "IsomericSMILESSource" -> "https://www.ebi.ac.uk/opsin/ws/" <> URLEncode["alpha-D-allo-hexofuranuronic acid"] <> ".smi"
                |>, 
                "\[Beta]" -> <|
                    "FuranoseCodeName" -> "bDAllfA", 
                    "IsomericSMILES" -> "O[C@H]1[C@H](O)[C@H](O)[C@H](O1)[C@H](O)C(=O)O", 
                    "IsomericSMILESSource" -> "https://www.ebi.ac.uk/opsin/ws/" <> URLEncode["beta-D-allo-hexofuranuronic acid"] <> ".smi"
                |>
            |>
        |>,
        "D-Taluronic Acid" -> <|
            "CodeName" -> "DTalA",
            "SmilesFromSNFG" -> "[C@@H]1([C@H]([C@H](OC([C@H]1O)O)C(=O)O)O)O", 
            "Pyranose" -> <|
                "SymbolDescription" -> "Light Blue Divided Diamond",
                "SymbolCode" -> {
                    CMYKColor[{Rational[41, 100], Rational[1, 20], Rational[3, 100], 0}], 
                    Polygon[{
                        {0, 0.5}, 
                        {0.5, 0},
                        {1, 0.5},
                        {0.5, 1}
                    }], 
                    CMYKColor[{0, 0, 0, 0}], 
                    Triangle[{{0, 0.5}, {0.5, 0}, {1, 0.5}}]
                },
                "AnomericCarbonNumber" -> "C1", 
                "NucleophilePositions" -> {"C2", "C3", "C4", "C6A"}, 
                "\[Alpha]" -> <|
                    "PyranoseCodeName" -> "aDTalpA", 
                    "IsomericSMILES" -> "[C@@H]1([C@H]([C@H](O[C@@H]([C@H]1O)O)C(=O)O)O)O",
                    "IsomericSMILESSource" -> "https://pubchem.ncbi.nlm.nih.gov/compound/72706120"
                |>, 
                "\[Beta]" -> <|
                    "PyranoseCodeName" -> "bDTalpA", 
                    "IsomericSMILES" -> "[C@@H]1([C@H]([C@H](O[C@H]([C@H]1O)O)C(=O)O)O)O", 
                    "IsomericSMILESSource" -> "https://pubchem.ncbi.nlm.nih.gov/compound/71774569"
                |>
            |>,
            "Furanose" -> <|
                "SymbolDescription" -> "Light Blue Divided Diamond with Inscribed f",
                "SymbolCode" -> {
                    CMYKColor[{Rational[41, 100], Rational[1, 20], Rational[3, 100], 0}], 
                    Polygon[{
                        {0, 0.5}, 
                        {0.5, 0},
                        {1, 0.5},
                        {0.5, 1}
                    }], 
                    CMYKColor[{0, 0, 0, 0}], 
                    Triangle[{{0, 0.5}, {0.5, 0}, {1, 0.5}}],
                    CMYKColor[1, 1, 1, 1], 
                    Inset[Style["f", FontSize -> Scaled[0.55]]]
                }, 
                "\[Alpha]" -> <|
                    "FuranoseCodeName" -> "aDTalfA", 
                    "IsomericSMILES" -> "O=C(O)[C@@H](O)[C@@H]1O[C@H](O)[C@@H](O)[C@H]1O",
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=" <> "aDTalfA" <> "&format=smiles"
                |>, 
                "\[Beta]" -> <|
                    "FuranoseCodeName" -> "bDTalfA", 
                    "IsomericSMILES" -> "O=C(O)[C@@H](O)[C@@H]1O[C@@H](O)[C@@H](O)[C@H]1O", 
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=" <> "bDTalfA" <> "&format=smiles"
                |>
            |>
        |>, 
        "L-Iduronic Acid" -> <|
            "CodeName" -> "LIdoA", 
            "SmilesFromSNFG" -> "[C@@H]1([C@@H]([C@@H](OC([C@@H]1O)O)C(=O)O)O)O", 
            "Pyranose" -> <|
                "SymbolDescription" -> "Brown Divided Diamond", 
                "SymbolCode" -> {
                    CMYKColor[{Rational[8, 25], Rational[12, 25], Rational[19, 25], Rational[13, 100]}], 
                    Polygon[{{0, 0.5}, {0.5, 0}, {1, 0.5}, {0.5, 1}}], 
                    CMYKColor[{0, 0, 0, 0}], Triangle[{{0, 0.5}, {0.5, 0}, {1, 0.5}}]
                },
                "AnomericCarbonNumber" -> "C1", 
                "NucleophilePositions" -> {"C2", "C3", "C4", "C6A"}, 
                "\[Alpha]" -> <|
                    "PyranoseCodeName" -> "aLIdopA", 
                    "IsomericSMILES" -> "[C@@H]1([C@@H]([C@@H](O[C@H]([C@@H]1O)O)C(=O)O)O)O",
                    "IsomericSMILESSource" -> "https://pubchem.ncbi.nlm.nih.gov/compound/446102"
                |>, 
                "\[Beta]" -> <|
                    "PyranoseCodeName" -> "bLIdopA", 
                    "IsomericSMILES" -> "[C@@H]1([C@@H]([C@@H](O[C@@H]([C@@H]1O)O)C(=O)O)O)O", 
                    "IsomericSMILESSource" -> "https://pubchem.ncbi.nlm.nih.gov/compound/11869375"
                |>
            |>,
            "Furanose" -> <|
                "SymbolDescription" -> "Brown Divided Diamond with Inscribed f", 
                "SymbolCode" -> {
                    CMYKColor[{Rational[8, 25], Rational[12, 25], Rational[19, 25], Rational[13, 100]}], 
                    Polygon[{{0, 0.5}, {0.5, 0}, {1, 0.5}, {0.5, 1}}], 
                    CMYKColor[{0, 0, 0, 0}], Triangle[{{0, 0.5}, {0.5, 0}, {1, 0.5}}],
                    CMYKColor[1, 1, 1, 1], 
                    Inset[Style["f", FontSize -> Scaled[0.55]]]
                },
                "\[Alpha]" -> <|
                    "FuranoseCodeName" -> "aLIdofA", 
                    "IsomericSMILES" -> "O=C(O)[C@H](O)[C@H]1O[C@@H](O)[C@H](O)[C@H]1O",
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=" <> "aLIdofA" <> "&format=smiles"
                |>, 
                "\[Beta]" -> <|
                    "FuranoseCodeName" -> "bLIdofA", 
                    "IsomericSMILES" -> "O=C(O)[C@H](O)[C@H]1O[C@H](O)[C@H](O)[C@H]1O", 
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=" <> "bLIdofA" <> "&format=smiles"
                |>
            |>
        |>
    |>,
    "Deoxyhexose" -> <|
        "D-Quinovose" -> <|
            "CodeName" -> "DQui",
            "SmilesFromSNFG" -> "C[C@@H]1[C@H]([C@@H]([C@H](C(O1)O)O)O)O", 
            "Pyranose" -> <|
                "SymbolDescription" -> "Blue Filled Triangle", 
                "SymbolCode" -> {
                    CMYKColor[{1, Rational[1, 2], 0, 0}], 
                    Triangle[{{0, 0}, {1, 0}, {0.5, 1}}]
                }, 
                "AnomericCarbonNumber" -> "C1", 
                "NucleophilePositions" -> {"C2", "C3", "C4"}, 
                "\[Alpha]" -> <|
                    "PyranoseCodeName" -> "aDQuip", 
                    "IsomericSMILES" -> "C[C@@H]1[C@H]([C@@H]([C@H]([C@H](O1)O)O)O)O", 
                    "IsomericSMILESSource" -> "https://pubchem.ncbi.nlm.nih.gov/compound/441480"
                |>,
                "\[Beta]" -> <|
                    "PyranoseCodeName" -> "bDQuip", 
                    "IsomericSMILES" -> "C[C@@H]1[C@H]([C@@H]([C@H]([C@@H](O1)O)O)O)O",
                    "IsomericSMILESSource" -> "https://pubchem.ncbi.nlm.nih.gov/compound/447182"
                |>
            |>,
            "Furanose" -> <|
                "SymbolDescription" -> "Blue Filled Triangle with Inscribed f", 
                "SymbolCode" -> {
                    CMYKColor[{1, Rational[1, 2], 0, 0}], 
                    Triangle[{{0, 0}, {1, 0}, {0.5, 1}}],
                    CMYKColor[1, 1, 1, 1], 
                    Inset[Style["f", FontSize -> Scaled[0.55]]]
                }, 
                "\[Alpha]" -> <|
                    "FuranoseCodeName" -> "aDQuif", 
                    "IsomericSMILES" -> "C[C@@H](O)[C@H]1O[C@H](O)[C@H](O)[C@H]1O",
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=" <> "aDQuif" <> "&format=smiles"
                |>, 
                "\[Beta]" -> <|
                    "FuranoseCodeName" -> "bDQuif", 
                    "IsomericSMILES" -> "C[C@@H](O)[C@H]1O[C@@H](O)[C@H](O)[C@H]1O", 
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=" <> "bDQuif" <> "&format=smiles"
                |>
            |>
        |>, 
        "L-Rhamnose" -> <|
            "CodeName" -> "LRha", 
            "SmilesFromSNFG" -> "C[C@H]1[C@@H]([C@H]([C@H](C(O1)O)O)O)O",
            "Pyranose" -> <|
                "SymbolDescription" -> "Green Filled Triangle", 
                "SymbolCode" -> {
                    CMYKColor[{1, 0, 1, 0}], 
                    Triangle[{{0, 0}, {1, 0}, {0.5, 1}}]
                }, 
                "AnomericCarbonNumber" -> "C1", 
                "NucleophilePositions" -> {"C2", "C3", "C4"}, 
                "\[Alpha]" -> <|
                    "PyranoseCodeName" -> "aLRhap", 
                    "IsomericSMILES" -> "C[C@H]1[C@@H]([C@H]([C@H]([C@@H](O1)O)O)O)O", 
                    "IsomericSMILESSource" -> "https://pubchem.ncbi.nlm.nih.gov/compound/439710"
                |>, 
                "\[Beta]" -> <|
                    "PyranoseCodeName" -> "bLRhap", 
                    "IsomericSMILES" -> "C[C@H]1[C@@H]([C@H]([C@H]([C@H](O1)O)O)O)O", 
                    "IsomericSMILESSource" -> "https://pubchem.ncbi.nlm.nih.gov/compound/439730"
                |>
            |>,
            "Furanose" -> <|
                "SymbolDescription" -> "Green Filled Triangle with Inscribed f", 
                "SymbolCode" -> {
                    CMYKColor[{1, 0, 1, 0}], 
                    Triangle[{{0, 0}, {1, 0}, {0.5, 1}}],
                    CMYKColor[1, 1, 1, 1], 
                    Inset[Style["f", FontSize -> Scaled[0.55]]]
                },
                "\[Alpha]" -> <|
                    "FuranoseCodeName" -> "aLRhaf", 
                    "IsomericSMILES" -> "C[C@H](O)[C@@H]1O[C@@H](O)[C@H](O)[C@@H]1O",
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=" <> "aLRhaf" <> "&format=smiles"
                |>, 
                "\[Beta]" -> <|
                    "FuranoseCodeName" -> "bLRhaf", 
                    "IsomericSMILES" -> "C[C@H](O)[C@@H]1O[C@H](O)[C@H](O)[C@@H]1O", 
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=" <> "bLRhaf" <> "&format=smiles"
                |>
            |>
        |>,
        "6-Deoxy-D-Gulose" -> <|
            "CodeName" -> "6dDGul", 
            "SmilesFromSNFG" -> "C[C@@H]1[C@@H]([C@H]([C@H](C(O1)O)O)O)O", 
            "Pyranose" -> <|
                "SymbolDescription" -> "Orange Filled Triangle", 
                "SymbolCode" -> {
                    CMYKColor[{0, Rational[13, 20], 1, 0}], 
                    Triangle[{{0, 0}, {1, 0}, {0.5, 1}}]
                }, 
                "AnomericCarbonNumber" -> "C1", 
                "NucleophilePositions" -> {"C2", "C3", "C4"}, 
                "\[Alpha]" -> <|
                    "PyranoseCodeName" -> "a6dDGulp", 
                    "IsomericSMILES" -> "[CH3][C@@H](O1)[C@H](O)[C@@H](O)[C@@H](O)[C@@H](O)1", 
                    "IsomericSMILESSource" -> "https://csdb.glycoscience.ru/database/core/residues.php"
                |>,
                "\[Beta]" -> <|
                    "PyranoseCodeName" -> "b6dDGulp", 
                    "IsomericSMILES" -> "[CH3][C@@H](O1)[C@H](O)[C@@H](O)[C@@H](O)[C@H](O)1", 
                    "IsomericSMILESSource" -> "https://csdb.glycoscience.ru/database/core/residues.php"
                |>
            |>,
            "Furanose" -> <|
                "SymbolDescription" -> "Orange Filled Triangle with Inscribed f", 
                "SymbolCode" -> {
                    CMYKColor[{0, Rational[13, 20], 1, 0}], 
                    Triangle[{{0, 0}, {1, 0}, {0.5, 1}}],
                    CMYKColor[1, 1, 1, 1], 
                    Inset[Style["f", FontSize -> Scaled[0.55]]]
                }, 
                "\[Alpha]" -> <|
                    "FuranoseCodeName" -> "aD6dGulf",  
                    "IsomericSMILES" -> "C[C@@H](O)[C@@H]1O[C@H](O)[C@H](O)[C@@H]1O",  
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=aD6dGulf&format=smiles"
                |>, 
                "\[Beta]" -> <|
                    "FuranoseCodeName" -> "bD6dGulf",  
                    "IsomericSMILES" -> "C[C@@H](O)[C@@H]1O[C@@H](O)[C@H](O)[C@@H]1O",  
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=bD6dGulf&format=smiles"
                |>
            |>
        |>,
        "6-Deoxy-L-Altrose" -> <|
            "CodeName" -> "6dLAlt", 
            "SmilesFromSNFG" -> "C[C@H]1[C@@H]([C@@H]([C@H](C(O1)O)O)O)O", 
            "Pyranose" -> <|
                "SymbolDescription" -> "Pink Filled Triangle",
                "SymbolCode" -> {
                    CMYKColor[{0, Rational[47, 100], Rational[6, 25], 0}], 
                    Triangle[{{0, 0}, {1, 0}, {0.5, 1}}]
                }, 
                "AnomericCarbonNumber" -> "C1",
                "NucleophilePositions" -> {"C2", "C3", "C4"}, 
                "\[Alpha]" -> <|
                    "PyranoseCodeName" -> "a6dLAltp", 
                    "IsomericSMILES" -> "[CH3][C@H](O1)[C@H](O)[C@H](O)[C@@H](O)[C@H](O)1", 
                    "IsomericSMILESSource" -> "https://csdb.glycoscience.ru/database/core/residues.php"
                |>, 
                "\[Beta]" -> <|
                    "PyranoseCodeName" -> "b6dLAltp", 
                    "IsomericSMILES" -> "[CH3][C@H](O1)[C@H](O)[C@H](O)[C@@H](O)[C@@H](O)1",
                    "IsomericSMILESSource" -> "https://csdb.glycoscience.ru/database/core/residues.php"
                |>
            |>,
            "Furanose" -> <|
                "SymbolDescription" -> "Pink Filled Triangle with Inscribed f",
                "SymbolCode" -> {
                    CMYKColor[{0, Rational[47, 100], Rational[6, 25], 0}], 
                    Triangle[{{0, 0}, {1, 0}, {0.5, 1}}],
                    CMYKColor[1, 1, 1, 1], 
                    Inset[Style["f", FontSize -> Scaled[0.55]]]
                },
                "\[Alpha]" -> <|
                    "FuranoseCodeName" -> "aL6dAltf",  
                    "IsomericSMILES" -> "C[C@H](O)[C@@H]1O[C@@H](O)[C@H](O)[C@H]1O",  
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=aL6dAltf&format=smiles"
                |>, 
                "\[Beta]" -> <|
                    "FuranoseCodeName" -> "bL6dAltf",  
                    "IsomericSMILES" -> "C[C@H](O)[C@@H]1O[C@H](O)[C@H](O)[C@H]1O",  
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=bL6dAltf&format=smiles"
                |>
            |>
        |>,
        "6-Deoxy-D-Talose" -> <|
            "CodeName" -> "6dDTal", 
            "SmilesFromSNFG" -> "C[C@@H]1[C@@H]([C@@H]([C@@H](C(O1)O)O)O)O", 
            "Pyranose" -> <|
                "SymbolDescription" -> "Light Blue Filled Triangle",
                "SymbolCode" -> {
                    CMYKColor[{Rational[41, 100], Rational[1, 20], Rational[3, 100], 0}], 
                    Triangle[{{0, 0}, {1, 0}, {0.5, 1}}]
                }, 
                "AnomericCarbonNumber" -> "C1", 
                "NucleophilePositions" -> {"C2", "C3", "C4"}, 
                "\[Alpha]" -> <|
                    "PyranoseCodeName" -> "a6dDTalp", 
                    "IsomericSMILES" -> "C[C@H]1O[C@H](O)[C@@H](O)[C@@H](O)[C@H]1O",
                    "IsomericSMILESSource" -> "https://csdb.glycoscience.ru/snfgedit/snfgedit.html?expert=0&destination=structure&structure=aD6dTalp&st2=MONO"
                |>, 
                "\[Beta]" -> <|
                    "PyranoseCodeName" -> "b6dDTalp", 
                    "IsomericSMILES" -> "C[C@H]1O[C@@H](O)[C@@H](O)[C@@H](O)[C@H]1O", 
                    "IsomericSMILESSource" -> "https://csdb.glycoscience.ru/snfgedit/snfgedit.html?expert=0&destination=structure&structure=bD6dTalp&st2=MONO"
                |>
            |>,
            "Furanose" -> <|
                "SymbolDescription" -> "Light Blue Filled Triangle with Inscribed f",
                "SymbolCode" -> {
                    CMYKColor[{Rational[41, 100], Rational[1, 20], Rational[3, 100], 0}], 
                    Triangle[{{0, 0}, {1, 0}, {0.5, 1}}],
                    CMYKColor[1, 1, 1, 1], 
                    Inset[Style["f", FontSize -> Scaled[0.55]]]
                },  
                "\[Alpha]" -> <|
                    "FuranoseCodeName" -> "aD6dTalf",  
                    "IsomericSMILES" -> "C[C@@H](O)[C@@H]1O[C@H](O)[C@@H](O)[C@H]1O",  
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=aD6dTalf&format=smiles"
                |>, 
                "\[Beta]" -> <|
                    "FuranoseCodeName" -> "bD6dTalf",  
                    "IsomericSMILES" -> "C[C@@H](O)[C@@H]1O[C@@H](O)[C@@H](O)[C@H]1O",  
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=bD6dTalf&format=smiles"
                |>
            |>
        |>, 
        "L-Fucose" -> <|
            "CodeName" -> "LFuc", 
            "SmilesFromSNFG" -> "C[C@H]1[C@H]([C@H]([C@@H](C(O1)O)O)O)O", 
            "Pyranose" -> <|
                "SymbolDescription" -> "Red Filled Triangle", 
                "SymbolCode" -> {
                    CMYKColor[{0, 1, 1, 0}], 
                    Triangle[{{0, 0}, {1, 0}, {0.5, 1}}]
                }, 
                "AnomericCarbonNumber" -> "C1", 
                "NucleophilePositions" -> {"C2", "C3", "C4"}, 
                "\[Alpha]" -> <|
                    "PyranoseCodeName" -> "aLFucp", 
                    "IsomericSMILES" -> "C[C@H]1[C@H]([C@H]([C@@H]([C@@H](O1)O)O)O)O", 
                    "IsomericSMILESSource" -> "https://pubchem.ncbi.nlm.nih.gov/compound/439554"
                |>, 
                "\[Beta]" -> <|
                    "PyranoseCodeName" -> "bLFucp", 
                    "IsomericSMILES" -> "C[C@H]1[C@H]([C@H]([C@@H]([C@H](O1)O)O)O)O", 
                    "IsomericSMILESSource" -> "https://pubchem.ncbi.nlm.nih.gov/compound/444863"
                |>
            |>,
            "Furanose" -> <|
                "SymbolDescription" -> "Red Filled Triangle with Inscribed f", 
                "SymbolCode" -> {
                    CMYKColor[{0, 1, 1, 0}], 
                    Triangle[{{0, 0}, {1, 0}, {0.5, 1}}],
                    CMYKColor[1, 1, 1, 1], 
                    Inset[Style["f", FontSize -> Scaled[0.55]]]
                },
                "\[Alpha]" -> <|
                    "FuranoseCodeName" -> "aLFucf", 
                    "IsomericSMILES" -> "C[C@H](O)[C@H]1O[C@@H](O)[C@@H](O)[C@@H]1O",
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=" <> "aLFucf" <> "&format=smiles"
                |>, 
                "\[Beta]" -> <|
                    "FuranoseCodeName" -> "bLFucf", 
                    "IsomericSMILES" -> "C[C@H](O)[C@H]1O[C@H](O)[C@@H](O)[C@@H]1O", 
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=" <> "bLFucf" <> "&format=smiles"
                |>
            |>
        |>
    |>,
    "N-Acetyl-Deoxyhexose" -> <|
        "N-Acetyl-D-Quinovosamine" -> <|
            "CodeName" -> "DQuiNAc", 
            "SmilesFromSNFG" -> "C[C@@H]1[C@H]([C@@H]([C@H](C(O1)O)NC(=O)C)O)O",
            "Pyranose" -> <|
                "SymbolDescription" -> "Blue Divided Triangle", 
                "SymbolCode" -> {
                    CMYKColor[{1, Rational[1, 2], 0, 0}], 
                    Triangle[{{0, 0}, {1, 0}, {0.5, 1}}], 
                    CMYKColor[{0, 0, 0, 0}],
                    Triangle[{{0, 0}, {0.5, 0}, {0.5, 1}}]
                },
                "AnomericCarbonNumber" -> "C1", 
                "NucleophilePositions" -> {"C3", "C4"}, 
                "\[Alpha]" -> <|
                    "PyranoseCodeName" -> "aDQuipNAc",
                    "IsomericSMILES" -> "C[C@@H]1([C@@H](O)[C@@H]([C@H]([C@@H](O)O1)NC(C)=O)O)", 
                    "IsomericSMILESSource" -> "https://www.biocyc.org/compound?orgid=META&id=CPD-15695"
                |>, 
                "\[Beta]" -> <|
                    "PyranoseCodeName" -> "bDQuipNAc", 
                    "IsomericSMILES" -> "CC(=O)N[C@@H]1[C@@H](O)[C@H](O)[C@@H](C)O[C@H]1O", 
                    "IsomericSMILESSource" -> "https://csdb.glycoscience.ru/snfgedit/snfgedit.html?expert=0&destination=structure&structure=Ac(1-2)bDQuipN&st2=MONO"
                |>
            |>,
            "Furanose" -> <|
                "SymbolDescription" -> "Blue Divided Triangle with Inscribed f", 
                "SymbolCode" -> {
                    CMYKColor[{1, Rational[1, 2], 0, 0}], 
                    Triangle[{{0, 0}, {1, 0}, {0.5, 1}}], 
                    CMYKColor[{0, 0, 0, 0}],
                    Triangle[{{0, 0}, {0.5, 0}, {0.5, 1}}],
                    CMYKColor[1, 1, 1, 1], 
                    Inset[Style["f", FontSize -> Scaled[0.55]]]
                },
                "\[Alpha]" -> <|
                    "FuranoseCodeName" -> "aDQuifNAc", 
                    "IsomericSMILES" -> "CC(=O)N[C@@H]1[C@@H](O)[C@@H]([C@@H](C)O)O[C@@H]1O",
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=" <> "Ac(1-2)aDQuifN" <> "&format=smiles"
                |>, 
                (* found a bug and now I have to fix it on a day when CSDB seems to be down --> OPSIN here we come *)
                "\[Beta]" -> <|
                    "FuranoseCodeName" -> "bDQuifNAc", 
                    "IsomericSMILES" -> "C(C)(=O)N[C@H]1[C@H](O)O[C@@H]([C@@H]1O)[C@H](O)C", 
                    "IsomericSMILESSource" -> "https://www.ebi.ac.uk/opsin/ws/" <> "2-acetamido-2,6-dideoxy-beta-D-gluco-hexofuranose" <> ".smi"
                |>
            |>
        |>, 
        "N-Acetyl-L-Rhamnosamine" -> <|
            "CodeName" -> "LRhaNAc", 
            "SmilesFromSNFG" -> "C[C@H]1[C@@H]([C@H]([C@H](C(O1)O)NC(=O)C)O)O",
            "Pyranose" -> <|
                "SymbolDescription" -> "Green Divided Triangle", 
                "SymbolCode" -> {
                    CMYKColor[{1, 0, 1, 0}], 
                    Triangle[{{0, 0}, {1, 0}, {0.5, 1}}], 
                    CMYKColor[{0, 0, 0, 0}], 
                    Triangle[{{0, 0}, {0.5, 0}, {0.5, 1}}]
                },
                "AnomericCarbonNumber" -> "C1", 
                "NucleophilePositions" -> {"C3", "C4"}, 
                "\[Alpha]" -> <|
                    "PyranoseCodeName" -> "aLRhapNAc", 
                    "IsomericSMILES" -> "C[C@H]1[C@@H]([C@H]([C@H]([C@@H](O1)O)NC(=O)C)O)O", 
                    "IsomericSMILESSource" -> "https://pubchem.ncbi.nlm.nih.gov/compound/91853317"
                |>, 
                "\[Beta]" -> <|
                    "PyranoseCodeName" -> "bLRhapNAc", 
                    "IsomericSMILES" -> "C[C@H]1[C@@H]([C@H]([C@H]([C@H](O1)O)NC(=O)C)O)O", 
                    "IsomericSMILESSource" -> "https://pubchem.ncbi.nlm.nih.gov/compound/90658508"
                |>
            |>,
            "Furanose" -> <|
                "SymbolDescription" -> "Green Divided Triangle with Inscribed f", 
                "SymbolCode" -> {
                    CMYKColor[{1, 0, 1, 0}], 
                    Triangle[{{0, 0}, {1, 0}, {0.5, 1}}], 
                    CMYKColor[{0, 0, 0, 0}], 
                    Triangle[{{0, 0}, {0.5, 0}, {0.5, 1}}],
                    CMYKColor[1, 1, 1, 1], 
                    Inset[Style["f", FontSize -> Scaled[0.55]]]
                }, 
                "\[Alpha]" -> <|
                    "FuranoseCodeName" -> "aLRhafNAc", 
                    "IsomericSMILES" -> "CC(=O)N[C@@H]1[C@H](O)[C@H]([C@H](C)O)O[C@H]1O",
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=" <> "Ac(1-2)aLRhafN" <> "&format=smiles"
                |>, 
                "\[Beta]" -> <|
                    "FuranoseCodeName" -> "bLRhafNAc", 
                    "IsomericSMILES" -> "CC(=O)N[C@@H]1[C@H](O)[C@H]([C@H](C)O)O[C@@H]1O", 
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=" <> "Ac(1-2)bLRhafN" <> "&format=smiles"
                |>
            |>
        |>,
        "N-Acetyl-6-Deoxy-L-Altrosamine" -> <|
            "CodeName" -> "6dLAltNAc", 
            "SmilesFromSNFG" -> "C[C@H]1[C@@H]([C@@H]([C@H](C(O1)O)NC(=O)C)O)O",
            "Pyranose" -> <|
                "SymbolDescription" -> "Pink Divided Triangle", 
                "SymbolCode" -> {
                    CMYKColor[{0, Rational[47, 100], Rational[6, 25], 0}], 
                    Triangle[{{0, 0}, {1, 0}, {0.5, 1}}], 
                    CMYKColor[{0, 0, 0, 0}], 
                    Triangle[{{0, 0}, {0.5, 0}, {0.5, 1}}]
                },
                "AnomericCarbonNumber" -> "C1", 
                "NucleophilePositions" -> {"C3", "C4"}, 
                "\[Alpha]" -> <|
                    "PyranoseCodeName" -> "a6dLAltpNAc", 
                    "IsomericSMILES" -> "C[C@H]1[C@@H]([C@@H]([C@H]([C@@H](O1)O)NC(=O)C)O)O",
                    "IsomericSMILESSource" -> "https://pubchem.ncbi.nlm.nih.gov/compound/156616200"
                |>, 
                "\[Beta]" -> <|
                    "PyranoseCodeName" -> "b6dLAltpNAc", 
                    "IsomericSMILES" -> "C[C@H]1[C@@H]([C@@H]([C@H]([C@H](O1)O)NC(=O)C)O)O", 
                    "IsomericSMILESSource" -> "https://pubchem.ncbi.nlm.nih.gov/compound/156616077"
                |>
            |>,
            "Furanose" -> <|
                "SymbolDescription" -> "Pink Divided Triangle with Inscribed f", 
                "SymbolCode" -> {
                    CMYKColor[{0, Rational[47, 100], Rational[6, 25], 0}], 
                    Triangle[{{0, 0}, {1, 0}, {0.5, 1}}], 
                    CMYKColor[{0, 0, 0, 0}], 
                    Triangle[{{0, 0}, {0.5, 0}, {0.5, 1}}],
                    CMYKColor[1, 1, 1, 1], 
                    Inset[Style["f", FontSize -> Scaled[0.55]]]
                }, 
                "\[Alpha]" -> <|
                    "FuranoseCodeName" -> "aL6dAltfNAc", 
                    "IsomericSMILES" -> "CC(=O)N[C@@H]1[C@@H](O)[C@H]([C@H](C)O)O[C@H]1O",
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=" <> "Ac(1-2)aL6dAltfN" <> "&format=smiles"
                |>, 
                "\[Beta]" -> <|
                    "FuranoseCodeName" -> "bL6dAltfNAc", 
                    "IsomericSMILES" -> "CC(=O)N[C@@H]1[C@@H](O)[C@H]([C@H](C)O)O[C@@H]1O", 
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=" <> "Ac(1-2)bL6dAltfN" <> "&format=smiles"
                |>
            |>
        |>, 
        "N-Acetyl-6-Deoxy-D-Talosamine" -> <|
            "CodeName" -> "6dDTalNAc", 
            "SmilesFromSNFG" -> "C[C@@H]1[C@@H]([C@@H]([C@@H](C(O1)O)NC(=O)C)O)O", 
            "Pyranose" -> <|
                "SymbolDescription" -> "Light Blue Divided Triangle", 
                "SymbolCode" -> {
                    CMYKColor[{Rational[41, 100], Rational[1, 20], Rational[3, 100], 0}], 
                    Triangle[{{0, 0}, {1, 0}, {0.5, 1}}], 
                    CMYKColor[{0, 0, 0, 0}], 
                    Triangle[{{0, 0}, {0.5, 0}, {0.5, 1}}]
                },
                "AnomericCarbonNumber" -> "C1", 
                "NucleophilePositions" -> {"C3", "C4"}, 
                "\[Alpha]" -> <|
                    "PyranoseCodeName" -> "a6dDTalpNAc", 
                    "IsomericSMILES" -> "C[C@@H]1[C@@H]([C@@H]([C@@H]([C@H](O1)O)NC(=O)C)O)O", 
                    "IsomericSMILESSource" -> "https://pubchem.ncbi.nlm.nih.gov/compound/156616201"
                |>, 
                "\[Beta]" -> <|
                    "PyranoseCodeName" -> "b6dDTalpNAc", 
                    "IsomericSMILES" -> "C[C@@H]1[C@@H]([C@@H]([C@@H]([C@@H](O1)O)NC(=O)C)O)O", 
                    "IsomericSMILESSource" -> "https://pubchem.ncbi.nlm.nih.gov/compound/124350738"
                |>
            |>,
            "Furanose" -> <|
                "SymbolDescription" -> "Light Blue Divided Triangle with Inscribed f", 
                "SymbolCode" -> {
                    CMYKColor[{Rational[41, 100], Rational[1, 20], Rational[3, 100], 0}], 
                    Triangle[{{0, 0}, {1, 0}, {0.5, 1}}], 
                    CMYKColor[{0, 0, 0, 0}], 
                    Triangle[{{0, 0}, {0.5, 0}, {0.5, 1}}],
                    CMYKColor[1, 1, 1, 1], 
                    Inset[Style["f", FontSize -> Scaled[0.55]]]
                }, 
                "\[Alpha]" -> <|
                    "FuranoseCodeName" -> "aD6dTalfNAc", 
                    "IsomericSMILES" -> "CC(=O)N[C@H]1[C@@H](O)[C@H]([C@@H](C)O)O[C@@H]1O",
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=" <> "Ac(1-2)aD6dTalfN" <> "&format=smiles"
                |>, 
                "\[Beta]" -> <|
                    "FuranoseCodeName" -> "bD6dTalfNAc", 
                    "IsomericSMILES" -> "CC(=O)N[C@H]1[C@@H](O)[C@H]([C@@H](C)O)O[C@H]1O", 
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=" <> "Ac(1-2)bD6dTalfN" <> "&format=smiles"
                |>
            |>
        |>,
        "N-Acetyl-L-Fucosamine" -> <|
            "CodeName" -> "LFucNAc", 
            "SmilesFromSNFG" -> "C[C@H]1[C@H]([C@H]([C@@H](C(O1)O)NC(=O)C)O)O",
            "Pyranose" -> <|
                "SymbolDescription" -> "Red Divided Triangle", 
                "SymbolCode" -> {
                    CMYKColor[{0, 1, 1, 0}], 
                    Triangle[{{0, 0}, {1, 0}, {0.5, 1}}], 
                    CMYKColor[{0, 0, 0, 0}], 
                    Triangle[{{0, 0}, {0.5, 0}, {0.5, 1}}]
                }, 
                "AnomericCarbonNumber" -> "C1", 
                "NucleophilePositions" -> {"C3", "C4"}, 
                "\[Alpha]" -> <|
                    "PyranoseCodeName" -> "aLFucpNAc", 
                    "IsomericSMILES" -> 
                    "C[C@H]1[C@H]([C@H]([C@@H]([C@@H](O1)O)NC(=O)C)O)O", 
                    "IsomericSMILESSource" -> "https://pubchem.ncbi.nlm.nih.gov/compound/91847509"
                |>, 
                "\[Beta]" -> <|
                    "PyranoseCodeName" -> "bLFucpNAc",
                    "IsomericSMILES" -> "C[C@H]1[C@H]([C@H]([C@@H]([C@H](O1)O)NC(=O)C)O)O", 
                    "IsomericSMILESSource" -> "https://pubchem.ncbi.nlm.nih.gov/compound/90658888"
                |>
            |>,
            "Furanose" -> <|
                "SymbolDescription" -> "Red Divided Triangle with Inscribed f", 
                "SymbolCode" -> {
                    CMYKColor[{0, 1, 1, 0}], 
                    Triangle[{{0, 0}, {1, 0}, {0.5, 1}}], 
                    CMYKColor[{0, 0, 0, 0}], 
                    Triangle[{{0, 0}, {0.5, 0}, {0.5, 1}}],
                    CMYKColor[1, 1, 1, 1], 
                    Inset[Style["f", FontSize -> Scaled[0.55]]]
                }, 
                "\[Alpha]" -> <|
                    "FuranoseCodeName" -> "aLFucfNAc", 
                    "IsomericSMILES" -> "CC(=O)N[C@H]1[C@H](O)[C@@H]([C@H](C)O)O[C@H]1O",
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=" <> "Ac(1-2)aLFucfN" <> "&format=smiles"
                |>, 
                "\[Beta]" -> <|
                    "FuranoseCodeName" -> "bLFucfNAc", 
                    "IsomericSMILES" -> "CC(=O)N[C@H]1[C@H](O)[C@@H]([C@H](C)O)O[C@@H]1O", 
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=" <> "Ac(1-2)bLFucfN" <> "&format=smiles"
                |>
            |>
        |>
    |>,
    "Di-Deoxyhexose" -> <|
        "D-Olivose" -> <|
            "CodeName" -> "DOli", 
            "SmilesFromSNFG" -> "C[C@@H]1[C@H]([C@@H](CC(O1)O)O)O", 
            "Pyranose" -> <|
                "SymbolDescription" -> "Blue Flat Rectangle", 
                "SymbolCode" -> {
                    CMYKColor[{1, Rational[1, 2], 0, 0}], 
                    Polygon[{{0, 0.2}, {1, 0.2}, {1, 0.8}, {0, 0.8}}]
                }, 
                "AnomericCarbonNumber" -> "C1", 
                "NucleophilePositions" -> {"C3", "C4"}, 
                "\[Alpha]" -> <|
                    "PyranoseCodeName" -> "aDOlip", 
                    "IsomericSMILES" -> "[CH3][C@@H](O1)[C@@H](O)[C@H](O)[CH2][C@@H](O)1", 
                    "IsomericSMILESSource" -> "https://csdb.glycoscience.ru/database/core/residues.php"
                |>, 
                "\[Beta]" -> <|
                    "PyranoseCodeName" -> "bDOlip", 
                    "IsomericSMILES" -> "C[C@@H]1[C@H]([C@@H](C[C@@H](O1)O)O)O", 
                    "IsomericSMILESSource" -> "https://pubchem.ncbi.nlm.nih.gov/compound/444061"
                |>
            |>,
            "Furanose" -> <|
                "SymbolDescription" -> "Blue Flat Rectangle with Inscribed f", 
                "SymbolCode" -> {
                    CMYKColor[{1, Rational[1, 2], 0, 0}], 
                    Polygon[{{0, 0.2}, {1, 0.2}, {1, 0.8}, {0, 0.8}}],
                    CMYKColor[1, 1, 1, 1], 
                    Inset[Style["f", FontSize -> Scaled[0.55]]]
                },  
                "\[Alpha]" -> <|
                    "FuranoseCodeName" -> "aDOlif", 
                    "IsomericSMILES" -> "C[C@@H](O)[C@H]1O[C@H](O)C[C@H]1O",  
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=aDOlif&format=smiles"
                |>, 
                "\[Beta]" -> <|
                    "FuranoseCodeName" -> "bDOlif",  
                    "IsomericSMILES" -> "C[C@@H](O)[C@H]1O[C@@H](O)C[C@H]1O",
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=bDOlif&format=smiles"
                |>
            |>
        |>, 
        "D-Tyvelose" -> <|
            "CodeName" -> "DTyv", 
            "SmilesFromSNFG" -> "C[C@@H]1[C@H](C[C@@H](C(O1)O)O)O", 
            "Pyranose" -> <|
                "SymbolDescription" -> "Green Flat Rectangle", 
                "SymbolCode" -> {
                    CMYKColor[{1, 0, 1, 0}], 
                    Polygon[{{0, 0.2}, {1, 0.2}, {1, 0.8}, {0, 0.8}}]
                }, 
                "AnomericCarbonNumber" -> "C1", 
                "NucleophilePositions" -> {"C2", "C4"},
                "\[Alpha]" -> <|
                    "PyranoseCodeName" -> "aDTyvp", 
                    "IsomericSMILES" -> "C[C@@H]1[C@H](C[C@@H]([C@H](O1)O)O)O", 
                    "IsomericSMILESSource" -> "https://pubchem.ncbi.nlm.nih.gov/compound/448819"
                |>, 
                "\[Beta]" -> <|
                    "PyranoseCodeName" -> "bDTyvp", 
                    "IsomericSMILES" -> "C[C@@H]1[C@H](C[C@@H]([C@@H](O1)O)O)O", 
                    "IsomericSMILESSource" -> "https://pubchem.ncbi.nlm.nih.gov/compound/40617445"
                |>
            |>,
            "Furanose" -> <|
                "SymbolDescription" -> "Green Flat Rectangle with Inscribed f", 
                "SymbolCode" -> {
                    CMYKColor[{1, 0, 1, 0}], 
                    Polygon[{{0, 0.2}, {1, 0.2}, {1, 0.8}, {0, 0.8}}],
                    CMYKColor[1, 1, 1, 1], 
                    Inset[Style["f", FontSize -> Scaled[0.55]]]
                },  
                "\[Alpha]" -> <|
                    "FuranoseCodeName" -> "aDTyvf",  
                    "IsomericSMILES" -> "C[C@@H](O)[C@@H]1C[C@H](O)[C@@H](O)O1", 
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=aXTyvf&format=smiles"
                |>, 
                "\[Beta]" -> <|
                    "FuranoseCodeName" -> "bXTyvf",  
                    "IsomericSMILES" -> "C[C@@H](O)[C@@H]1C[C@H](O)[C@H](O)O1",  
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=bXTyvf&format=smiles"
                |>
            |>
        |>,
        "D-Abequose" -> <|
            "CodeName" -> "DAbe", 
            "SmilesFromSNFG" -> "C[C@@H]1[C@@H](C[C@H](C(O1)O)O)O", 
            "Pyranose" -> <|
                "SymbolDescription" -> "Orange Flat Rectangle", 
                "SymbolCode" -> {
                    CMYKColor[{0, Rational[13, 20], 1, 0}], 
                    Polygon[{{0, 0.2}, {1, 0.2}, {1, 0.8}, {0, 0.8}}]
                },
                "AnomericCarbonNumber" -> "C1", 
                "NucleophilePositions" -> {"C2", "C4"}, 
                "\[Alpha]" -> <|
                    "PyranoseCodeName" -> "aDAbep", 
                    "IsomericSMILES" -> "C[C@H]1O[C@H](O)[C@H](O)C[C@H]1O", 
                    "IsomericSMILESSource" -> "https://glycopedia.eu/resources/presentation/abequose-arabinose/"
                |>,
                "\[Beta]" -> <|
                    "PyranoseCodeName" -> "bDAbep", 
                    "IsomericSMILES" -> "C[C@H]1O[C@@H](O)[C@H](O)C[C@H]1O", 
                    "IsomericSMILESSource" -> "https://csdb.glycoscience.ru/snfgedit/snfgedit.html?expert=0&destination=structure&structure=bXAbep&st2=MONO"
                |>
            |>,
            "Furanose" -> <|
                "SymbolDescription" -> "Orange Flat Rectangle with Inscribed f", 
                "SymbolCode" -> {
                    CMYKColor[{0, Rational[13, 20], 1, 0}], 
                    Polygon[{{0, 0.2}, {1, 0.2}, {1, 0.8}, {0, 0.8}}],
                    CMYKColor[1, 1, 1, 1], 
                    Inset[Style["f", FontSize -> Scaled[0.55]]]
                }, 
                "\[Alpha]" -> <|
                    "FuranoseCodeName" -> "aDAbef",  
                    "IsomericSMILES" -> "C[C@@H](O)[C@H]1C[C@@H](O)[C@@H](O)O1",  
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=aXAbef&format=smiles"
                |>, 
                "\[Beta]" -> <|
                    "FuranoseCodeName" -> "bDAbef",  
                    "IsomericSMILES" -> "C[C@@H](O)[C@H]1C[C@@H](O)[C@H](O)O1",  
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=bXAbef&format=smiles"
                |>
            |>
        |>, 
        "D-Paratose" -> <|
            "CodeName" -> "DPar", 
            "SmilesFromSNFG" -> "C[C@@H]1[C@H](C[C@H](C(O1)O)O)O",
            "Pyranose" -> <|
                "SymbolDescription" -> "Pink Flat Rectangle", 
                "SymbolCode" -> {
                    CMYKColor[{0, Rational[47, 100], Rational[6, 25], 0}], 
                    Polygon[{{0, 0.2}, {1, 0.2}, {1, 0.8}, {0, 0.8}}]
                }, 
                "AnomericCarbonNumber" -> "C1", 
                "NucleophilePositions" -> {"C2", "C4"}, 
                "\[Alpha]" -> <|
                    "PyranoseCodeName" -> "aDParp", 
                    "IsomericSMILES" -> "C[C@@H]1[C@H](C[C@H]([C@H](O1)O)O)O", 
                    "IsomericSMILESSource" -> "https://pubchem.ncbi.nlm.nih.gov/compound/12303786"
                |>, 
                "\[Beta]" -> <|
                    "PyranoseCodeName" -> "bDParp", 
                    "IsomericSMILES" -> "[CH3][C@@H](O1)[C@@H](O)[CH2][C@@H](O)[C@H](O)1",
                    "IsomericSMILESSource" -> "https://csdb.glycoscience.ru/database/core/residues.php"
                |>
            |>,
            "Furanose" -> <|
                "SymbolDescription" -> "Pink Flat Rectangle with Inscribed f", 
                "SymbolCode" -> {
                    CMYKColor[{0, Rational[47, 100], Rational[6, 25], 0}], 
                    Polygon[{{0, 0.2}, {1, 0.2}, {1, 0.8}, {0, 0.8}}],
                    CMYKColor[1, 1, 1, 1], 
                    Inset[Style["f", FontSize -> Scaled[0.55]]]
                }, 
                "\[Alpha]" -> <|
                    "FuranoseCodeName" -> "aDParf", 
                    "IsomericSMILES" -> "C[C@@H](O)[C@@H]1C[C@@H](O)[C@@H](O)O1",  
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=aXParf&format=smiles"
                |>, 
                "\[Beta]" -> <|
                    "FuranoseCodeName" -> "bDParf", 
                    "IsomericSMILES" -> "C[C@@H](O)[C@@H]1C[C@@H](O)[C@H](O)O1",  
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=bXParf&format=smiles"
                |>
            |>
        |>,
        "D-Digitoxose" -> <|
            "CodeName" -> "DDig", 
            "SmilesFromSNFG" -> "C[C@@H]1[C@H]([C@H](CC(O1)O)O)O", 
            "Pyranose" -> <|
                "SymbolDescription" -> "Purple Flat Rectangle", 
                "SymbolCode" -> {
                    CMYKColor[{Rational[19, 50], Rational[22, 25], 0, 0}], 
                    Polygon[{
                        {0, 0.2}, 
                        {1, 0.2}, 
                        {1, 0.8}, 
                        {0, 0.8}
                    }]
                }, 
                "AnomericCarbonNumber" -> "C1", 
                "NucleophilePositions" -> {"C3", "C4"}, 
                "\[Alpha]" -> <|
                    "PyranoseCodeName" -> "aDDigp", 
                    "IsomericSMILES" -> "C[C@H]1O[C@H](O)C[C@H](O)[C@@H]1O",
                    "IsomericSMILESSource" -> "https://csdb.glycoscience.ru/snfgedit/snfgedit.html?expert=0&destination=structure&structure=aDDigp&st2=MONO"
                |>, 
                "\[Beta]" -> <|
                    "PyranoseCodeName" -> "bDDigp", 
                    "IsomericSMILES" -> "[CH3][C@@H](O1)[C@@H](O)[C@@H](O)[CH2][C@H](O)1",
                    "IsomericSMILESSource" -> "https://csdb.glycoscience.ru/database/core/residues.php"
                |>
            |>,
            "Furanose" -> <|
                "SymbolDescription" -> "Purple Flat Rectangle with Inscribed f", 
                "SymbolCode" -> {
                    CMYKColor[{Rational[19, 50], Rational[22, 25], 0, 0}], 
                    Polygon[{
                        {0, 0.2}, 
                        {1, 0.2}, 
                        {1, 0.8}, 
                        {0, 0.8}
                    }],
                    CMYKColor[1, 1, 1, 1], 
                    Inset[Style["f", FontSize -> Scaled[0.55]]]
                },  
                "\[Alpha]" -> <|
                    "FuranoseCodeName" -> "aDDigf", 
                    "IsomericSMILES" -> "C[C@@H](O)[C@H]1O[C@H](O)C[C@@H]1O",  
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=aDDigf&format=smiles"
                |>, 
                "\[Beta]" -> <|
                    "FuranoseCodeName" -> "bDDigf",  
                    "IsomericSMILES" -> "C[C@@H](O)[C@H]1O[C@@H](O)C[C@@H]1O",  
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=bDDigf&format=smiles"
                |>
            |>
        |>,
        "L-Colitose" -> <|
            "CodeName" -> "LCol", 
            "SmilesFromSNFG" -> "C[C@H]1[C@H](C[C@@H](C(O1)O)O)O", 
            "Pyranose" -> <|
                "SymbolDescription" -> "Light Blue Flat Rectangle",
                "SymbolCode" -> {
                    CMYKColor[{Rational[41, 100], Rational[1, 20], Rational[3, 100], 0}], 
                    Polygon[{
                        {0, 0.2}, 
                        {1, 0.2}, 
                        {1, 0.8},
                        {0, 0.8}
                    }]
                }, 
                "AnomericCarbonNumber" -> "C1", 
                "NucleophilePositions" -> {"C2", "C4"}, 
                "\[Alpha]" -> <|
                    "PyranoseCodeName" -> "aLColp", 
                    "IsomericSMILES" -> "[CH3][C@H](O1)[C@@H](O)[CH2][C@H](O)[C@H](O)1", 
                    "IsomericSMILESSource" -> "https://csdb.glycoscience.ru/database/core/residues.php"|>, 
                "\[Beta]" -> <|
                    "PyranoseCodeName" -> "bLColp", 
                    "IsomericSMILES" -> "[CH3][C@H](O1)[C@@H](O)[CH2][C@H](O)[C@@H](O)1", 
                    "IsomericSMILESSource" -> "https://csdb.glycoscience.ru/database/core/residues.php"
                |>
            |>,
            "Furanose" -> <|
                "SymbolDescription" -> "Light Blue Flat Rectangle with Inscribed f",
                "SymbolCode" -> {
                    CMYKColor[{Rational[41, 100], Rational[1, 20], Rational[3, 100], 0}], 
                    Polygon[{
                        {0, 0.2}, 
                        {1, 0.2}, 
                        {1, 0.8},
                        {0, 0.8}
                    }],
                    CMYKColor[1, 1, 1, 1], 
                    Inset[Style["f", FontSize -> Scaled[0.55]]]
                }, 
                "\[Alpha]" -> <|
                    "FuranoseCodeName" -> "aLColf",  
                    "IsomericSMILES" -> "C[C@H](O)[C@@H]1C[C@H](O)[C@H](O)O1",  
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=aXColf&format=smiles"
                |>, 
                "\[Beta]" -> <|
                    "FuranoseCodeName" -> "bLColf", 
                    "IsomericSMILES" -> "C[C@H](O)[C@@H]1C[C@H](O)[C@@H](O)O1",  
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=bXColf&format=smiles"
                |>
            |>
        |>
    |>,
    "Pentose" -> <|
        "L-Arabinose" -> <|
            "CodeName" -> "LAra", 
            "SmilesFromSNFG" -> "C1[C@@H]([C@@H]([C@H](C(O1)O)O)O)O", 
            "Pyranose" -> <|
                "SymbolDescription" -> "Green Filled Star", 
                "SymbolCode" -> {
                    CMYKColor[{1, 0, 1, 0}],
                    WindingPolygon[CirclePoints[5][[{1, 3, 5, 2, 4}]]]
                }, 
                "AnomericCarbonNumber" -> "C1", 
                "NucleophilePositions" -> {"C2", "C3", "C4"}, 
                "\[Alpha]" -> <|
                    "PyranoseCodeName" -> "aLArap", 
                    "IsomericSMILES" -> "C1[C@@H]([C@@H]([C@H]([C@@H](O1)O)O)O)O", 
                    "IsomericSMILESSource" -> "https://pubchem.ncbi.nlm.nih.gov/compound/439731"
                |>, 
                "\[Beta]" -> <|
                    "PyranoseCodeName" -> "bLArap", 
                    "IsomericSMILES" -> "C1[C@@H]([C@@H]([C@H]([C@H](O1)O)O)O)O", 
                    "IsomericSMILESSource" -> "https://pubchem.ncbi.nlm.nih.gov/compound/439764"
                |>
            |>,
            "Furanose" -> <|
                "SymbolDescription" -> "Green Filled Star with Inscribed f", 
                "SymbolCode" -> {
                    CMYKColor[{1, 0, 1, 0}],
                    WindingPolygon[CirclePoints[5][[{1, 3, 5, 2, 4}]]],
                    CMYKColor[1, 1, 1, 1], 
                    Inset[Style["f", FontSize -> Scaled[0.55]]]
                },
                "\[Alpha]" -> <|
                    "FuranoseCodeName" -> "aLAraf", 
                    "IsomericSMILES" -> "OC[C@@H]1O[C@@H](O)[C@H](O)[C@H]1O",  
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=aLAraf&format=smiles"
                |>, 
                "\[Beta]" -> <|
                    "FuranoseCodeName" -> "bLAraf",  
                    "IsomericSMILES" -> "OC[C@@H]1O[C@H](O)[C@H](O)[C@H]1O",  
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=bLAraf&format=smiles"
                |>
            |>
        |>, 
        "D-Lyxose" -> <|
            "CodeName" -> "DLyx", 
            "SmilesFromSNFG" -> "C1[C@H]([C@@H]([C@@H](C(O1)O)O)O)O", 
            "Pyranose" -> <|
                "SymbolDescription" -> "Yellow Filled Star", 
                "SymbolCode" -> {
                    CMYKColor[{0, Rational[3, 20], 1, 0}],
                    WindingPolygon[CirclePoints[5][[{1, 3, 5, 2, 4}]]]
                }, 
                "AnomericCarbonNumber" -> "C1", 
                "NucleophilePositions" -> {"C2", "C3", "C4"}, 
                "\[Alpha]" -> <|
                    "PyranoseCodeName" -> "aDLyxp", 
                    "IsomericSMILES" -> "C1[C@H]([C@@H]([C@@H]([C@H](O1)O)O)O)O", 
                    "IsomericSMILESSource" -> "https://pubchem.ncbi.nlm.nih.gov/compound/439678"
                |>, 
                "\[Beta]" -> <|
                    "PyranoseCodeName" -> "bDLyxp", 
                    "IsomericSMILES" -> "C1[C@H]([C@@H]([C@@H]([C@@H](O1)O)O)O)O", 
                    "IsomericSMILESSource" -> "https://pubchem.ncbi.nlm.nih.gov/compound/641631"
                |>
            |>,
            "Furanose" -> <|
                "SymbolDescription" -> "Yellow Filled Star with Inscribed f", 
                "SymbolCode" -> {
                    CMYKColor[{0, Rational[3, 20], 1, 0}],
                    WindingPolygon[CirclePoints[5][[{1, 3, 5, 2, 4}]]],
                    CMYKColor[1, 1, 1, 1], 
                    Inset[Style["f", FontSize -> Scaled[0.55]]]
                }, 
                "\[Alpha]" -> <|
                    "FuranoseCodeName" -> "aDLyxf", 
                    "IsomericSMILES" -> "OC[C@H]1O[C@H](O)[C@@H](O)[C@H]1O", 
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=aDLyxf&format=smiles"
                |>, 
                "\[Beta]" -> <|
                    "FuranoseCodeName" -> "bDLyxf",  
                    "IsomericSMILES" -> "OC[C@H]1O[C@@H](O)[C@@H](O)[C@H]1O",  
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=bDLyxf&format=smiles"
                |>
            |>
        |>,
        "D-Xylose" -> <|
            "CodeName" -> "DXyl", 
            "SmilesFromSNFG" -> "C1[C@H]([C@@H]([C@H](C(O1)O)O)O)O", 
            "Pyranose" -> <|
                "SymbolDescription" -> "Orange Filled Star", 
                "SymbolCode" -> {
                    CMYKColor[{0, Rational[13, 20], 1, 0}],
                    WindingPolygon[CirclePoints[5][[{1, 3, 5, 2, 4}]]]
                }, 
                "AnomericCarbonNumber" -> "C1", 
                "NucleophilePositions" -> {"C2", "C3", "C4"}, 
                "\[Alpha]" -> <|
                    "PyranoseCodeName" -> "aDXylp", 
                    "IsomericSMILES" -> "C1[C@H]([C@@H]([C@H]([C@H](O1)O)O)O)O", 
                    "IsomericSMILESSource" -> "https://pubchem.ncbi.nlm.nih.gov/compound/6027"
                |>, 
                "\[Beta]" -> <|
                    "PyranoseCodeName" -> "bDXylp", 
                    "IsomericSMILES" -> "C1[C@H]([C@@H]([C@H]([C@@H](O1)O)O)O)O", 
                    "IsomericSMILESSource" -> "https://pubchem.ncbi.nlm.nih.gov/compound/125409"
                |>
            |>,
            "Furanose" -> <|
                "SymbolDescription" -> "Orange Filled Star with Inscribed f", 
                "SymbolCode" -> {
                    CMYKColor[{0, Rational[13, 20], 1, 0}],
                    WindingPolygon[CirclePoints[5][[{1, 3, 5, 2, 4}]]],
                    CMYKColor[1, 1, 1, 1], 
                    Inset[Style["f", FontSize -> Scaled[0.55]]]
                }, 
                "\[Alpha]" -> <|
                    "FuranoseCodeName" -> "aDXylf",  
                    "IsomericSMILES" -> "OC[C@H]1O[C@H](O)[C@H](O)[C@H]1O",  
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=aDXylf&format=smiles"
                |>, 
                "\[Beta]" -> <|
                    "FuranoseCodeName" -> "bDXylf", 
                    "IsomericSMILES" -> "OC[C@H]1O[C@@H](O)[C@H](O)[C@H]1O", 
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=bDXylf&format=smiles"
                |>
            |>
        |>, 
        "D-Ribose" -> <|
            "CodeName" -> "DRib", 
            "SmilesFromSNFG" -> "C1[C@H]([C@H]([C@H](C(O1)O)O)O)O", 
            "Pyranose" -> <|
                "SymbolDescription" -> "Pink Filled Star", 
                "SymbolCode" -> {
                    CMYKColor[{0, Rational[47, 100], Rational[6, 25], 0}],
                    WindingPolygon[CirclePoints[5][[{1, 3, 5, 2, 4}]]]
                }, 
                "AnomericCarbonNumber" -> "C1", 
                "NucleophilePositions" -> {"C2", "C3", "C4"}, 
                "\[Alpha]" -> <|
                    "PyranoseCodeName" -> "aDRibp", 
                    "IsomericSMILES" -> "C1[C@H]([C@H]([C@H]([C@H](O1)O)O)O)O", 
                    "IsomericSMILESSource" -> "https://pubchem.ncbi.nlm.nih.gov/compound/6102353"
                |>, 
                "\[Beta]" -> <|
                    "PyranoseCodeName" -> "bDRibp", 
                    "IsomericSMILES" -> "C1[C@H]([C@H]([C@H]([C@@H](O1)O)O)O)O", 
                    "IsomericSMILESSource" -> "https://pubchem.ncbi.nlm.nih.gov/compound/441481"
                |>
            |>,
            "Furanose" -> <|
                "SymbolDescription" -> "Pink Filled Star with Inscribed f", 
                "SymbolCode" -> {
                    CMYKColor[{0, Rational[47, 100], Rational[6, 25], 0}],
                    WindingPolygon[CirclePoints[5][[{1, 3, 5, 2, 4}]]],
                    CMYKColor[1, 1, 1, 1], 
                    Inset[Style["f", FontSize -> Scaled[0.55]]]
                }, 
                "\[Alpha]" -> <|
                    "FuranoseCodeName" -> "aDRibf", 
                    "IsomericSMILES" -> "OC[C@H]1O[C@H](O)[C@H](O)[C@@H]1O", 
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=aDRibf&format=smiles"
                |>, 
                "\[Beta]" -> <|
                    "FuranoseCodeName" -> "bDRibf", 
                    "IsomericSMILES" -> "OC[C@H]1O[C@@H](O)[C@H](O)[C@@H]1O", 
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=bDRibf&format=smiles"
                |>
            |>
        |>
    |>, 
    "3d-Nonulosonic Acid" -> <|
        "3-Deoxy-D-Glycero-D-Galacto-Nonulosonic Acid" -> <|
            "CodeName" -> "DKdn", 
            "SmilesFromSNFG" -> "C1[C@@H]([C@H]([C@@H](OC1(C(=O)O)O)[C@@H]([C@@H](CO)O)O)O)O", 
            "Pyranose" -> <|
                "SymbolDescription" -> "Green Filled Diamond", 
                "SymbolCode" -> {
                    CMYKColor[{1, 0, 1, 0}], 
                    Polygon[{{0, 0.5}, {0.5, 0}, {1, 0.5}, {0.5, 1}}]
                }, 
                "AnomericCarbonNumber" -> "C2", 
                "NucleophilePositions" -> {"C4", "C5", "C7", "C8", "C9"}, 
                "\[Alpha]" -> <|
                    "PyranoseCodeName" -> "aDKdnp", 
                    "IsomericSMILES" -> "O=C(O)[C@@]1(O)C[C@H](O)[C@@H](O)[C@H]([C@H](O)[C@H](O)CO)O1",
                    "IsomericSMILESSource" -> "https://glycopedia.eu/resources/presentation/guluronic-murnac/"
                |>, 
                "\[Beta]" -> <|
                    "PyranoseCodeName" -> "bDKdnp", 
                    "IsomericSMILES" -> "[CH2](O)[C@@H](O)[C@@H](O)[C@H](O1)[C@H](O)[C@@H](O)[CH2][C@](O)1[C](=O)(O)", 
                    "IsomericSMILESSource" -> "https://csdb.glycoscience.ru/database/core/residues.php"
                |>
            |>,
            "Furanose" -> <|
                "SymbolDescription" -> "Green Filled Diamond with Inscribed f", 
                "SymbolCode" -> {
                    CMYKColor[{1, 0, 1, 0}], 
                    Polygon[{{0, 0.5}, {0.5, 0}, {1, 0.5}, {0.5, 1}}],
                    CMYKColor[1, 1, 1, 1], 
                    Inset[Style["f", FontSize -> Scaled[0.55]]]
                }, 
                "\[Alpha]" -> <|
                    "FuranoseCodeName" -> "aDKdnf", 
                    "IsomericSMILES" -> "O=C(O)[C@@]1(O)C[C@H](O)[C@H]([C@@H](O)[C@H](O)[C@H](O)CO)O1",  
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=aXKdnf&format=smiles"
                |>, 
                "\[Beta]" -> <|
                    "FuranoseCodeName" -> "bDKdnf", 
                    "IsomericSMILES" -> "O=C(O)[C@]1(O)C[C@H](O)[C@H]([C@@H](O)[C@H](O)[C@H](O)CO)O1",  
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=bXKdnf&format=smiles"
                |>
            |>
        |>,
        (* Neu = ketose with amine at position 5 --> these cannot form furanoses *)
        "N-Acetylneuraminic Acid" -> <|
            "CodeName" -> "DNeu5Ac", 
            "SmilesFromSNFG" -> "CC(=O)N[C@@H]1[C@H](CC(O[C@H]1[C@@H]([C@@H](CO)O)O)(C(=O)O)O)O", 
            "Pyranose" -> <|
                "SymbolDescription" -> "Purple Filled Diamond", 
                "SymbolCode" -> {
                    CMYKColor[{Rational[19, 50], Rational[22, 25], 0, 0}], 
                    Polygon[{
                        {0, 0.5}, 
                        {0.5, 0}, 
                        {1, 0.5},
                        {0.5, 1}}
                    ]}, 
                "AnomericCarbonNumber" -> "C2", 
                "NucleophilePositions" -> {"C4", "C7", "C8", "C9"}, 
                "\[Alpha]" -> <|
                    "PyranoseCodeName" -> "aDNeup5Ac", 
                    "IsomericSMILES" -> "CC(=O)N[C@@H]1[C@H](C[C@@](O[C@H]1[C@@H]([C@@H](CO)O)O)(C(=O)O)O)O", 
                    "IsomericSMILESSource" -> "https://pubchem.ncbi.nlm.nih.gov/compound/444885"|>, 
                "\[Beta]" -> <|
                    "PyranoseCodeName" -> "bDNeup5Ac", 
                    "IsomericSMILES" -> "CC(=O)N[C@H]1[C@H]([C@H](O)[C@H](O)CO)O[C@](O)(C(=O)O)C[C@@H]1O", 
                    "IsomericSMILESSource" -> "https://csdb.glycoscience.ru/snfgedit/snfgedit.html?expert=0&destination=structure&structure=Ac(1-5)bXNeup&st2=MONO"
                |>
            |>
        |>,
        "N-Glycolylneuraminic Acid" -> <|
            "CodeName" -> "DNeu5Gc", 
            "SmilesFromSNFG" -> "C1[C@@H]([C@H]([C@@H](OC1(C(=O)O)O)[C@@H]([C@@H](CO)O)O)NC(=O)CO)O",  
            "Pyranose" -> <|
                "SymbolDescription" -> "Light Blue Filled Diamond",
                "SymbolCode" -> {
                    CMYKColor[{Rational[41, 100], Rational[1, 20], Rational[3, 100], 0}], 
                    Polygon[{
                        {0, 0.5}, 
                        {0.5, 0}, 
                        {1, 0.5}, 
                        {0.5, 1}
                    }]
                }, 
                "AnomericCarbonNumber" -> "C2", 
                "NucleophilePositions" -> {"C4", "C7", "C8", "C9"}, 
                "\[Alpha]" -> <|
                    "PyranoseCodeName" -> "aDNeup5Gc", 
                    "IsomericSMILES" -> "C(CO)(=O)N[C@@H]1[C@H](C[C@@](C(=O)O)(O)O[C@H]1[C@H](O)[C@H](O)CO)O",
                    "IsomericSMILESSource" -> "https://www.ebi.ac.uk/opsin/ws/" <> "3,5-dideoxy-5-glycolamido-D-glycero-alpha-D-galacto-non-2-ulopyranosonic acid" <> ".smi"
                    (* previously used this incorrect one from Glycopedia, has 1-O-Me for some reason... *)
                    (* "IsomericSMILES" -> "CO[C@]1(C(=O)O)C[C@H](O)[C@@H](NC(=O)CO)[C@H]([C@H](O)[C@H](O)CO)O1",  *)
                    (* "IsomericSMILESSource" -> "https://glycopedia.eu/resources/presentation/neuraminic-acid-xylose/" *)
                |>, 
                "\[Beta]" -> <|
                    "PyranoseCodeName" -> "bDNeup5Gc", 
                    "IsomericSMILES" -> "C1[C@@H]([C@H]([C@@H](O[C@@]1(C(=O)O)O)[C@@H]([C@@H](CO)O)O)NC(=O)CO)O", 
                    "IsomericSMILESSource" -> "https://pubchem.ncbi.nlm.nih.gov/compound/123802"
                |>
            |>
        |>, 
        "Neuraminic Acid" -> <|
            "CodeName" -> "DNeu", 
            "SmilesFromSNFG" -> "C1[C@@H]([C@H]([C@@H](OC1(C(=O)O)O)[C@@H]([C@@H](CO)O)O)N)O", 
            "Pyranose" -> <|
                "SymbolDescription" -> "Brown Filled Diamond", 
                "SymbolCode" -> {
                    CMYKColor[{Rational[8, 25], Rational[12, 25], Rational[19, 25], Rational[13, 100]}], 
                    Polygon[{
                        {0, 0.5}, 
                        {0.5, 0},
                        {1, 0.5}, 
                        {0.5, 1}
                    }]
                }, 
                "AnomericCarbonNumber" -> "C2", 
                "NucleophilePositions" -> {"C4", "C5N", "C7", "C8", "C9"}, 
                "\[Alpha]" -> <|
                    "PyranoseCodeName" -> "aDNeup", 
                    "IsomericSMILES" -> "C1[C@@H]([C@H]([C@@H](O[C@]1(C(=O)O)O)[C@@H]([C@@H](CO)O)O)N)O", 
                    "IsomericSMILESSource" -> "https://pubchem.ncbi.nlm.nih.gov/compound/11219339"
                |>, 
                "\[Beta]" -> <|
                    "PyranoseCodeName" -> "bDNeup", 
                    "IsomericSMILES" -> "C1[C@@H]([C@H]([C@@H](O[C@@]1(C(=O)O)O)[C@@H]([C@@H](CO)O)O)N)O", 
                    "IsomericSMILESSource" -> "https://pubchem.ncbi.nlm.nih.gov/compound/513472"
                |>
            |>
        |> 
    |>,
    (* 3,9d-Nonulosonic Acids, which have NO FURANOSE FORMS!!!! *)
    "3,9d-Nonulosonic Acid" -> <|
        "Pseudaminic Acid" -> <|
            "CodeName" -> "LPse", 
            "SmilesFromSNFG" -> "C[C@@H]([C@@H]([C@H]1[C@H]([C@H](C[C@](O1)(C(=O)O)O)O)N)N)O", 
            "Pyranose" -> <|
                "SymbolDescription" -> "Green Flat Diamond", 
                "SymbolCode" -> {
                    CMYKColor[{1, 0, 1, 0}], 
                    Polygon[{{0, 0.5}, {0.5, 0.2}, {1, 0.5}, {0.5, 0.8}}]}, 
                    "AnomericCarbonNumber" -> "C2", 
                    "NucleophilePositions" -> {"C4", "C5N", "C7N", "C8"}, 
                "\[Alpha]" -> <|
                    "PyranoseCodeName" -> "aLPsep", 
                    "IsomericSMILES" -> "C[C@@H]([C@@H]([C@H]1[C@H]([C@H](C[C@](O1)(C(=O)O)O)O)N)N)O",
                    "IsomericSMILESSource" -> "https://pubchem.ncbi.nlm.nih.gov/compound/Pseudaminic-acid"
                    |>,
                "\[Beta]" -> <|
                    "PyranoseCodeName" -> "bLPsep", 
                    "IsomericSMILES" -> "[CH3][C@H](O)[C@H](N)[C@H](O1)[C@@H](N)[C@@H](O)[CH2][C@@](O)1[C](=O)(O)", 
                    "IsomericSMILESSource" -> "https://csdb.glycoscience.ru/database/core/residues.php"
                |>
            |>
        |>,
        "Legionaminic Acid" -> <|
            "CodeName" -> "DLeg", 
            "SmilesFromSNFG" -> "C[C@H]([C@H]([C@H]1[C@@H]([C@H](C[C@](O1)(C(=O)O)O)O)N)N)O", 
            "Pyranose" -> <|
                "SymbolDescription" -> "Yellow Flat Diamond", 
                "SymbolCode" -> {
                    CMYKColor[{0, Rational[3, 20], 1, 0}], 
                    Polygon[{
                        {0, 0.5},
                        {0.5, 0.2}, 
                        {1, 0.5}, 
                        {0.5, 0.8}
                    }]
                }, 
                "AnomericCarbonNumber" -> "C2", 
                "NucleophilePositions" -> {"C4", "C5N", "C7N", "C8"}, 
                "\[Alpha]" -> <|
                    "PyranoseCodeName" -> "aDLegp", 
                    "IsomericSMILES" -> "[CH3][C@@H](O)[C@@H](N)[C@H](O1)[C@H](N)[C@@H](O)[CH2][C@@](O)1[C](=O)(O)", 
                    "IsomericSMILESSource" -> "https://csdb.glycoscience.ru/database/core/residues.php"
                |>, 
                "\[Beta]" -> <|
                    "PyranoseCodeName" -> "bDLegp", 
                    "IsomericSMILES" -> "C[C@H]([C@H]([C@H]1[C@@H]([C@H](C[C@](O1)(C(=O)O)O)O)N)N)O", 
                    "IsomericSMILESSource" -> "https://pubchem.ncbi.nlm.nih.gov/compound/Leg"
                |>
            |>
        |>,
        "Acinetaminic Acid" -> <|
            "CodeName" -> "LAci", 
            "SmilesFromSNFG" -> "C[C@@H]([C@@H]([C@H]1[C@@H]([C@H](C[C@](O1)(C(=O)O)O)O)N)N)O", 
            "Pyranose" -> <|
                "SymbolDescription" -> "Pink Flat Diamond", 
                "SymbolCode" -> {
                    CMYKColor[{0, Rational[47, 100], Rational[6, 25], 0}], 
                    Polygon[{
                        {0, 0.5}, 
                        {0.5, 0.2}, 
                        {1, 0.5}, 
                        {0.5, 0.8}
                    }]
                }, 
                "AnomericCarbonNumber" -> "C2", 
                "NucleophilePositions" -> {"C4", "C5N", "C7N", "C8"}, 
                "\[Alpha]" -> <|
                    "PyranoseCodeName" -> "aLAcip", 
                    "IsomericSMILES" -> "C[C@@H]([C@@H]([C@H]1[C@@H]([C@H](C[C@](O1)(C(=O)O)O)O)N)N)O",
                    "IsomericSMILESSource" -> "https://pubchem.ncbi.nlm.nih.gov/compound/Aci"
                |>, 
                "\[Beta]" -> <|
                    "PyranoseCodeName" -> "bLAcip", 
                    "IsomericSMILES" -> "C[C@@H]([C@@H]([C@H]1[C@@H]([C@H](C[C@@](O1)(C(=O)O)O)O)N)N)O", 
                    "IsomericSMILESSource" -> "https://pubchem.ncbi.nlm.nih.gov/compound/156616148"
                |>
            |>
        |>, 
        "4-epi-Legionaminic Acid" -> <|
            "CodeName" -> "D4eLeg", 
            "SmilesFromSNFG" -> "C[C@H]([C@H]([C@H]1[C@@H]([C@@H](C[C@](O1)(C(=O)O)O)O)N)N)O", 
            "Pyranose" -> <|
                "SymbolDescription" -> "Light Blue Flat Diamond", 
                "SymbolCode" -> {
                    CMYKColor[{Rational[41, 100], Rational[1, 20], Rational[3, 100], 0}], 
                    Polygon[{
                        {0, 0.5}, 
                        {0.5, 0.2}, 
                        {1, 0.5},
                        {0.5, 0.8}
                    }]
                }, 
                "AnomericCarbonNumber" -> "C2", 
                "NucleophilePositions" -> {"C4", "C5N", "C7N", "C8"}, 
                "\[Alpha]" -> <|
                    "PyranoseCodeName" -> "aD4eLegp", 
                    "IsomericSMILES" -> "[CH3][C@@H](O)[C@@H](N)[C@H](O1)[C@H](N)[C@H](O)[CH2][C@@](O)1[C](=O)(O)", 
                    "IsomericSMILESSource" -> "https://csdb.glycoscience.ru/database/core/residues.php"
                |>, 
                "\[Beta]" -> <|
                    "PyranoseCodeName" -> "bD4eLegp", 
                    "IsomericSMILES" -> "[CH3][C@@H](O)[C@@H](N)[C@H](O1)[C@H](N)[C@H](O)[CH2][C@](O)1[C](=O)(O)", 
                    "IsomericSMILESSource" -> "https://csdb.glycoscience.ru/database/core/residues.php"
                |>
            |>
        |>
    |>,
    (* "Unknown" Row of SNFG, full of Special Bacterial Sugars *)
    "Special" -> <|
        (* Amine at C5 --> no furanose form! *)
        "D-Bacillosamine" -> <|
            "CodeName" -> "DBac", 
            "SmilesFromSNFG" -> "C[C@@H]1[C@H]([C@@H]([C@H](C(O1)O)N)O)N", 
            "Pyranose" -> <|
                "SymbolDescription" -> "Blue Flat Hexagon", 
                "SymbolCode" -> {
                    CMYKColor[{1, Rational[1, 2], 0, 0}], 
                    Polygon[{
                        {0, 0.5}, 
                        {0.248, 0.19},
                        {0.752, 0.19}, 
                        {1, 0.5}, 
                        {0.752, 0.81}, 
                        {0.248, 0.81}
                    }]
                }, 
                "AnomericCarbonNumber" -> "C1", 
                "NucleophilePositions" -> {"C2N", "C3", "C4N"}, 
                "\[Alpha]" -> <|
                    "PyranoseCodeName" -> "aDBacp", 
                    "IsomericSMILES" -> "C[C@H]1O[C@H](O)[C@H](N)[C@@H](O)[C@@H]1N",
                    "IsomericSMILESSource" -> "https://csdb.glycoscience.ru/snfgedit/snfgedit.html?expert=0&destination=structure&structure=aDQuipN4N&st2=MONO"|>, 
                "\[Beta]" -> <|
                    "PyranoseCodeName" -> "bDBacp", 
                    "IsomericSMILES" -> "C[C@H]1O[C@@H](O)[C@H](N)[C@@H](O)[C@@H]1N", 
                    "IsomericSMILESSource" -> "https://csdb.glycoscience.ru/snfgedit/snfgedit.html?expert=0&destination=structure&structure=bDQuipN4N&st2=MONO"
                |>
            |>
        |>, 
        "L-Glycero-D-Manno-Heptose" -> <|
            "CodeName" -> "LDmanHep", 
            "SmilesFromSNFG" -> "C([C@@H]([C@@H]1[C@H]([C@@H]([C@@H](C(O1)O)O)O)O)O)O",
            "Pyranose" -> <|
                "SymbolDescription" -> "Green Flat Hexagon", 
                "SymbolCode" -> {
                    CMYKColor[{1, 0, 1, 0}], 
                    Polygon[{
                        {0, 0.5}, 
                        {0.248, 0.19},
                        {0.752, 0.19},
                        {1, 0.5}, 
                        {0.752, 0.81}, 
                        {0.248, 0.81}
                    }]
                }, 
                "AnomericCarbonNumber" -> "C1", 
                "NucleophilePositions" -> {"C2", "C3", "C4", "C6", "C7"}, 
                "\[Alpha]" -> <|
                    "PyranoseCodeName" -> "aLDmanHepp", 
                    "IsomericSMILES" -> "[CH2](O)[C@H](O)[C@@H](O1)[C@@H](O)[C@H](O)[C@H](O)[C@@H](O)1", 
                    "IsomericSMILESSource" -> "https://csdb.glycoscience.ru/database/core/residues.php"
                    |>, 
                "\[Beta]" -> <|
                    "PyranoseCodeName" -> "bLDmanHepp", 
                    "IsomericSMILES" -> "[CH2](O)[C@H](O)[C@@H](O1)[C@@H](O)[C@H](O)[C@H](O)[C@H](O)1",
                    "IsomericSMILESSource" -> "https://csdb.glycoscience.ru/database/core/residues.php"
                |>
            |>,
            "Furanose" -> <|
                "SymbolDescription" -> "Green Flat Hexagon with Inscribed f", 
                "SymbolCode" -> {
                    CMYKColor[{1, 0, 1, 0}], 
                    Polygon[{
                        {0, 0.5}, 
                        {0.248, 0.19},
                        {0.752, 0.19},
                        {1, 0.5}, 
                        {0.752, 0.81}, 
                        {0.248, 0.81}
                    }],
                    CMYKColor[1, 1, 1, 1], 
                    Inset[Style["f", FontSize -> Scaled[0.55]]]
                }, 
                "\[Alpha]" -> <|
                    "FuranoseCodeName" -> "aLDmanHepf",  
                    "IsomericSMILES" -> "OC[C@H](O)[C@@H](O)[C@H]1O[C@H](O)[C@@H](O)[C@H]1O", 
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=aXLDmanHepf&format=smiles"
                |>, 
                "\[Beta]" -> <|
                    "FuranoseCodeName" -> "bLDmanHepf",  
                    "IsomericSMILES" -> "OC[C@H](O)[C@@H](O)[C@H]1O[C@@H](O)[C@@H](O)[C@H]1O",  
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=bXLDmanHepf&format=smiles"
                |>
            |>
        |>,
        "2-Keto-3-Deoxy-D-Mannooctanoic Acid" -> <|
            "CodeName" -> "DKdo", 
            "SmilesFromSNFG" -> "C1[C@H]([C@H]([C@H](OC1(C(=O)O)O)[C@@H](CO)O)O)O", 
            "Pyranose" -> <|
                "SymbolDescription" -> "Yellow Flat Hexagon", 
                "SymbolCode" -> {
                    CMYKColor[{0, Rational[3, 20], 1, 0}], 
                    Polygon[{
                        {0, 0.5}, 
                        {0.248, 0.19},
                        {0.752, 0.19}, 
                        {1, 0.5}, 
                        {0.752, 0.81}, 
                        {0.248, 0.81}
                    }]
                }, 
                "AnomericCarbonNumber" -> "C2", 
                "NucleophilePositions" -> {"C4", "C5", "C7", "C8"}, 
                "\[Alpha]" -> <|
                    "PyranoseCodeName" -> "aDKdop", 
                    "IsomericSMILES" -> "C1[C@H]([C@H]([C@H](O[C@]1(C(=O)O)O)[C@@H](CO)O)O)O", 
                    "IsomericSMILESSource" -> "https://pubchem.ncbi.nlm.nih.gov/compound/445569"
                |>, 
                "\[Beta]" -> <|
                    "PyranoseCodeName" -> "bDKdop", 
                    "IsomericSMILES" -> "[CH2](O)[C@@H](O)[C@@H](O1)[C@H](O)[C@H](O)[CH2][C@](O)1[C](=O)(O)", 
                    "IsomericSMILESSource" -> "https://csdb.glycoscience.ru/database/core/residues.php"
                |>
            |>,
            "Furanose" -> <|
                "SymbolDescription" -> "Yellow Flat Hexagon with Inscribed f", 
                "SymbolCode" -> {
                    CMYKColor[{0, Rational[3, 20], 1, 0}], 
                    Polygon[{
                        {0, 0.5}, 
                        {0.248, 0.19},
                        {0.752, 0.19}, 
                        {1, 0.5}, 
                        {0.752, 0.81}, 
                        {0.248, 0.81}
                    }],
                    CMYKColor[1, 1, 1, 1], 
                    Inset[Style["f", FontSize -> Scaled[0.55]]]
                }, 
                "\[Alpha]" -> <|
                    "FuranoseCodeName" -> "aDKdof",  
                    "IsomericSMILES" -> "O=C(O)[C@@]1(O)C[C@@H](O)[C@H]([C@H](O)[C@H](O)CO)O1",  
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=aXKdof&format=smiles"
                |>, 
                "\[Beta]" -> <|
                    "FuranoseCodeName" -> "bDKdof",  
                    "IsomericSMILES" -> "O=C(O)[C@]1(O)C[C@@H](O)[C@H]([C@H](O)[C@H](O)CO)O1",  
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=bXKdof&format=smiles"
                |>
            |>
        |>,
        "3-Deoxy-D-Lyxo-Heptapyran-2-Ularic acid" -> <|
            "CodeName" -> "DDha",
            "SmilesFromSNFG" -> "C1[C@H]([C@H]([C@H](OC1(C(=O)O)O)C(=O)O)O)O",
            "Pyranose" -> <|
                "SymbolDescription" -> "Orange Flat Hexagon", 
                "SymbolCode" -> {
                    CMYKColor[{0, Rational[13, 20], 1, 0}], 
                    Polygon[{
                        {0, 0.5}, 
                        {0.248, 0.19}, 
                        {0.752, 0.19}, 
                        {1, 0.5}, 
                        {0.752, 0.81}, 
                        {0.248, 0.81}
                    }]
                }, 
                "AnomericCarbonNumber" -> "C2", 
                "NucleophilePositions" -> {"C4", "C5", "C7A"}, 
                "\[Alpha]" -> <|
                    "PyranoseCodeName" -> "aDDhap", 
                    "IsomericSMILES" -> "O=C(O)[C@H]1O[C@@](O)(C(=O)O)C[C@@H](O)[C@H]1O", 
                    "IsomericSMILESSource" -> "https://csdb.glycoscience.ru/snfgedit/snfgedit.html?expert=0&destination=structure&structure=aD3dlyxHepp-ulosaric&st2=MONO"
                |>, 
                "\[Beta]" -> <|
                    "PyranoseCodeName" -> "bDDhap", 
                    "IsomericSMILES" -> "O=C(O)[C@H]1O[C@](O)(C(=O)O)C[C@@H](O)[C@H]1O", 
                    "IsomericSMILESSource" -> "https://glycopedia.eu/resources/presentation/bradyrhizose-fucose/"
                |>
            |>,
            "Furanose" -> <|
                "SymbolDescription" -> "Orange Flat Hexagon with Inscribed f", 
                "SymbolCode" -> {
                    CMYKColor[{0, Rational[13, 20], 1, 0}], 
                    Polygon[{
                        {0, 0.5}, 
                        {0.248, 0.19}, 
                        {0.752, 0.19}, 
                        {1, 0.5}, 
                        {0.752, 0.81}, 
                        {0.248, 0.81}
                    }],
                    CMYKColor[1, 1, 1, 1], 
                    Inset[Style["f", FontSize -> Scaled[0.55]]]
                }, 
                "\[Alpha]" -> <|
                    "FuranoseCodeName" -> "aDDhaf",  
                    "IsomericSMILES" -> "O=C(O)[C@@H](O)[C@@H]1O[C@@](O)(C(=O)O)C[C@H]1O", 
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=aD3dlyxHepf-ulosaric&format=smiles"
                |>, 
                "\[Beta]" -> <|
                    "FuranoseCodeName" -> "bDDhaf", 
                    "IsomericSMILES" -> "O=C(O)[C@@H](O)[C@@H]1O[C@](O)(C(=O)O)C[C@H]1O",
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=bD3dlyxHepf-ulosaric&format=smiles"
                |>
            |>
        |>,
        "D-Glycero-D-Manno-Heptose" -> <|
            "CodeName" -> "DDmanHep", 
            "SmilesFromSNFG" -> "C([C@H]([C@@H]1[C@H]([C@@H]([C@@H](C(O1)O)O)O)O)O)O", 
            "Pyranose" -> <|
                "SymbolDescription" -> "Pink Flat Hexagon", 
                "SymbolCode" -> {
                    CMYKColor[{0, Rational[47, 100], Rational[6, 25], 0}], 
                    Polygon[{
                        {0, 0.5}, 
                        {0.248, 0.19},
                        {0.752, 0.19}, 
                        {1, 0.5}, 
                        {0.752, 0.81}, 
                        {0.248, 0.81}
                    }]
                }, 
                "AnomericCarbonNumber" -> "C1", 
                "NucleophilePositions" -> {"C2", "C3", "C4", "C6", "C7"}, 
                "\[Alpha]" -> <|
                    "PyranoseCodeName" -> "aDDmanHepp", 
                    "IsomericSMILES" -> "[CH2](O)[C@@H](O)[C@@H](O1)[C@@H](O)[C@H](O)[C@H](O)[C@@H](O)1",
                    "IsomericSMILESSource" -> "https://csdb.glycoscience.ru/database/core/residues.php"
                |>, 
                "\[Beta]" -> <|
                    "PyranoseCodeName" -> "bDDmanHepp", 
                    "IsomericSMILES" -> "[CH2](O)[C@@H](O)[C@@H](O1)[C@@H](O)[C@H](O)[C@H](O)[C@H](O)1",
                    "IsomericSMILESSource" -> "https://csdb.glycoscience.ru/database/core/residues.php"
                |>
            |>,
            "Furanose" -> <|
                "SymbolDescription" -> "Pink Flat Hexagon with Inscribed f", 
                "SymbolCode" -> {
                    CMYKColor[{0, Rational[47, 100], Rational[6, 25], 0}], 
                    Polygon[{
                        {0, 0.5}, 
                        {0.248, 0.19},
                        {0.752, 0.19}, 
                        {1, 0.5}, 
                        {0.752, 0.81}, 
                        {0.248, 0.81}
                    }],
                    CMYKColor[1, 1, 1, 1], 
                    Inset[Style["f", FontSize -> Scaled[0.55]]]
                },
                "\[Alpha]" -> <|
                    "FuranoseCodeName" -> "aDDmanHepf",  
                    "IsomericSMILES" -> "OC[C@@H](O)[C@@H](O)[C@H]1O[C@H](O)[C@@H](O)[C@H]1O",  
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=aXDDmanHepf&format=smiles"
                |>, 
                "\[Beta]" -> <|
                    "FuranoseCodeName" -> "bDDmanHepf",  
                    "IsomericSMILES" -> "OC[C@@H](O)[C@@H](O)[C@H]1O[C@@H](O)[C@@H](O)[C@H]1O",  
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=bXDDmanHepf&format=smiles"
                |>
            |>
        |>,
        "N-Acetyl-D-Muramic Acid" -> <|
            "CodeName" -> "DMurNAc", 
            "SmilesFromSNFG" -> "C[C@H](C(=O)O)O[C@H]1[C@@H]([C@H](OC([C@@H]1NC(=O)C)O)CO)O", 
            "Pyranose" -> <|
                "SymbolDescription" -> "Purple Flat Hexagon", 
                "SymbolCode" -> {
                    CMYKColor[{Rational[19, 50], Rational[22, 25], 0, 0}], 
                    Polygon[{
                        {0, 0.5},
                        {0.248, 0.19}, 
                        {0.752, 0.19}, 
                        {1, 0.5}, 
                        {0.752, 0.81},
                        {0.248, 0.81}
                    }]
                }, 
                "AnomericCarbonNumber" -> "C1", 
                "NucleophilePositions" -> {"C3C", "C4", "C6"}, 
                "\[Alpha]" -> <|
                    "PyranoseCodeName" -> "aDMurpNAc", 
                    "IsomericSMILES" -> "C[C@H](C(=O)O)O[C@@H]1[C@H]([C@H](O[C@@H]([C@H]1O)CO)O)NC(=O)C", 
                    "IsomericSMILESSource" -> "https://pubchem.ncbi.nlm.nih.gov/compound/6323218"
                |>, 
                "\[Beta]" -> <|
                    "PyranoseCodeName" -> "bDMurpNAc", 
                    "IsomericSMILES" -> "C[C@H](C(=O)O)O[C@@H]1[C@H]([C@@H](O[C@@H]([C@H]1O)CO)O)NC(=O)C", 
                    "IsomericSMILESSource" -> "https://pubchem.ncbi.nlm.nih.gov/compound/12917651"
                |>
            |>,
            "Furanose" -> <|
                "SymbolDescription" -> "Purple Flat Hexagon with Inscribed f", 
                "SymbolCode" -> {
                    CMYKColor[{Rational[19, 50], Rational[22, 25], 0, 0}], 
                    Polygon[{
                        {0, 0.5},
                        {0.248, 0.19}, 
                        {0.752, 0.19}, 
                        {1, 0.5}, 
                        {0.752, 0.81},
                        {0.248, 0.81}
                    }],
                    CMYKColor[1, 1, 1, 1], 
                    Inset[Style["f", FontSize -> Scaled[0.55]]]
                }, 
                "\[Alpha]" -> <|
                    "FuranoseCodeName" -> "aDMurfNAc",  
                    "IsomericSMILES" -> "CC(=O)N[C@@H]1[C@@H](O[C@H](C)C(=O)O)[C@@H]([C@H](O)CO)O[C@@H]1O",  
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=Ac(1-2)aXMurf&format=smiles"
                |>, 
                "\[Beta]" -> <|
                    "FuranoseCodeName" -> "bDMurfNAc",  
                    "IsomericSMILES" -> "CC(=O)N[C@@H]1[C@@H](O[C@H](C)C(=O)O)[C@@H]([C@H](O)CO)O[C@H]1O",  
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=Ac(1-2)bXMurf&format=smiles"
                |>
            |>
        |>,
        "N-Glycolyl-Muramic Acid" -> <|
            "CodeName" -> "DMurNGc", 
            "SmilesFromSNFG" -> "C[C@H](C(=O)O)O[C@H]1[C@@H]([C@H](OC([C@@H]1NC(=O)CO)O)CO)O", 
            "Pyranose" -> <|
                "SymbolDescription" -> "Light Blue Flat Hexagon", 
                "SymbolCode" -> {
                    CMYKColor[{Rational[41, 100], Rational[1, 20], Rational[3, 100], 0}], 
                    Polygon[{
                        {0, 0.5}, 
                        {0.248, 0.19}, 
                        {0.752, 0.19}, 
                        {1, 0.5}, 
                        {0.752, 0.81}, 
                        {0.248, 0.81}
                    }]
                }, 
                "AnomericCarbonNumber" -> "C1", 
                "NucleophilePositions" -> {"C3C", "C4", "C6"}, 
                "\[Alpha]" -> <|"PyranoseCodeName" -> "aDMurpNGc", 
                    "IsomericSMILES" -> 
                    "C[C@H](C(=O)O)O[C@@H]1[C@H]([C@H](O[C@@H]([C@H]1O)CO)O)NC(=O)CO", 
                    "IsomericSMILESSource" -> "https://pubchem.ncbi.nlm.nih.gov/compound/156616268"
                |>, 
                "\[Beta]" -> <|
                    "PyranoseCodeName" -> "bDMurpNGc", 
                    "IsomericSMILES" -> "C[C@H](C(=O)O)O[C@@H]1[C@H]([C@@H](O[C@@H]([C@H]1O)CO)O)NC(=O)CO", 
                    "IsomericSMILESSource" -> "https://pubchem.ncbi.nlm.nih.gov/compound/156616078"
                |>
            |>,
            "Furanose" -> <|
                "SymbolDescription" -> "Light Blue Flat Hexagon with Inscribed f", 
                "SymbolCode" -> {
                    CMYKColor[{Rational[41, 100], Rational[1, 20], Rational[3, 100], 0}], 
                    Polygon[{
                        {0, 0.5}, 
                        {0.248, 0.19}, 
                        {0.752, 0.19}, 
                        {1, 0.5}, 
                        {0.752, 0.81}, 
                        {0.248, 0.81}
                    }],
                    CMYKColor[1, 1, 1, 1], 
                    Inset[Style["f", FontSize -> Scaled[0.55]]]
                },  
                "\[Alpha]" -> <|
                    "FuranoseCodeName" -> "aDMurfNGc", 
                    "IsomericSMILES" -> "OCC(=O)N[C@H]1[C@@H](O)O[C@@H]([C@@H]1O[C@H](C)C(=O)O)[C@H](O)CO",
                    "IsomericSMILESSource" -> "https://www.ebi.ac.uk/opsin/ws/" <> "2-[(2-hydroxyacetyl)amino]-3-O-[(1R)-1-carboxyethyl]-2-deoxy-alpha-D-glucofuranose" <> ".smi"
                |>, 
                "\[Beta]" -> <|
                    "FuranoseCodeName" -> "bDMurfNGc", 
                    "IsomericSMILES" -> "OCC(=O)N[C@H]1[C@H](O)O[C@@H]([C@@H]1O[C@H](C)C(=O)O)[C@H](O)CO", 
                    "IsomericSMILESSource" -> "https://www.ebi.ac.uk/opsin/ws/" <> "2-[(2-hydroxyacetyl)amino]-3-O-[(1R)-1-carboxyethyl]-2-deoxy-beta-D-glucofuranose" <> ".smi"
                |>
            |>
        |>, 
        "Muramic Acid" -> <|
            "CodeName" -> "DMur", 
            "SmilesFromSNFG" -> "C[C@H](C(=O)O)O[C@H]1[C@@H]([C@H](OC([C@@H]1N)O)CO)O", 
            "Pyranose" -> <|
                "SymbolDescription" -> "Brown Flat Hexagon", 
                "SymbolCode" -> {
                    CMYKColor[{Rational[8, 25], Rational[12, 25], Rational[19, 25], Rational[13, 100]}], 
                    Polygon[{
                        {0, 0.5}, 
                        {0.248, 0.19}, 
                        {0.752, 0.19}, 
                        {1, 0.5}, 
                        {0.752, 0.81}, 
                        {0.248, 0.81}
                    }]
                }, 
                "AnomericCarbonNumber" -> "C1", 
                "NucleophilePositions" -> {"C2N", "C3C", "C4", "C6"}, 
                "\[Alpha]" -> <|
                    "PyranoseCodeName" -> "aDMurp", 
                    "IsomericSMILES" -> "C[C@H](C(=O)O)O[C@@H]1[C@H]([C@H](O[C@@H]([C@H]1O)CO)O)N", 
                    "IsomericSMILESSource" -> "https://pubchem.ncbi.nlm.nih.gov/compound/9816401"
                    |>, 
                "\[Beta]" -> <|
                    "PyranoseCodeName" -> "bDMurp", 
                    "IsomericSMILES" -> "[CH2](O)[C@@H](O1)[C@@H](O)[C@H](O[C@H]([CH3])[C](=O)O)[C@@H](N)[C@H](O)1", 
                    "IsomericSMILESSource" -> "https://csdb.glycoscience.ru/database/core/residues.php"
                |>
            |>,
            "Furanose" -> <|
                "SymbolDescription" -> "Brown Flat Hexagon with Inscribed f", 
                "SymbolCode" -> {
                    CMYKColor[{Rational[8, 25], Rational[12, 25], Rational[19, 25], Rational[13, 100]}], 
                    Polygon[{
                        {0, 0.5}, 
                        {0.248, 0.19}, 
                        {0.752, 0.19}, 
                        {1, 0.5}, 
                        {0.752, 0.81}, 
                        {0.248, 0.81}
                    }],
                    CMYKColor[1, 1, 1, 1], 
                    Inset[Style["f", FontSize -> Scaled[0.55]]]
                },  
                "\[Alpha]" -> <|
                    "FuranoseCodeName" -> "aDMurf",  
                    "IsomericSMILES" -> "C[C@@H](O[C@@H]1[C@@H](N)[C@@H](O)O[C@@H]1[C@H](O)CO)C(=O)O",  
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=aXMurf&format=smiles"
                |>, 
                "\[Beta]" -> <|
                    "FuranoseCodeName" -> "bDMurf",  
                    "IsomericSMILES" -> "C[C@@H](O[C@@H]1[C@@H](N)[C@H](O)O[C@@H]1[C@H](O)CO)C(=O)O",  
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=bXMurf&format=smiles"
                |>
            |>
        |> 
    |>,
    "Furanose-Leaning" -> <|
        "L-Apiose" -> <|
            "CodeName" -> "LApi", 
            "SmilesFromSNFG" -> "C1[C@@]([C@H](C(O1)O)O)(CO)O",
            "Furanose" -> <|
                "SymbolDescription" -> "Blue Pentagon with Inscribed f",
                "SymbolCode" -> {
                    CMYKColor[{1, Rational[1, 2], 0, 0}](*blue assuming I copied right one*),
                    Polygon[CirclePoints[5]],
                    CMYKColor[1, 1, 1, 1], 
                    Inset[Style["f", FontSize -> Scaled[0.55]]]
                }, 
                "\[Alpha]" -> <|
                    "FuranoseCodeName" -> "aLApif", 
                    "IsomericSMILES" -> "OC[C@]1(O)CO[C@@H](O)[C@H]1O",
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=" ~~ "aLApif" ~~ "&format=smiles"
                |>, 
                "\[Beta]" -> <|
                    "FuranoseCodeName" -> "bLApif", 
                    "IsomericSMILES" -> "OC[C@]1(O)CO[C@H](O)[C@H]1O", 
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=" ~~ "bLApif" ~~ "&format=smiles"
                |>
            |>
        |>,
        "D-Fructose" -> <|
            "CodeName" -> "DFru", 
            "SmilesFromSNFG" -> "C1[C@H]([C@H]([C@@H](C(O1)(CO)O)O)O)O", 
            "Pyranose" -> <|
                "SymbolDescription" -> "Green Pentagon", 
                "SymbolCode" -> {
                    CMYKColor[{1, 0, 1, 0}], 
                    Polygon[{
                        {(Rational[5, 8] + Rational[-1, 8] 5^Rational[1, 2])^Rational[1, 2], Rational[1, 4] (-1 - 5^Rational[1, 2])}, 
                        {(Rational[5, 8] + Rational[1, 8] 5^Rational[1, 2])^Rational[1, 2], Rational[1, 4] (-1 + 5^Rational[1, 2])}, 
                        {0,1},
                        {-(Rational[5, 8] + Rational[1, 8] 5^Rational[1, 2])^Rational[1,2], Rational[1, 4] (-1 + 5^Rational[1, 2])}, 
                        {-(Rational[5, 8] + Rational[-1, 8] 5^Rational[1, 2])^Rational[1, 2], Rational[1, 4] (-1 - 5^Rational[1, 2])}
                    }]
                }, 
                "AnomericCarbonNumber" -> "C2", 
                "NucleophilePositions" -> {"C3", "C4", "C5"}, 
                "\[Alpha]" -> <|
                    "PyranoseCodeName" -> "aDFrup", 
                    "IsomericSMILES" -> "C1[C@H]([C@H]([C@@H]([C@@](O1)(CO)O)O)O)O",
                    "IsomericSMILESSource" -> "https://pubchem.ncbi.nlm.nih.gov/compound/440545"
                |>, 
                "\[Beta]" -> <|
                    "PyranoseCodeName" -> "bDFrup", 
                    "IsomericSMILES" -> "C1[C@H]([C@H]([C@@H]([C@](O1)(CO)O)O)O)O",
                    "IsomericSMILESSource" -> "https://pubchem.ncbi.nlm.nih.gov/compound/24310"
                |>
            |>,
            "Furanose" -> <|
                "SymbolDescription" -> "Green Pentagon with Inscribed f", 
                "SymbolCode" -> {
                    CMYKColor[{1, 0, 1, 0}], 
                    Polygon[{
                        {(Rational[5, 8] + Rational[-1, 8] 5^Rational[1, 2])^Rational[1, 2], Rational[1, 4] (-1 - 5^Rational[1, 2])}, 
                        {(Rational[5, 8] + Rational[1, 8] 5^Rational[1, 2])^Rational[1, 2], Rational[1, 4] (-1 + 5^Rational[1, 2])}, 
                        {0,1},
                        {-(Rational[5, 8] + Rational[1, 8] 5^Rational[1, 2])^Rational[1,2], Rational[1, 4] (-1 + 5^Rational[1, 2])}, 
                        {-(Rational[5, 8] + Rational[-1, 8] 5^Rational[1, 2])^Rational[1, 2], Rational[1, 4] (-1 - 5^Rational[1, 2])}
                    }],
                    CMYKColor[1, 1, 1, 1], 
                    Inset[Style["f", FontSize -> Scaled[0.55]]]
                },  
                "\[Alpha]" -> <|
                    "FuranoseCodeName" -> "aDFruf", 
                    "IsomericSMILES" -> "OC[C@H]1O[C@@](O)(CO)[C@@H](O)[C@@H]1O", 
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=aDFruf&format=smiles"
                |>, 
                "\[Beta]" -> <|
                    "FuranoseCodeName" -> "bDFruf", 
                    "IsomericSMILES" -> "OC[C@H]1O[C@](O)(CO)[C@@H](O)[C@@H]1O", 
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=bDFruf&format=smiles"
                |>
            |>
        |>, 
        "D-Tagatose" -> <|
            "CodeName" -> "DTag", 
            "SmilesFromSNFG" -> "C1[C@H]([C@@H]([C@@H](C(O1)(CO)O)O)O)O", 
            "Pyranose" -> <|
                "SymbolDescription" -> "Yellow Pentagon", 
                "SymbolCode" -> {
                    CMYKColor[{0, Rational[3, 20], 1, 0}], 
                    Polygon[{
                        {(Rational[5, 8] + Rational[-1, 8] 5^Rational[1, 2])^Rational[1, 2], Rational[1, 4] (-1 - 5^Rational[1, 2])}, 
                        {(Rational[5, 8] + Rational[1, 8] 5^Rational[1, 2])^Rational[1, 2], Rational[1, 4] (-1 + 5^Rational[1, 2])},
                        {0, 1}, 
                        {-(Rational[5, 8] + Rational[1, 8] 5^Rational[1, 2])^Rational[1, 2], Rational[1, 4] (-1 + 5^Rational[1, 2])}, 
                        {-(Rational[5, 8] + Rational[-1, 8] 5^Rational[1, 2])^Rational[1, 2], Rational[1, 4] (-1 - 5^Rational[1, 2])}
                    }]
                }, 
                "AnomericCarbonNumber" -> "C2", 
                "NucleophilePositions" -> {"C3", "C4", "C5"}, 
                "\[Alpha]" -> <|
                    "PyranoseCodeName" -> "aDTagp", 
                    "IsomericSMILES" -> "C1[C@H]([C@@H]([C@@H]([C@@](O1)(CO)O)O)O)O", 
                    "IsomericSMILESSource" -> "https://pubchem.ncbi.nlm.nih.gov/compound/2724552"
                |>, 
                "\[Beta]" -> <|
                    "PyranoseCodeName" -> "bDTagp", 
                    "IsomericSMILES" -> "C1[C@H]([C@@H]([C@@H]([C@](O1)(CO)O)O)O)O",
                    "IsomericSMILESSource" -> "https://pubchem.ncbi.nlm.nih.gov/compound/14408225"
                |>
            |>,
            "Furanose" -> <|
                "SymbolDescription" -> "Yellow Pentagon with Inscribed f", 
                "SymbolCode" -> {
                    CMYKColor[{0, Rational[3, 20], 1, 0}], 
                    Polygon[{
                        {(Rational[5, 8] + Rational[-1, 8] 5^Rational[1, 2])^Rational[1, 2], Rational[1, 4] (-1 - 5^Rational[1, 2])}, 
                        {(Rational[5, 8] + Rational[1, 8] 5^Rational[1, 2])^Rational[1, 2], Rational[1, 4] (-1 + 5^Rational[1, 2])},
                        {0, 1}, 
                        {-(Rational[5, 8] + Rational[1, 8] 5^Rational[1, 2])^Rational[1, 2], Rational[1, 4] (-1 + 5^Rational[1, 2])}, 
                        {-(Rational[5, 8] + Rational[-1, 8] 5^Rational[1, 2])^Rational[1, 2], Rational[1, 4] (-1 - 5^Rational[1, 2])}
                    }],
                    CMYKColor[1, 1, 1, 1], 
                    Inset[Style["f", FontSize -> Scaled[0.55]]]
                },
                "\[Alpha]" -> <|
                    "FuranoseCodeName" -> "aDTagf", 
                    "IsomericSMILES" -> "OC[C@H]1O[C@@](O)(CO)[C@@H](O)[C@H]1O", 
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=aDTagf&format=smiles"
                |>, 
                "\[Beta]" -> <|
                    "FuranoseCodeName" -> "bDTagf", 
                    "IsomericSMILES" -> "OC[C@H]1O[C@](O)(CO)[C@@H](O)[C@H]1O",  
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=bDTagf&format=smiles"
                |>
            |>
        |>,
        "L-Sorbose" -> <|
            "CodeName" -> "LSor", 
            "SmilesFromSNFG" -> "C1[C@@H]([C@H]([C@@H](C(O1)(CO)O)O)O)O", 
            "Pyranose" -> <|
                "SymbolDescription" -> "Orange Pentagon", 
                "SymbolCode" -> {
                    CMYKColor[{0, Rational[13, 20], 1, 0}], 
                    Polygon[{
                        {(Rational[5, 8] + Rational[-1, 8] 5^Rational[1, 2])^Rational[1, 2], Rational[1, 4] (-1 - 5^Rational[1, 2])}, 
                        {(Rational[5, 8] + Rational[1, 8] 5^Rational[1, 2])^Rational[1, 2], Rational[1, 4] (-1 + 5^Rational[1, 2])}, 
                        {0, 1},
                        {-(Rational[5, 8] + Rational[1, 8] 5^Rational[1, 2])^Rational[1, 2], Rational[1, 4] (-1 + 5^Rational[1, 2])}, 
                        {-(Rational[5, 8] + Rational[-1, 8] 5^Rational[1, 2])^Rational[1, 2], Rational[1, 4] (-1 - 5^Rational[1, 2])}
                        }]
                    }, 
                "AnomericCarbonNumber" -> "C2", 
                "NucleophilePositions" -> {"C3", "C4", "C5"}, 
                "\[Alpha]" -> <|
                    "PyranoseCodeName" -> "aLSorp", 
                    "IsomericSMILES" -> "C1[C@@H]([C@H]([C@@H]([C@](O1)(CO)O)O)O)O",
                    "IsomericSMILESSource" -> 
                    "https://pubchem.ncbi.nlm.nih.gov/compound/441484"
                |>, 
                "\[Beta]" -> <|
                    "PyranoseCodeName" -> "bLSorp", 
                    "IsomericSMILES" -> "C1[C@@H]([C@H]([C@@H]([C@@](O1)(CO)O)O)O)O", 
                    "IsomericSMILESSource" -> "https://pubchem.ncbi.nlm.nih.gov/compound/6992107"
                |>
            |>,
            "Furanose" -> <|
                "SymbolDescription" -> "Orange Pentagon with Inscribed f", 
                "SymbolCode" -> {
                    CMYKColor[{0, Rational[13, 20], 1, 0}], 
                    Polygon[{
                        {(Rational[5, 8] + Rational[-1, 8] 5^Rational[1, 2])^Rational[1, 2], Rational[1, 4] (-1 - 5^Rational[1, 2])}, 
                        {(Rational[5, 8] + Rational[1, 8] 5^Rational[1, 2])^Rational[1, 2], Rational[1, 4] (-1 + 5^Rational[1, 2])}, 
                        {0, 1},
                        {-(Rational[5, 8] + Rational[1, 8] 5^Rational[1, 2])^Rational[1, 2], Rational[1, 4] (-1 + 5^Rational[1, 2])}, 
                        {-(Rational[5, 8] + Rational[-1, 8] 5^Rational[1, 2])^Rational[1, 2], Rational[1, 4] (-1 - 5^Rational[1, 2])}
                    }],
                    CMYKColor[1, 1, 1, 1], 
                    Inset[Style["f", FontSize -> Scaled[0.55]]]
                }, 
                "\[Alpha]" -> <|
                    "FuranoseCodeName" -> "aLSorf", 
                    "IsomericSMILES" -> "OC[C@@H]1O[C@](O)(CO)[C@@H](O)[C@@H]1O", 
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=aLSorf&format=smiles"
                |>, 
                "\[Beta]" -> <|
                    "FuranoseCodeName" -> "bLSorf", 
                    "IsomericSMILES" -> "OC[C@@H]1O[C@@](O)(CO)[C@@H](O)[C@@H]1O", 
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=bLSorf&format=smiles"
                |>
            |>
        |>, 
        "D-Psicose" -> <|
            "CodeName" -> "DPsi", 
            "SmilesFromSNFG" -> "C1[C@H]([C@H]([C@H](C(O1)(CO)O)O)O)O", 
            "Pyranose" -> <|
                "SymbolDescription" -> "Pink Pentagon", 
                "SymbolCode" -> {
                    CMYKColor[{0, Rational[47, 100], Rational[6, 25], 0}], 
                    Polygon[{
                        {(Rational[5, 8] + Rational[-1, 8] 5^Rational[1, 2])^Rational[1, 2], Rational[1, 4] (-1 - 5^Rational[1, 2])}, 
                        {(Rational[5, 8] + Rational[1, 8] 5^Rational[1, 2])^Rational[1, 2], Rational[1, 4] (-1 + 5^Rational[1, 2])}, 
                        {0, 1}, 
                        {-(Rational[5, 8] + Rational[1, 8] 5^Rational[1, 2])^Rational[1, 2], Rational[1, 4] (-1 + 5^Rational[1, 2])}, 
                        {-(Rational[5, 8] + Rational[-1, 8] 5^Rational[1, 2])^Rational[1, 2], Rational[1, 4] (-1 - 5^Rational[1, 2])}
                        }]
                    }, 
                "AnomericCarbonNumber" -> "C2", 
                "NucleophilePositions" -> {"C3", "C4", "C5"}, 
                "\[Alpha]" -> <|
                    "PyranoseCodeName" -> "aDPsip", 
                    "IsomericSMILES" -> "[CH2](O1)[C@@H](O)[C@@H](O)[C@@H](O)[C@@](O)1[CH2](O)", 
                    "IsomericSMILESSource" -> "https://csdb.glycoscience.ru/database/core/residues.php"
                |>, 
                "\[Beta]" -> <|
                    "PyranoseCodeName" -> "bDPsip", 
                    "IsomericSMILES" -> "C1[C@H]([C@H]([C@H]([C@](O1)(CO)O)O)O)O", 
                    "IsomericSMILESSource" -> "https://pubchem.ncbi.nlm.nih.gov/compound/5317407"
                |>
            |>,
            "Furanose" -> <|
                "SymbolDescription" -> "Pink Pentagon with Inscribed f", 
                "SymbolCode" -> {
                    CMYKColor[{0, Rational[47, 100], Rational[6, 25], 0}], 
                    Polygon[{
                        {(Rational[5, 8] + Rational[-1, 8] 5^Rational[1, 2])^Rational[1, 2], Rational[1, 4] (-1 - 5^Rational[1, 2])}, 
                        {(Rational[5, 8] + Rational[1, 8] 5^Rational[1, 2])^Rational[1, 2], Rational[1, 4] (-1 + 5^Rational[1, 2])}, 
                        {0, 1}, 
                        {-(Rational[5, 8] + Rational[1, 8] 5^Rational[1, 2])^Rational[1, 2], Rational[1, 4] (-1 + 5^Rational[1, 2])}, 
                        {-(Rational[5, 8] + Rational[-1, 8] 5^Rational[1, 2])^Rational[1, 2], Rational[1, 4] (-1 - 5^Rational[1, 2])}
                    }],
                    CMYKColor[1, 1, 1, 1], 
                    Inset[Style["f", FontSize -> Scaled[0.55]]]
                }, 
                "\[Alpha]" -> <|
                    "FuranoseCodeName" -> "aDPsif", 
                    "IsomericSMILES" -> "OC[C@H]1O[C@@](O)(CO)[C@H](O)[C@@H]1O", 
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=aDPsif&format=smiles"
                |>, 
                "\[Beta]" -> <|
                    "FuranoseCodeName" -> "bDPsif", 
                    "IsomericSMILES" -> "OC[C@H]1O[C@](O)(CO)[C@H](O)[C@@H]1O", 
                    "IsomericSMILESSource" -> "http://csdb.glycoscience.ru/database/core/convert_api.php?csdb=bDPsif&format=smiles"
                |>
            |>
        |>   
    |>         
|>;

(* ~~~ SMARTS Patterns to Make Each Glycosidic Linkage in SNFG Dataset Defined ~~~ *)

(* For 21 classes of acceptors so far - keys, below -, a SMARTS string for each position where there's a nucleophile O or N, to do glycosidic linkage formation *)
(* These have all passed a preliminary test where they're used to make a disaccharide of Glc donor + the first SNFG example of that class of accceptor *)
(* All SNFG pyranoses are included, furanoses (TODO) coming soon. Sometimes a whole SNFG row is a class, while other times the row had to be split up *)
acceptorSMARTSforSNFG = <|
    "Hexopyranose" -> <|
        (* TODO put N-1 on all of them so you can make things like trehelose - not common but existent *)
        "N-1" -> "[OX2H1:211][CX4H1:210][OX2:200][CX4H1:250]([CX4H2:260])[CX4H1:240][CX4H1:230][CX4H1:220]",
        "N-2" -> "[OX2H1:221][CX4H1:220][CX4H1:210]([OX2H1:211])[OX2:200][CX4H1:250][CX4H2:260]",
        "N-3" ->  "[OX2H1:231][CX4H1:230][CX4H1:220][CX4H1:210]([OX2H1:211])[OX2:200][CX4H1:250][CX4H2:260]",
        "N-4" -> "[OX2H1:241][CX4H1:240][CX4H1:250]([CX4H2:260])[OX2:200][CX4H1:210]([OX2H1:211])[CX4H1:220][OX2H1:221]",
        "N-6" ->  "[OX2H1:261][CX4H2:260][CX4H1:250][OX2:200][CX4H1:210]([OX2H1:211])[CX4H1:220][OX2H1:221]"
    |>,
    "N-Acetyl-Hexopyranosamine" -> <|
        "N-3" -> "[OX2H1:231][CX4H1:230][CX4H1:220]([NX3H2:221])[CX4H1:210]([OX2H1:211])[OX2:200][CX4H1:250][CX4H2:260]",
        (* N-4 pattern was used in the test where I made a complex polysaccharide from the 2016 Crispin paper *)
        "N-4" -> "[OX2H1:241][CX4H1:240][CX4H1:250]([CX4H2:260])[OX2:200][CX4H1:210]([OX2H1:211])[CX4H1:220][NX3H1:221]",
        "N-6" ->  "[OX2H1:261][CX4H2:260][CX4H1:250][OX2:200][CX4H1:210]([OX2H1:211])[CX4H1:220][NX3H1:221]"
    |>,
    "Hexopyranosamine" -> <|
        "N-2N" -> "[NX3H2:221][CX4H1:220][CX4H1:210]([OX2H1:211])[OX2:200][CX4H1:250][CX4H2:260]",
        "N-3" -> "[OX2H1:231][CX4H1:230][CX4H1:220]([NX3H2:221])[CX4H1:210]([OX2H1:211])[OX2:200][CX4H1:250][CX4H2:260]",
        "N-4" -> "[OX2H1:241][CX4H1:240][CX4H1:230][CX4H1:220]([NX3H2:221])[CX4H1:210]([OX2H1:211])[OX2:200][CX4H1:250][CX4H2:260]",
        "N-6" -> "[OX2H1:261][CX4H1:260][CX4H1:250][OX2:200][CX4H1:210]([OX2H1:211])[CX4H1:220][NX3H2:221]"
    |>,
    "Hexopyranuronate" -> <|
        "N-2" -> "[OX2H1:221][CX4H1:220][CX4H1:210]([OX2H1:211])[OX2:200][CX4H1:250][CX3:260]",
        "N-3" -> "[OX2H1:231][CX4H1:230][CX4H1:220][CX4H1:210]([OX2H1:211])[OX2:200][CX4H1:250][CX3:260]",
        "N-4" -> "[OX2H1:241][CX4H1:240][CX4H1:250]([CX3:260])[OX2:200][CX4H1:210][OX2H1:211]",
        (* A means an acid position. These are for synthetic linkages, not nec in nature but readily accessible in lab *)
        "N-6A" -> "[OX2H1:261][CX3:260][CX4H1:250][OX2:200][CX4H1:210][OX2H1:211]"
    |>,
    "6-Deoxyhexopyranose" -> <|
        "N-2" -> "[OX2H1:221][CX4H1:220][CX4H1:210]([OX2H1:211])[OX2:200][CX4H1:250][CX4H3:260]", 
        "N-3" -> "[OX2H1:231][CX4H1:230][CX4H1:220][CX4H1:210]([OX2H1:211])[OX2:200][CX4H1:250][CX4H3:260]", 
        "N-4" -> "[OX2H1:241][CX4H1:240][CX4H1:250]([CX4H3:260])[OX2:200][CX4H1:210][OX2H1:211]"
    |>,
    "N-Acetyl-Deoxyhexopyranose" -> <|
        "N-3" -> "[OX2H1:231][CX4H1:230][CX4H1:220]([NX3H1:221])[CX4H1:210]([OX2H1:211])[OX2:200][CX4H1:250][CX4H3:260]",
        "N-4" -> "[OX2H1:241][CX4H1:240][CX4H1:230][CX4H1:220]([NX3H1:221])[CX4H1:210]([OX2H1:211])[OX2:200][CX4H1:250][CX4H3:260]"
    |>,
    (* Olip and Digp *)
    "(2,6)-DiDeoxyhexopyranose" -> <|
        "N-3" -> "[OX2H1:231][CX4H1:230][CX4H2:220][CX4H1:210]([OX2H1:211])[OX2:200][CX4H1:250][CX4H3:260]", 
        "N-4" -> "[OX2H1:241][CX4H1:240][CX4H1:230][CX4H2:220][CX4H1:210]([OX2H1:211])[OX2:200][CX4H1:250][CX4H3:260]"
    |>,  
    (* Tyvp, Avep, Parp, and Colp *)
    "(3,6)-DiDeoxyhexopyranose"  -> <|
        "N-2" -> "[OX2H1:221][CX4H1:220][CX4H2:230][CX4H1:240][CX4H1:250]([CX4H3:260])[OX2:200][CX4H1:210][OX2H1:211]",
        "N-3" -> "[OX2H1:241][CX4H1:240][CX4H1:250]([CX4H3:260])[OX2:200][CX4H1:210]([OX2H1:211])[CX4H1:220][CX4H2:230]"
    |>,
    "Pentopyranose" -> <|
        "N-2" -> "[OX2H1:221][CX4H1:220][CX4H1:230][CX4H1:240][CX4H2:250][OX2:200][CX4H1:210][OX2H1:211]",
        "N-3" -> "[OX2H1:231][CX4H1:230][CX4H1:240][CX4H2:250][OX2:200][CX4H1:210]([OX2H1:211])[CX4H1:220]",
        "N-4" -> "[OX2H1:241][CX4H1:240][CX4H2:250][OX2:200][CX4H1:210]([OX2H1:211])[CX4H1:220][CX4H1:230]"
    |>,
    (* 3d-nonulosonic acids follow: *)
    "Kdnp" -> <|
        "N-4" -> "[OX2H1:241][CX4H1:240][CX4H2:230][CX4:220]([OX2H1:221])([CX3:210])[OX2:200][CX4H1:260]([CX4H1:270][CX4H1:280][CX4H2:290])[CX4H1:250]",
        "N-5" -> "[OX2H1:251][CX4H1:250][CX4H1:240][CX4H2:230][CX4:220]([OX2H1:221])([CX3:210])[OX2:200][CX4H1:260][CX4H1:270][CX4H1:280][CX4H2:290]",
        "N-7" -> "[OX2H1:271][CX4H1:270]([CX4H1:280][CX4H2:290])[CX4H1:260][OX2:200][CX4:220]([OX2H1:221])([CX3:210])[CX4H2:230][CX4H1:240][CX4H1:250]",
        "N-8" -> "[OX2H1:281][CX4H1:280]([CX4H2:290])[CX4H1:270][CX4H1:260][OX2:200][CX4:220]([OX2H1:221])([CX3:210])[CX4H2:230][CX4H1:240][CX4H1:250]",
        "N-9" -> "[OX2H1:291][CX4H2:290][CX4H1:280][CX4H1:270][CX4H1:260][OX2:200][CX4:220]([OX2H1:221])([CX3:210])[CX4H2:230][CX4H1:240][CX4H1:250]"
    |>,
    "Neup5Ac and Neup5Gc" -> <|
        "N-4" -> "[OX2H1:241][CX4H1:240][CX4H2:230][CX4:220]([OX2H1:221])([CX3:210])[OX2:200][CX4H1:260]([CX4H1:270][CX4H1:280][CX4H2:290])[CX4H1:250][NX3H1:251]",
        "N-7" -> "[OX2H1:271][CX4H1:270]([CX4H1:280][CX4H2:290])[CX4H1:260][OX2:200][CX4:220]([OX2H1:221])([CX3:210])[CX4H2:230][CX4H1:240][CX4H1:250][NX3H1:251]",
        "N-8" -> "[OX2H1:281][CX4H1:280]([CX4H2:290])[CX4H1:270][CX4H1:260][OX2:200][CX4:220]([OX2H1:221])([CX3:210])[CX4H2:230][CX4H1:240][CX4H1:250][NX3H1:251]",
        "N-9" -> "[OX2H1:291][CX4H2:290][CX4H1:280][CX4H1:270][CX4H1:260][OX2:200][CX4:220]([OX2H1:221])([CX3:210])[CX4H2:230][CX4H1:240][CX4H1:250][NX3H1:251]"
    |>,
    "Neup" -> <|
        "N-4" -> "[OX2H1:241][CX4H1:240][CX4H2:230][CX4:220]([OX2H1:221])([CX3:210])[OX2:200][CX4H1:260]([CX4H1:270][CX4H1:280][CX4H2:290])[CX4H1:250][NX3H2:251]", 
        "N-5N" -> "[NX3H2:251][CX4H1:250][CX4H1:240][CX4H2:230][CX4:220]([OX2H1:221])([CX3:210])[OX2:200][CX4H1:260][CX4H1:270][CX4H1:280][CX4H2:290]", 
        "N-7" -> "[OX2H1:271][CX4H1:270]([CX4H1:280][CX4H2:290])[CX4H1:260][OX2:200][CX4:220]([OX2H1:221])([CX3:210])[CX4H2:230][CX4H1:240][CX4H1:250][NX3H2:251]", 
        "N-8" -> "[OX2H1:281][CX4H1:280]([CX4H2:290])[CX4H1:270][CX4H1:260][OX2:200][CX4:220]([OX2H1:221])([CX3:210])[CX4H2:230][CX4H1:240][CX4H1:250][NX3H2:251]", 
        "N-9" -> "[OX2H1:291][CX4H2:290][CX4H1:280][CX4H1:270][CX4H1:260][OX2:200][CX4:220]([OX2H1:221])([CX3:210])[CX4H2:230][CX4H1:240][CX4H1:250][NX3H2:251]"
    |>,
    (* (3,9)-DiDeoxy-Nonulosonic Acids - again the row *)
    "(3,9)-DiDeoxy-Nonulosonic Acids (pyr)" ->  <|
        "N-4" -> "[OX2H1:241][CX4H1:240][CX4H1:250]([NX3H2:251])[CX4H1:260]([CX4H1:270][CX4H1:280][CX4H3:290])[OX2:200][CX4:220]([OX2H1:221])([CX3:210])[CX4H2:230]",
        "N-5N" -> "[NX3H2:251][CX4H1:250][CX4H1:260]([CX4H1:270][CX4H1:280][CX4H3:290])[OX2:200][CX4:220]([OX2H1:221])([CX3:210])[CX4H2:230][CX4H1:240]",
        "N-7N" -> "[NX3H2:271][CX4H1:270]([CX4H1:280][CX4H3:290])[CX4H1:260][OX2:200][CX4:220]([OX2H1:221])([CX3:210])[CX4H2:230][CX4H1:240][CX4H1:250][NX3H2:251]",
        "N-8" -> "[OX2H1:281][CX4H1:280]([CX4H3:290])[CX4H1:270][CX4H1:260][OX2:200][CX4:220]([OX2H1:221])([CX3:210])[CX4H2:230][CX4H1:240][CX4H1:250][NX3H2:251]"
    |>,
    (* Special pyranoses. Many have practically the whole molecule specified so that they're selective... *)
    (* in case the wrong residue gets fed into the reaction, it often won't react *)
    "Bacp" -> <|
        "N-2N" -> "[NX3H2:221][CX4H1:220][CX4H1:230][CX4H1:240]([NX3H2:241])[CX4H1:250]([CX4H3:260])[OX2:200][CX4H1:210][OX2H1:211]",
        "N-3" -> "[OX2H1:231][CX4H1:230][CX4H1:240]([NX3H2:241])[CX4H1:250]([CX4H3:260])[OX2:200][CX4H1:210]([OX2H1:211])[CX4H1:220][NX3H2:221]",
        "N-4N" -> "[NX3H2:241][CX4H1:240][CX4H1:250]([CX4H3:260])[OX2:200][CX4H1:210]([OX2H1:211])[CX4H1:220]([NX3H2:221])[CX4H1:230]"
    |>,
    "LDmanHepp and DDmanHepp" -> <|
        "N-2" -> "[OX2H1:221][CX4H1:220][CX4H1:230][CX4H1:240][CX4H1:250]([CX4H1:260][CX4H2:270])[OX2:200][CX4H1:210][OX2H1:211]",
        "N-3" -> "[OX2H1:231][CX4H1:230][CX4H1:240][CX4H1:250]([CX4H1:260][CX4H2:270])[OX2:200][CX4H1:210]([OX2H1:211])[CX4H1:220]",
        "N-4" -> "[OX2H1:241][CX4H1:240][CX4H1:250]([CX4H1:260][CX4H2:270])[OX2:200][CX4H1:210]([OX2H1:211])[CX4H1:220][CX4H1:230]",
        "N-6" -> "[OX2H1:261][CX4H1:260]([CX4H2:270])[CX4H1:250][OX2:200][CX4H1:210]([OX2H1:211])[CX4H1:220][CX4H1:230][CX4H1:240]",
        "N-7" -> "[OX2H1:271][CX4H2:270][CX4H1:260][CX4H1:250][OX2:200][CX4H1:210]([OX2H1:211])[CX4H1:220][CX4H1:230][CX4H1:240]"
    |>,
    "Kdop" -> <|
        "N-4" -> "[OX2H1:241][CX4H1:240][CX4H2:230][CX4:220]([OX2H1:221])([CX3:210])[OX2:200][CX4H1:260]([CX4H1:270][CX4H2:280])[CX4H1:250]",
        "N-5" -> "[OX2H1:251][CX4H1:250][CX4H1:240][CX4H2:230][CX4:220]([OX2H1:221])([CX3:210])[OX2:200][CX4H1:260][CX4H1:270][CX4H2:280]",
        "N-7" -> "[OX2H1:271][CX4H1:270]([CX4H2:280])[CX4H1:260][CX4H1:250][CX4H1:240][CX4H2:230][CX4:220]([OX2H1:221])([CX3:210])[OX2:200]",
        "N-8" -> "[OX2H1:281][CX4H2:280][CX4H1:270][CX4H1:260][CX4H1:250][CX4H1:240][CX4H2:230][CX4:220]([OX2H1:221])([CX3:210])[OX2:200]"
    |>,
    "Dhap" -> <|
        "N-4" -> "[OX2H1:241][CX4H1:240][CX4H1:250][CX4H1:260]([CX3:270])[OX2:200][CX4:220]([OX2H1:221])([CX3:210])[CX4H2:230]",
        "N-5" -> "[OX2H1:251][CX4H1:250][CX4H1:260]([CX3:270])[OX2:200][CX4:220]([OX2H1:221])([CX3:210])[CX4H2:230][CX4H1:240]",
        "N-7A" -> "[OX2H1:271][CX3:270][CX4H1:260][OX2:200][CX4:220]([OX2H1:221])([CX3:210])[CX4H2:230][CX4H1:240][CX4H1:250]"
    |>,
    "MurpNAc" -> <|
        "N-3CA" -> "[OX2H1:234][CX3:233][CX4H1:232][OX2:231][CX4H1:230][CX4H1:240][CX4H1:250]([CX4H2:260])[OX2:200][CX4H1:210]([OX2H1:211])[CX4H1:220][NX3H1:221][CX3:222][CX4H3:223]",
        "N-4" -> "[OX2H1:241][CX4H1:240][CX4H1:250]([CX4H2:260])[OX2:200][CX4H1:210]([OX2H1:211])[CX4H1:220]([NX3H1:221][CX3:222][CX4H3:223])[CX4H1:230][OX2:231][CX4H1:232][CX3:233][OX2H1:234]",
        "N-6" -> "[OX2H1:261][CX4H2:260][CX4H1:250][OX2:200][CX4H1:210]([OX2H1:211])[CX4H1:220]([NX3H1:221][CX3:222][CX4H3:223])[CX4H1:230]([OX2:231][CX4H1:232][CX3:233][OX2H1:234])[CX4H1:240]"
    |>,
    "MurpNGc" -> <|
        "N-2CA" -> "[OX2H1:224][CX4H2:223][CX3:222][NX3H1:221][CX4H1:220][CX4H1:230]([OX2:231][CX4H1:232][CX3:233][OX2H1:234])[CX4H1:240][CX4H1:250]([CX4H2:260])[OX2:200][CX4H1:210][OX2H1:211]",
        "N-3CA" -> "[OX2H1:234][CX3:233][CX4H1:232][OX2:231][CX4H1:230][CX4H1:240][CX4H1:250]([CX4H2:260])[OX2:200][CX4H1:210]([OX2H1:211])[CX4H1:220][NX3H1:221][CX3:222][CX4H2:223]",
        "N-4" -> "[OX2H1:241][CX4H1:240][CX4H1:250]([CX4H2:260])[OX2:200][CX4H1:210]([OX2H1:211])[CX4H1:220]([NX3H1:221][CX3:222][CX4H2:223])[CX4H1:230][OX2:231][CX4H1:232][CX3:233][OX2H1:234]",
        "N-6" -> "[OX2H1:261][CX4H2:260][CX4H1:250][OX2:200][CX4H1:210]([OX2H1:211])[CX4H1:220]([NX3H1:221][CX3:222][CX4H2:223])[CX4H1:230]([OX2:231][CX4H1:232][CX3:233][OX2H1:234])[CX4H1:240]"
    |>,
    "Murp" ->  <|
        "N-2N" -> "[NX3H2:221][CX4H1:220][CX4H1:230]([OX2:231][CX4H1:232][CX3:233][OX2H1:234])[CX4H1:240][CX4H1:250]([CX4H2:260])[OX2:200][CX4H1:210][OX2H1:211]",
        "N-3CA" -> "[OX2H1:234][CX3:233][CX4H1:232][OX2:231][CX4H1:230][CX4H1:240][CX4H1:250]([CX4H2:260])[OX2:200][CX4H1:210]([OX2H1:211])[CX4H1:220][NX3H2:221]",
        "N-4" -> "[OX2H1:241][CX4H1:240][CX4H1:250]([CX4H2:260])[OX2:200][CX4H1:210]([OX2H1:211])[CX4H1:220]([NX3H2:221])[CX4H1:230][OX2:231][CX4H1:232][CX3:233][OX2H1:234]",
        "N-6" -> "[OX2H1:261][CX4H2:260][CX4H1:250][OX2:200][CX4H1:210]([OX2H1:211])[CX4H1:220]([NX3H2:221])[CX4H1:230]([OX2:231][CX4H1:232][CX3:233][OX2H1:234])[CX4H1:240]"
    |>,
    "Furanose-Leaning Ketohexopyranose" -> <|
        "N-3" -> "[OX2H1:231][CX4H1:230][CX4H1:240][CX4H1:250][CX4H2:260][OX2:200][CX4:220]([OX2H1:221])([CX4H2:210])",
        "N-4" -> "[OX2H1:241][CX4H1:240][CX4H1:250][CX4H2:260][OX2:200][CX4:220]([OX2H1:221])([CX4H2:210])[CX4H1:230]",
        "N-5" -> "[OX2H1:251][CX4H1:250][CX4H2:260][OX2:200][CX4:220]([OX2H1:221])([CX4H2:210])[CX4H1:230][CX4H1:240]"
    |>

    (* furanose patterns get added right here when ready *)
|>;

makeGlycosidicLinkageSMARTSfromAcceptor[acceptor_String] := Module[
    {nucleophile, backbone, nucleophileWithoutH, linkageSMARTS},

    (* The first atom expression in our acceptor SMARTS is always the nucleophile; here we just isolate it *)
    nucleophile = First@StringCases[acceptor, "[" ~~ Except["["] .. ~~ ":" ~~ Except["["] .. ~~ "]"];

    (* The rest of the acceptor, without nucleophile, gets copy-pasted into the product string, so we isolate it *)
    backbone = StringDelete[acceptor, nucleophile];

    (* Here the nucleophile gets dehydrogenated, or effectively deprotonated. So far this only does OH->O and NH2->NH1. *)
    nucleophileWithoutH = StringReplace[nucleophile, {"H1:" -> ":", "H2:" -> "H1:"}];

    linkageSMARTS = StringJoin[
        (* This is the universal donor pattern. If atom 110 has an H, it only works for aldose donors. *)
        "[OX2H1:111][CX4:110][OX2:100].",
        (* on the Reactant side we also have the input acceptor molecule *)
        acceptor,
        (* Then >> is a reaction arrow *)
        ">>",
        (* The Product starts with the dehydrogenated nucleophile... *)
        nucleophileWithoutH,
        (* Attaching the backbone to the nucleophile with a parentheses-delimited branch means we can attach one more thing: *)
        "(", backbone, ")",
        (* ...the donor C-ringO fragment also gets attached to the nucleophile. The OH leaving group follows after the dot. *)
        "[CX4:110][OX2:100].[OX2H1:111]"
    ]
];

Begin["`Private`"];

(* ~~~ Creating the SNFG Symbol <--> Molecule Map ~~~ *) 

(* For EACH residue in monosaccharideData, pull out the bare Pyranose and Furanose structural data,  *)
(* ...which is formatted, for example: Association["PyranoseCodeName" -> aDGlcp, "IsomericSMILES" -> <smiles>, "IsomericSMILESSource" -> <source>]*)
allPyranoseBoxes = Cases[
    Join[
        Flatten@Values[Map[
            (* MonosaccharideData is organized in classes: "Hexose" -> <|"Glucose"-><|info|>,"Mannose"-><|info|>|> *)
            (* this Function operates on a class, which also means a row of the SNFG table... *)
            Function[
                row,
                (* Within the row there are a bunch of monosaccharide boxes; we go into each one and pull out the alpha isomer info *)
                Values[#["Pyranose"]["\[Alpha]"] & /@ row]
            ], 
            monosaccharideData
        ]],
        Flatten@Values[Map[
            Function[
                row,
                Values[#["Pyranose"]["\[Beta]"] & /@ row]
            ], 
            monosaccharideData
        ]]
    ],
    _Association
];
allFuranoseBoxes = Cases[
    Join[
        Flatten@Values[Map[
            Function[
                row,
                Values[#["Furanose"]["\[Alpha]"] & /@ row]
            ], 
            monosaccharideData
        ]],
        Flatten@Values[Map[
            Function[
                row,
                Values[#["Furanose"]["\[Beta]"] & /@ row]
            ], 
            monosaccharideData
        ]]
    ],
    _Association
];

setMolecule[name_String, smiles_String] := ToExpression[$publicContext <> name, InputForm, Function[sym, sym = Molecule[smiles], HoldAll]];

Map[
    setMolecule[#["PyranoseCodeName"], #["IsomericSMILES"]]&,
    allPyranoseBoxes
];
Map[
    setMolecule[#["FuranoseCodeName"], #["IsomericSMILES"]]&,
    allFuranoseBoxes
];

(* This command actually turns the acceptor SMARTS strings into PatternReaction objects to feed to ApplyReaction *)
(* Each acceptor SMARTS is fed to makeGlycosidicLinkageSMARTSfromAcceptor to make a reaction SMARTS of glycosidic linkage, *)
(* then the reaction SMARTS is fed to PatternReaction *)
patternReactions = Map[
    Function[
        acceptorPacket,
        If[
            (* filter out any empty strings... this was needed more during development *)
            MatchQ[#, ""],
            "",
            PatternReaction[makeGlycosidicLinkageSMARTSfromAcceptor[#]]
        ] & /@ acceptorPacket
    ],
    acceptorSMARTSforSNFG
];

(* ~~~ Functions for Display of Data ~~~ *)

(* Fx monosaccharideNames: Print a table of pyranose and furanose codes for each residue in the dataset *)
monosaccharideNames[] := Module[
    {symbolAssoc, symbolList, output},
    symbolAssoc = Map[
        Function[
            (* Takes in a row of monosaccharideData, which is an Assoc of monosaccharides' info packets, form Assoc["molecule name" -> <|assoc of data|>] *)
            block,
            KeyValueMap[{
                (* turn EACH item into a list: {"molecule name",{"pyranose symbols if present"},{"furanose symbols if present"}}*)
                #1,
                If[
                    MatchQ[#2["Pyranose"], _Association],
                    {#2["Pyranose"]["\[Alpha]"]["PyranoseCodeName"], #2["Pyranose"]["\[Beta]"]["PyranoseCodeName"]},
                    {"No Pyranose"}
                ],
                If[
                    MatchQ[#2["Furanose"], _Association],
                    {#2["Furanose"]["\[Alpha]"]["FuranoseCodeName"], #2["Furanose"]["\[Beta]"]["FuranoseCodeName"]},
                    {"No Furanose"}
                ]
                }&,
                block
            ]
        ],
        monosaccharideData
    ];
  
    symbolList = KeyValueMap[Join[{{#1, "", ""}}, #2] &, symbolAssoc];
  
    output = TableForm[Flatten[symbolList, 1], TableHeadings -> {None, {"Name", "Pyranose Codes", "Furanose Codes"}}]
];

(* Fx monosaccharideNames: Print a table of pyranose and furanose IsomericSMILES for each residue in the dataset *) 
monosaccharideSMILES[] := Module[
    {symbolAssoc, symbolList, output},
    symbolAssoc = Map[
        (* Fx on "block": for each class-row inner-association in monosaccharideData... *)
        Function[
            block,
            KeyValueMap[
            (* For each molecule, list the name, any pyranose codes & SMILES, and any furanose codes & SMILES *)
                {
                    #1,
                    If[
                        MatchQ[#2["Pyranose"], _Association], 
                        {{#2["Pyranose"]["\[Alpha]"]["PyranoseCodeName"], #2["Pyranose"]["\[Alpha]"]["IsomericSMILES"]},
                        {#2["Pyranose"]["\[Beta]"]["PyranoseCodeName"], #2["Pyranose"]["\[Beta]"]["IsomericSMILES"]}},
                        {"No Pyranose"}
                    ],
                    If[
                        MatchQ[#2["Furanose"], _Association],
                        {{#2["Furanose"]["\[Alpha]"]["FuranoseCodeName"], #2["Furanose"]["\[Alpha]"]["IsomericSMILES"]}, 
                        {#2["Furanose"]["\[Beta]"]["FuranoseCodeName"], #2["Furanose"]["\[Beta]"]["IsomericSMILES"]}},
                        {"No Furanose"}
                    ]
                }&,
                block
            ]
        ],
        monosaccharideData
    ];

    (* Turn the class keys into row headers *)
    symbolList = KeyValueMap[Join[{{ToUpperCase[#1], "", ""}}, #2] &, symbolAssoc];
    
    (* Make a table with headers *)
    output = TableForm[Flatten[symbolList, 1], TableHeadings -> {None, {"Name", "Pyranose Codes", "Furanose Codes"}}]
];

(* Fx monosaccharideNames: Print a table of pyranose and furanose MoleculePlots for each residue in the dataset *)
monosaccharideMolecules[] := Module[
    {symbolAssoc, symbolList, output},
    symbolAssoc = Map[
        Function[
            (* For each class-row-inner-association in monosaccharideData... *)
            block,
            KeyValueMap[
                (* For each molecule, list the name, any pyranose molecule plots, and any furanose molecule plots *)
                {
                    #1,
                    If[
                        MatchQ[#2["Pyranose"], _Association], 
                        {MoleculePlot[Molecule[#2["Pyranose"]["\[Alpha]"]["IsomericSMILES"]], PlotLabel -> #2["Pyranose"]["\[Alpha]"]["PyranoseCodeName"]],
                        MoleculePlot[Molecule[#2["Pyranose"]["\[Beta]"]["IsomericSMILES"]], PlotLabel -> #2["Pyranose"]["\[Beta]"]["PyranoseCodeName"]]},
                        {"No Pyranose"}
                    ],
                    If[
                        MatchQ[#2["Furanose"], _Association],
                        {MoleculePlot[Molecule[#2["Furanose"]["\[Alpha]"]["IsomericSMILES"]], PlotLabel -> #2["Furanose"]["\[Alpha]"]["FuranoseCodeName"]],
                        MoleculePlot[Molecule[#2["Furanose"]["\[Beta]"]["IsomericSMILES"]], PlotLabel -> #2["Furanose"]["\[Beta]"]["FuranoseCodeName"]]},
                        {"No Furanose"}
                    ]
                }&,
                block
            ]
        ],
        monosaccharideData
    ];

    (* Turn the class keys into row headers *)
    symbolList = KeyValueMap[Join[{{ToUpperCase[#1], "", ""}}, #2] &, symbolAssoc];

    (* Make a table with headers *)
    output = TableForm[Flatten[symbolList, 1], TableHeadings -> {None, {"Name", "Pyranose Molecules", "Furanose Molecules"}}, TableSpacing -> {5, 1}]
];

(* Fx monosaccharideClasses: To quickly know which classes of monosaccharides we have, which right now are the rows of SNFG, here's a helpful command... *)
monosaccharideClasses[] := Keys[monosaccharideData];

(* Private Fx monosaccharideDisplayRow: to display a Dataset with some of the info from a residue type ROW of monosaccharideData, with some graphics rendered *)
(* TODO: needs more comments! *)
monosaccharideDisplayData[key_String] := Map[
    Function[
        monomer,
        <|
            "Name" -> monomer["CodeName"],
            "SNFG Molecule" -> MoleculePlot[Molecule[monomer["SmilesFromSNFG"]]],
            "Pyranose" ->  If[
                MatchQ[monomer["Pyranose"], _Association],
                <|
                    "SymbolDescription" -> StringDrop[monomer["Pyranose"]["\[Alpha]"]["PyranoseCodeName"], 1] <> ": " <> monomer["Pyranose"]["SymbolDescription"], 
                    "Symbol" -> Graphics[monomer["Pyranose"]["SymbolCode"]], 
                    "\[Alpha]" -> <|
                        "IsomericSMILES" -> monomer["Pyranose"]["\[Alpha]"]["IsomericSMILES"], 
                        "Plot" -> MoleculePlot[Molecule[monomer["Pyranose"]["\[Alpha]"]["IsomericSMILES"]]]
                    |>,
                    "\[Beta]" -> <|
                        "IsomericSMILES" -> monomer["Pyranose"]["\[Beta]"]["IsomericSMILES"], 
                        "Plot" -> MoleculePlot[Molecule[monomer["Pyranose"]["\[Beta]"]["IsomericSMILES"]]]
                    |>
                |>,
                "No Pyranose"
            ],
            "Furanose" -> If[
                MatchQ[monomer["Furanose"], _Association],
                <|
                    "SymbolDescription" -> StringDrop[monomer["Furanose"]["\[Alpha]"]["FuranoseCodeName"], 1] <> ": " <> monomer["Furanose"]["SymbolDescription"], 
                    "Symbol" -> Graphics[monomer["Furanose"]["SymbolCode"]], 
                    "\[Alpha]" -> <|
                        "IsomericSMILES" -> monomer["Furanose"]["\[Alpha]"]["IsomericSMILES"], 
                        "Plot" -> MoleculePlot[Molecule[monomer["Furanose"]["\[Alpha]"]["IsomericSMILES"]]]
                    |>,
                    "\[Beta]" -> <|
                        "IsomericSMILES" -> monomer["Furanose"]["\[Beta]"]["IsomericSMILES"], 
                        "Plot" -> MoleculePlot[Molecule[monomer["Furanose"]["\[Beta]"]["IsomericSMILES"]]]
                    |>
                |>,
                "No Furanose"
            ]
        |>
    ],
    monosaccharideData[key]
];
(* The function above needs to be able to loop, essentially... *)
SetAttributes[monosaccharideDisplayData, Listable];

(* User fx to use Dataset to show a nice table of the data above... Display Data must be formatted correctly for this to work. *)
monosaccharideDisplayClass[row_String] := Dataset@monosaccharideDisplayData[row];

monosaccharideDisplayAll[] := Dataset[monosaccharideDisplayData /@ {Keys[monosaccharideData]}];

(* The file "glycanData/Tests/glycanDataTestData.m" contains giant Associations of SMILES strings of disaccharides and methylated monosaccharides. *)
(* Those objects are used for testing/validation of my SMARTS patterns and reaction code, eg testing that linkages are at the right carbon. *)
If[
    TrueQ[Global`$glycanDataDev],
    Get[FileNameJoin[{DirectoryName[$InputFileName], "Tests", "glycanDataTestData.m"}]]
];

(* Exit Private *)
End[]

(* Help Message *)
glycanDataHelp[] := Panel[
    Pane[
        Column[
            {
                Style["The glycanData Package:", White, Bold, 18],
                Style["Thank you for installing glycanData, the SNFG glycan data repository."],
                Spacer[3],
                Row[{
                    Style["monosaccharideNames[]", "Input", White], 
                    Style["  prints a table of the monosaccharide Symbols this package sets to Molecule[] objects, in columns for Pyranose and Furanose.", White]
                }],
                Row[{
                    Style["For example, calling aDGlcp yields a Molecule[] of alpha-D-glucopyranose.", White]
                }], 
                Row[{
                    Style["monosaccharideSMILES[]", "Input", White], 
                    " and ", 
                    Style["monosaccharideMolecules[]", "Input", White], 
                    "  print analogous tables of the curated isomeric SMILES strings and of MoleculePlots."
                }],
                Row[{
                    Style["monosaccharideClasses[]", "Input", White], 
                    Style["  prints a list of classes or types of monosaccharides in this dataset, currently = rows of SNFG.", White]}],
                Row[{
                    Style["monosaccharideDisplayClass[class]", "Input", White], 
                    Style["  displays a formal Dataset panel of the graphic symbols, SMILES and molecular structures of monosaccharides in that class.", White]
                }],
                Row[{
                    Style["monosaccharideDisplayAll[]", "Input", White], 
                    Style["  shows the monosaccharideDisplayClass information for all residues in the dataset.", White]
                }]
            },
            Spacings -> 1, 
            Alignment -> Left
        ],
        ImageSize -> 700
    ],
    Background -> GrayLevel[0.3],
    FrameMargins -> 10
];

(* Exit glycanData` *)
EndPackage[];

If[
    $Notebooks,
    Text["Package glycanData.m loaded. Run glycanDataHelp[] for an overview of functionality."]
]

