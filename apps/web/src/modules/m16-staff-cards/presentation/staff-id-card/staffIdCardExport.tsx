// Printing and saving the Staff ID card. The same SVG as the screen is used
// for every output, so what is printed matches the preview. Print card: one
// page per side at the exact card size (54 by 86 mm). Print on A4: both sides
// side by side with cut marks. Save: each side as a PNG, drawn at 1080 pixels wide.

import { renderToStaticMarkup } from "react-dom/server";
import { CARD_HEX } from "@/modules/m16-staff-cards/presentation/card-designer/brandColours";
import { CARD_H_MM, CARD_W_MM, StaffIdCardSide, type CardSide } from "./StaffIdCardSide";
import type { StaffIdCardData } from "./staffIdCardData";

/** The fonts the card uses, loaded from the portal's own brand folder for print windows. */
const FONT_CSS = `
  @font-face{font-family:"Lato";src:url("/brand/fonts/Lato-Regular.ttf")}
  @font-face{font-family:"Lato";font-weight:700;src:url("/brand/fonts/Lato-Bold.ttf")}
  @font-face{font-family:"Cinzel";src:url("/brand/fonts/Cinzel-Variable.ttf")}
  :root{--font-brand:"Cinzel",serif;--font-body:"Lato",sans-serif}`;

/** One side as SVG markup at a given CSS [width]. */
function markup(side: CardSide, data: StaffIdCardData, width: string): string {
  return renderToStaticMarkup(<StaffIdCardSide side={side} data={data} width={width} />);
}

/** Opens a print window with [html] and prints it once the fonts and images are in. */
function printHtml(title: string, pageCss: string, body: string) {
  // Step 1: write the page with its own page size, so the printer uses the card size.
  const win = window.open("", "_blank", "width=700,height=900");
  if (!win) return false;
  win.document.write(`<!doctype html><html><head><title>${title}</title><style>${FONT_CSS}
    ${pageCss}
    body{margin:0}
  </style></head><body>${body}</body></html>`);
  win.document.close();
  // Step 2: print when the page has finished loading its images.
  win.onload = () => win.print();
  return true;
}

/** Prints the two sides at real card size, one per page (a card printer set to actual size). */
export function printCard(data: StaffIdCardData): boolean {
  const body = `<div style="page-break-after:always">${markup("front", data, `${CARD_W_MM}mm`)}</div><div>${markup("back", data, `${CARD_W_MM}mm`)}</div>`;
  return printHtml(`Staff ID ${data.staffNumber}`, `@page{size:${CARD_W_MM}mm ${CARD_H_MM}mm;margin:0} svg{display:block}`, body);
}

/** Prints both sides on one A4 sheet, with corner cut marks around each card. */
export function printA4(data: StaffIdCardData): boolean {
  // Each card cell is the card plus 3 mm of room for its cut marks.
  const cell = (side: CardSide) =>
    `<div class="cell"><i class="tl"></i><i class="tr"></i><i class="bl"></i><i class="br"></i>${markup(side, data, `${CARD_W_MM}mm`)}</div>`;
  const body = `<div class="sheet">${cell("front")}${cell("back")}</div>`;
  const css = `@page{size:A4;margin:0}
    .sheet{display:flex;gap:14mm;padding:20mm 20mm;}
    .cell{position:relative;width:${CARD_W_MM}mm;height:${CARD_H_MM}mm}
    .cell svg{display:block}
    .cell i{position:absolute;width:3mm;height:3mm;border-color:${CARD_HEX.black};border-style:solid;border-width:0}
    .tl{left:-4mm;top:-4mm;border-left-width:.2mm;border-top-width:.2mm;transform:translate(0,0)}
    .tr{right:-4mm;top:-4mm;border-right-width:.2mm;border-top-width:.2mm}
    .bl{left:-4mm;bottom:-4mm;border-left-width:.2mm;border-bottom-width:.2mm}
    .br{right:-4mm;bottom:-4mm;border-right-width:.2mm;border-bottom-width:.2mm}`;
  return printHtml(`Staff ID ${data.staffNumber} A4`, css, body);
}

/** Saves one side as a PNG and starts the download. Throws when the browser blocks the photo (it cannot be drawn to a canvas). */
export async function savePng(data: StaffIdCardData, side: CardSide): Promise<void> {
  // Step 1: the SVG, at 1080 pixels wide, as a picture.
  const width = 1080;
  const height = Math.round((width * CARD_H_MM) / CARD_W_MM);
  const svg = markup(side, data, `${width}px`).replace('width="1080px"', `width="${width}" height="${height}"`);
  const url = URL.createObjectURL(new Blob([svg], { type: "image/svg+xml" }));
  try {
    // Step 2: draw it onto a canvas and read the PNG back.
    const img = new Image();
    img.src = url;
    await img.decode();
    const canvas = document.createElement("canvas");
    canvas.width = width;
    canvas.height = height;
    canvas.getContext("2d")?.drawImage(img, 0, 0, width, height);
    const png = await new Promise<Blob | null>((resolve) => canvas.toBlob(resolve, "image/png"));
    if (!png) throw new Error("The card could not be drawn.");
    // Step 3: download it with the staff number in the file name.
    const link = document.createElement("a");
    link.href = URL.createObjectURL(png);
    link.download = `staff-id-${data.staffNumber}-${side}.png`;
    link.click();
    URL.revokeObjectURL(link.href);
  } finally {
    URL.revokeObjectURL(url);
  }
}
