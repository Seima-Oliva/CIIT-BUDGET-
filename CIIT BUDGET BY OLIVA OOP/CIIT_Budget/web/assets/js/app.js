function fillSampleReceipt() {
    const box = document.getElementById("receiptBox");
    if (box) {
        box.value = "JOLLIBEE KAMUNING QC\n1x C1 Chickenjoy w/ Drink   135.00\n1x Jolly Spaghetti           65.00\nTOTAL AMOUNT DUE          200.00";
    }
}

function fillSampleQr() {
    const box = document.getElementById("qrBox");
    if (box) {
        box.value = "00020101021253036085406145.005802PH5912CIIT CANTEEN6011QUEZON CITY6304ABCD";
    }
}
