// =====================================================================
//  1.7.10 pack: cross-mod ZenScript integration ideas
//  MineTweaker 3.5.0 + ModTweaker 2 (0.15.0)
//
//  These are SUGGESTIONS. Before enabling a block:
//   * Confirm every item ID in-game with  /mt hand  (held item) and
//     /mt names  /mt liquids  /mt oredict. IDs marked  // CHECK  are
//     the ones I'm least sure of (meta values drift between builds).
//   * Handler names are the classic ModTweaker2 ones (mods.botania.*,
//     mods.thaumcraft.*, mods.forestry.*, mods.thermalexpansion.*,
//     mods.tconstruct.*, mods.railcraft.*, mods.appeng.*) plus native
//     handlers (mods.bloodmagic.*, mods.avaritia.*, mods.evilcraft.*).
//     Run  /mt reload  and read minetweaker.log; an unknown handler
//     just logs an error, it won't crash.
//   * Mekanism CE 9.10: ModTweaker's mods.mekanism.* was written for
//     Mekanism 7/8. Test one line first before relying on it.
//   * Witchery, Draconic Evolution, Ender IO 2.x, Galacticraft and
//     Twilight Forest have no MT handlers, so they appear here only as
//     ingredients/outputs of OTHER mods' machines or crafting grids.
//  Split into separate files (scripts/magic.zs, tech.zs ...) if you like;
//  MT loads every .zs in /scripts.
// =====================================================================

import minetweaker.item.IItemStack;

// ---------------------------------------------------------------------
// 1. ORE / METAL UNIFICATION  (TE, Mekanism, IC2, Forestry, Railcraft,
//    Metallurgy, BuildCraft all add copper/tin/bronze/etc.)
//    Goal: one "canonical" ingot per metal = Thermal Foundation.
// ---------------------------------------------------------------------
// Make every bronze/copper/tin crafting recipe output the TF ingot.
// Pattern: remove duplicates' crafting outputs, hide them in NEI.
val tfCopper = <ThermalFoundation:material:64>;   // CHECK
val tfTin    = <ThermalFoundation:material:65>;   // CHECK
val tfBronze = <ThermalFoundation:material:73>;   // CHECK
// Example for Forestry bronze (repeat for Mekanism/IC2/Metallurgy):
recipes.remove(<Forestry:ingotBronze>);
recipes.addShapeless(tfBronze * 4, [<ore:ingotCopper>, <ore:ingotCopper>, <ore:ingotCopper>, <ore:ingotTin>]);
// mods.nei.NEI.hide(<Forestry:ingotBronze>);   // if NEI handler present
// Furnace: smelt every copper/tin ore to the TF ingot.
furnace.remove(<*>, <ore:oreCopper>);
furnace.addRecipe(tfCopper, <ore:oreCopper>);
furnace.remove(<*>, <ore:oreTin>);
furnace.addRecipe(tfTin, <ore:oreTin>);

// Metallurgy 4 metals -> TE machines (Metallurgy only handles its own
// crusher). Dusts already ore-dicted by Metallurgy, so this is cheap:
mods.thermalexpansion.Pulverizer.addRecipe(2400, <ore:oreAdamantine>.firstItem, <ore:dustAdamantine>.firstItem * 2);   // CHECK oredict names
mods.thermalexpansion.Pulverizer.addRecipe(2400, <ore:oreMithril>.firstItem,    <ore:dustMithril>.firstItem * 2);
// Metallurgy alloys in the TE Induction Smelter:
mods.thermalexpansion.Smelter.addRecipe(4000, <ore:ingotCopper>.firstItem, <ore:ingotZinc>.firstItem, <ore:ingotBrass>.firstItem * 2);

// ---------------------------------------------------------------------
// 2. MAGIC WEB  (Thaumcraft <-> Botania <-> Blood Magic <-> Witchery
//                <-> EvilCraft <-> Forbidden Magic)
// ---------------------------------------------------------------------
// 2a. Botania Mana Pool turns Thaumcraft shards into each other
//     (alchemy catalyst) so mana users can source specific aspects.
mods.botania.ManaInfusion.addAlchemy(<Thaumcraft:ItemShard:1>, <Thaumcraft:ItemShard:0>, 2500); // air -> fire
mods.botania.ManaInfusion.addAlchemy(<Thaumcraft:ItemShard:3>, <Thaumcraft:ItemShard:2>, 2500); // water -> earth
// Quicksilver from cinnabar via mana (alt to TC smelting):
mods.botania.ManaInfusion.addInfusion(<Thaumcraft:ItemResource:3>, <ore:oreCinnabar>.firstItem, 5000);

// 2b. Pure Daisy converts Thaumcraft greatwood log -> Botania dreamwood,
//     tying elven progression to having found a TC greatwood.
mods.botania.PureDaisy.addRecipe(<Thaumcraft:blockMagicalLog:0>, <Botania:dreamwood>);

// 2c. Runic Altar: Witchery's attuned stone + mana pearl -> Botania
//     rune of Mana. Gives Witchery players a Botania on-ramp.
mods.botania.RuneAltar.addRecipe(<Botania:rune:8>,
    [<witchery:ingredient:2>, <Botania:manaResource:1>, <ore:ingotManasteel>, <ore:ingotManasteel>], 8000); // CHECK attuned stone meta

// 2d. Blood Magic altar uses livingrock for the reinforced slate
//     (keep the stone one too, this is an *alternate*, cheaper path).
mods.bloodmagic.Altar.addRecipe(<AWWayofTime:reinforcedSlate>, <Botania:livingrock>, 2, 1500, 5, 5);
// Apprentice orb also accepts EvilCraft's Dark Gem block as a catalyst:
mods.bloodmagic.Altar.addRecipe(<AWWayofTime:apprenticeBloodOrb>, <EvilCraft:darkBlock>, 2, 5000, 5, 5); // CHECK id

// 2e. Blood fluids interchange: EvilCraft blood <-> Blood Magic LP.
//     Use TE Transposer as the "converter" (fill a bucket):
mods.thermalexpansion.Transposer.addFillRecipe(4000, <EvilCraft:darkGem>, <AWWayofTime:weakBloodShard>, <liquid:lifeessence> * 1000); // CHECK

// 2f. Thaumcraft infusion of Witchery items (no Witchery handler needed):
//     Witchery's Kobolderite / Witch's Hat / Brews as infusion centre.
mods.thaumcraft.Infusion.addRecipe("INFUSION",
    <witchery:witchhat>,
    [<Thaumcraft:ItemResource:7>, <ore:ingotThaumium>, <witchery:ingredient:27>, <ore:ingotThaumium>], // CHECK meta
    "praecantatio 32, alienis 16, cognitio 16",
    <Thaumcraft:ItemHelmetCultistRobe>, 4);   // swap for a custom output you like

// 2g. Give aspects to items that have none / bad ones.
//     (TC4 Tweak shows missing aspects in tooltips: hunt those.)
mods.thaumcraft.Aspects.add(<witchery:mandrakeroot>, "herba 2, spiritus 1, venenum 1");
mods.thaumcraft.Aspects.add(<witchery:ingredient:21>, "tenebrae 2, exanimis 1"); // CHECK (bat wool?)
mods.thaumcraft.Aspects.add(<Botania:manaResource:0>, "metallum 3, potentia 2, praecantatio 2");
mods.thaumcraft.Aspects.add(<TwilightForest:item.fieryIngot>, "ignis 4, metallum 3, praecantatio 1");
mods.thaumcraft.Aspects.add(<TwilightForest:item.knightMetal>, "metallum 4, tutamen 2");
mods.thaumcraft.Aspects.add(<EvilCraft:darkGem>, "tenebrae 3, vitreus 2, exanimis 1");
mods.thaumcraft.Aspects.add(<HardcoreEnderExpansion:end_powder>, "alienis 2, perditio 1");

// 2h. Arcane workbench recipe for Witchery's Altar using TC wood
//     (Witchery altar needs nothing magic today; this makes it feel arcane).
//     Only do this if you want Thaumcraft to be the gateway mod.
// recipes.remove(<witchery:altar>);
// mods.thaumcraft.Arcane.addShaped("ASPECTS", <witchery:altar>, "ordo 10, terra 10",
//     [[<Thaumcraft:ItemResource:4>, <minecraft:wool>, <Thaumcraft:ItemResource:4>],
//      [<ore:stone>, <Thaumcraft:blockWoodenDevice:6>, <ore:stone>],
//      [<ore:stone>, <ore:stone>, <ore:stone>]]);

// ---------------------------------------------------------------------
// 3. TECH <-> MAGIC BRIDGES
// ---------------------------------------------------------------------
// 3a. TE Fluid Transposer: fill Botania livingrock with liquid mana?
//     No mana fluid; instead pyrotheum-infused livingrock -> blaze-
//     flavoured Botania material:
mods.thermalexpansion.Transposer.addFillRecipe(6000, <Botania:manaResource:23>, <Botania:manaResource:1>, <liquid:pyrotheum> * 250); // CHECK
// 3b. Induction Smelter makes Thaumium (iron + salis mundus) at a worse
//     rate than the crucible: automation option for tech players.
mods.thermalexpansion.Smelter.addRecipe(8000, <minecraft:iron_ingot>, <Thaumcraft:ItemResource:14>, <Thaumcraft:ItemResource:2>);
// 3c. Tinkers smeltery melts Thaumium, Manasteel, Knightmetal, Fiery
//     metal so you can cast tool parts (needs fluids registered; use
//     existing ones from Avaritiaddons/ExtraTiC: /mt liquids to check).
mods.tconstruct.Smeltery.addMelting(<ore:ingotThaumium>,  <liquid:thaumium> * 144,  700, <Thaumcraft:blockCosmeticSolid:4>); // ExtraTiC fluid, CHECK
mods.tconstruct.Smeltery.addMelting(<ore:ingotManasteel>, <liquid:manasteel> * 144, 650, <Botania:storage:0>);
// 3d. AE2 inscriber press duplication using Draconic's draconium:
//     an end-game shortcut for presses lost in meteorites.
mods.appeng.Inscriber.addRecipe([<DraconicEvolution:draconiumIngot>], <appliedenergistics2:item.ItemMultiMaterial:13>, null,
    <appliedenergistics2:item.ItemMultiMaterial:13>, "Inscribe"); // CHECK press metas 13-15,19
// 3e. Railcraft Rock Crusher for Witchery/BOP/Natura ores and Nether Ores
//     so crusher players get double ores from everything.
mods.railcraft.RockCrusher.addRecipe(<ore:oreAmber>.firstItem, true, false,
    [<Thaumcraft:ItemResource:6> * 2, <ore:dustStone>.firstItem], [1.0, 0.3]); // TC amber ore
// 3f. MFR laser drill gets the modded ores your world gen spawns
//     (Metallurgy, Nether Ores, TC cinnabar/amber) with low weights.
mods.mfr.MiningLaser.addOre(<ore:oreCinnabar>.firstItem.weight(40));
mods.mfr.MiningLaser.addOre(<ore:oreAmber>.firstItem.weight(40));

// ---------------------------------------------------------------------
// 4. FOOD / FARMING  (Pam's HarvestCraft, Forestry, TE, Spice of Life,
//    Nutrition, Natura, BoP, Witchery plants)
// ---------------------------------------------------------------------
// 4a. Forestry Squeezer: Pam's fruits -> fruit juice; Pam's seeds ->
//     seed oil. (Pam's 1.7.10i only covers some; fill the gaps.)
for fruit in [<ore:cropCranberry>, <ore:cropGrape>, <ore:cropPineapple>, <ore:cropKiwi>] {
    mods.forestry.Squeezer.addRecipe(<liquid:juice> * 150, [fruit.firstItem], 8);   // CHECK arg order
}
// 4b. TE Phytogenic Insolator grows Witchery plants and BoP/Natura
//     crops (gives automation to Witchery's herb farming).
mods.thermalexpansion.Insolator.addRecipe(7200, <witchery:seedsbelladonna>, <ThermalFoundation:material:516>,
    <witchery:ingredient:156> * 2, <witchery:seedsbelladonna>, 100); // CHECK ids; 516 = rich phyto-gro
// 4c. Pam's + Spice of Life: if you add food recipes, use Pam's tool
//     ore names (<ore:toolPot>, <ore:toolSkillet>) so they show up as
//     new "foods" for Spice of Life variety.
// 4d. Grass drops Pam's seeds less often (Pam's floods grass drops):
// vanilla.seeds.removeSeed(<harvestcraft:...seedItem>);

// ---------------------------------------------------------------------
// 5. PROGRESSION GATES  (exploration -> crafting)
//    Uses bosses/structures that your YUNG ports & Twilight make fun.
// ---------------------------------------------------------------------
// 5a. Draconic core needs a Twilight Forest knightmetal + fiery ingot
//     (means beating the Knight Phantoms and the Hydra/Fiery swamp).
recipes.remove(<DraconicEvolution:draconicCore>);
recipes.addShaped(<DraconicEvolution:draconicCore>, [
    [<ore:ingotDraconium>, <TwilightForest:item.fieryIngot>, <ore:ingotDraconium>],
    [<TwilightForest:item.knightMetal>, <ore:gemDiamond>, <TwilightForest:item.knightMetal>],
    [<ore:ingotDraconium>, <TwilightForest:item.fieryIngot>, <ore:ingotDraconium>]]);
// 5b. Avaritia Extreme Crafting Table requires boss trophies.
recipes.remove(<Avaritia:Dire_Crafting>);
recipes.addShaped(<Avaritia:Dire_Crafting>, [
    [<TwilightForest:item.trophy:0>, <Avaritia:Resource:1>, <TwilightForest:item.trophy:1>],   // CHECK trophy metas
    [<Avaritia:Resource:1>, <Avaritia:Double_Craft>, <Avaritia:Resource:1>],
    [<TwilightForest:item.trophy:2>, <Avaritia:Resource:1>, <TwilightForest:item.trophy:3>]]);
// 5c. Avaritia compressor: singularities for modded metals so the
//     Infinity Catalyst needs the whole pack (osmium, thaumium,
//     manasteel, draconium, knightmetal, enderium ...).
//     Avaritia 2.x native: mods.avaritia.Compressor.add(output, amount, input)
// mods.avaritia.Compressor.add(<Avaritia:Singularity:0>, 400, <ore:blockThaumium>.firstItem);   // needs a free singularity item; Avaritiaddons may provide extra slots
// 5d. Blood Magic master orb requires an HEE dragon essence + Witchery
//     "Infernal Blood" (two late-game magic mods gating each other).
mods.bloodmagic.Altar.addRecipe(<AWWayofTime:masterBloodOrb>, <HardcoreEnderExpansion:essence:0>, 4, 40000, 30, 50); // CHECK
// 5e. Time in a Bottle needs a Witchery Clay-jar "Spirit of Otherwhere"
//     + Thaumcraft primal charm (it is extremely strong, gate it).
recipes.remove(<TimeInABottle:timeinabottle>);  // CHECK modid for GTNH edition
recipes.addShaped(<TimeInABottle:timeinabottle>, [
    [<ore:gemDiamond>, <minecraft:clock>, <ore:gemDiamond>],
    [<Thaumcraft:ItemResource:15>, <minecraft:glass_bottle>, <Thaumcraft:ItemResource:15>],
    [<ore:ingotGold>, <witchery:ingredient:59>, <ore:ingotGold>]]);  // CHECK meta

// ---------------------------------------------------------------------
// 6. LOOT  (Lootr + YUNG structure ports + Roguelike/Runic Dungeons)
//    vanilla.loot affects ChestGenHooks categories. TooMuchLoot may
//    override these: if so, configure it there instead.
// ---------------------------------------------------------------------
vanilla.loot.addChestLoot("dungeonChest",   <Thaumcraft:ItemResource:9>.weight(8), 1, 3);   // knowledge fragments
vanilla.loot.addChestLoot("mineshaftCorridor", <ore:ingotOsmium>.firstItem.weight(10), 2, 6);
// vanilla.loot.addChestLoot("strongholdLibrary", <witchery:INGREDIENT_HERE>.weight(5), 1, 1);  // pick a Witchery tome/page
vanilla.loot.addChestLoot("netherFortress", <ore:dustPyrotheum>.firstItem.weight(6), 2, 4);
vanilla.loot.addChestLoot("pyramidJungleChest", <Botania:manaResource:8>.weight(5), 1, 2);  // pixie dust
