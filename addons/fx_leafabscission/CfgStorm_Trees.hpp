// Which leaves fall from which plant, and from where. One class per model, named like the file without ".p3d",
// for example t_ficusb1s_f for \A3\Plants_F\Tree\t_FicusB1s_F.p3d. Mods and missions can add classes.
//
// A model without a class works out its own crown from its bounding box: the upper part of the plant, a bit narrower than
// the whole. Its kind comes from the words in its name (kindWords below), otherwise it is "leaves", a bush "bush".
//
// class t_ficusb1s_f {
//     kind = "leaves";             // entry of the effect preset with the cloudlet: "leaves", "needles", "bush" or "none"
//     center[] = {0, 0, 7};        // middle of the crown in model coordinates {x, y, up}, in metres
//     size[] = {3, 3, 2};          // half the width, depth and height of the crown, in metres
// };
//
// The classes for the models of the game come from a config session in game: place every model, draw the box, export.
// Until then every plant uses its bounding box.
class CfgStorm_Trees {
    // How the crown is worked out from the bounding box, in parts of the plant
    crownBottom = 0.595;            // lower edge of the crown, 0 ground, 1 top of the plant
    crownTop = 0.805;
    // A bush gets narrower towards the top and bends in the wind: flatter, so no leaf starts above it
    bushBottom = 0.6;
    bushTop = 0.7;
    crownWidth = 0.35;              // half width of the crown, in parts of the half width of the bounding box

    // Words in the name of a model for its kind, not case-sensitive. The first match counts
    class kindWords {
        needles[] = {"pinus", "picea", "abies", "pine", "fir", "juniperus", "larix", "conifer", "spruce"};
        // there are no palm fronds yet, oak leaves from a palm would look wrong
        none[] = {"palm", "phoenix", "cocos", "cactus", "agave", "dead", "stump"};
    };
};
