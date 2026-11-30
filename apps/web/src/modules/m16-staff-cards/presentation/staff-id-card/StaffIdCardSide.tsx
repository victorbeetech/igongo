// One side of the Staff ID card, drawn as SVG in millimetres (a 54 by 86 mm
// portrait card, CR80 size). The front has the logo, the holder's photo in a
// hexagon, name, role, staff ID, card number, department and the verify QR.
// The back has the large QR, the issue date, emergency contact and the return line.
// Colours come from the design tokens (CARD_HEX) and the brand logo files.

import { CARD_FONT, CARD_HEX, logoUrl } from "@/modules/m16-staff-cards/presentation/card-designer/brandColours";
import { qrPath } from "@/shared/ui/qr/qrPath";
import { RETURN_TO, type StaffIdCardData } from "./staffIdCardData";

/** The card's width and height in millimetres, which is also its SVG viewBox. */
export const CARD_W_MM = 54;
export const CARD_H_MM = 86;

/** Which side to draw. */
export type CardSide = "front" | "back";

/** The top curved band and the bottom band, shared by both sides. */
function Bands() {
  return (
    <>
      {/* Step 1: the red curve across the top, and the deeper red band at the foot. */}
      <path d={`M0 0 H${CARD_W_MM} V26 Q27 36 0 24 Z`} fill={CARD_HEX.red} />
      <path d={`M0 82 Q27 78 ${CARD_W_MM} 84 V${CARD_H_MM} H0 Z`} fill={CARD_HEX["red-dark"]} />
    </>
  );
}

/** A flat-top hexagon of radius [r] around ([cx], [cy]), as an SVG point list. */
function hexPoints(cx: number, cy: number, r: number): string {
  const h = r * 0.866;
  return [
    [cx, cy - r],
    [cx + h, cy - r / 2],
    [cx + h, cy + r / 2],
    [cx, cy + r],
    [cx - h, cy + r / 2],
    [cx - h, cy - r / 2],
  ]
    .map(([x, y]) => `${x},${y}`)
    .join(" ");
}

/** The holder's photo, or their initials when there is no photo yet. */
function Photo({ data }: { data: StaffIdCardData }) {
  const cx = 27;
  const cy = 38;
  const r = 11;
  const initials = data.name
    .split(/\s+/)
    .filter(Boolean)
    .slice(0, 2)
    .map((w) => w[0]?.toUpperCase() ?? "")
    .join("");
  return (
    <>
      <defs>
        <clipPath id="staff-id-hex">
          <polygon points={hexPoints(cx, cy, r - 0.6)} />
        </clipPath>
      </defs>
      <polygon points={hexPoints(cx, cy, r)} fill={CARD_HEX.white} />
      {data.photoUrl ? (
        <image href={data.photoUrl} x={cx - r} y={cy - r} width={r * 2} height={r * 2} preserveAspectRatio="xMidYMid slice" clipPath="url(#staff-id-hex)" />
      ) : (
        <>
          <polygon points={hexPoints(cx, cy, r - 0.6)} fill={CARD_HEX.cream} />
          <text x={cx} y={cy + 1.6} textAnchor="middle" fontSize="6" fontWeight="700" fill={CARD_HEX.black} style={{ fontFamily: CARD_FONT.brand }}>
            {initials}
          </text>
        </>
      )}
      <polygon points={hexPoints(cx, cy, r)} fill="none" stroke={CARD_HEX.red} strokeWidth="0.9" />
    </>
  );
}

/** A QR code drawn at ([x], [y]) with [size] millimetres a side, on a white square. */
function Qr({ text, x, y, size }: { text: string; x: number; y: number; size: number }) {
  const pad = size * 0.06;
  return (
    <>
      <rect x={x} y={y} width={size} height={size} fill={CARD_HEX.white} stroke={CARD_HEX.red} strokeWidth="0.3" />
      <g transform={`translate(${x + pad} ${y + pad})`}>
        <path d={qrPath(text, size - pad * 2)} fill={CARD_HEX.black} />
      </g>
    </>
  );
}

/** A small label above a value, both on the left of the front. */
function Row({ label, value, y }: { label: string; value: string; y: number }) {
  return (
    <>
      <text x={5} y={y} fontSize="1.3" fill={CARD_HEX.black} style={{ fontFamily: CARD_FONT.body }}>
        {label}
      </text>
      <text x={5} y={y + 2.9} fontSize="2.3" fontWeight="700" fill={CARD_HEX.black} style={{ fontFamily: CARD_FONT.body }}>
        {value}
      </text>
    </>
  );
}

/** The front of the card. */
function Front({ data }: { data: StaffIdCardData }) {
  return (
    <>
      <rect width={CARD_W_MM} height={CARD_H_MM} fill={CARD_HEX.white} />
      <Bands />
      <image href={logoUrl("horizontal", "white")} x={8} y={3.5} width={38} height={9} preserveAspectRatio="xMidYMid meet" />
      <Photo data={data} />
      <text x={27} y={56} textAnchor="middle" fontSize="4" fontWeight="700" fill={CARD_HEX.black} style={{ fontFamily: CARD_FONT.brand }}>
        {data.name}
      </text>
      <text x={27} y={59.6} textAnchor="middle" fontSize="2.1" fill={CARD_HEX.black} style={{ fontFamily: CARD_FONT.body }}>
        {data.role}
      </text>
      <Row label="STAFF ID" value={data.staffNumber} y={63} />
      <Row label="CARD NO." value={data.cardNumber} y={70} />
      <Row label="DEPARTMENT" value={data.department} y={77} />
      <Qr text={data.qr} x={34} y={62} size={16} />
      <text x={42} y={80.6} textAnchor="middle" fontSize="1.5" fontWeight="700" fill={CARD_HEX.red} style={{ fontFamily: CARD_FONT.body }}>
        SCAN TO VERIFY
      </text>
    </>
  );
}

/** The back of the card. */
function Back({ data }: { data: StaffIdCardData }) {
  return (
    <>
      <rect width={CARD_W_MM} height={CARD_H_MM} fill={CARD_HEX.white} />
      <Bands />
      <image href={logoUrl("horizontal", "red")} x={8} y={3.5} width={38} height={9} preserveAspectRatio="xMidYMid meet" />
      <Qr text={data.qr} x={12} y={26} size={30} />
      <text x={27} y={60.5} textAnchor="middle" fontSize="2" fontWeight="700" fill={CARD_HEX.red} style={{ fontFamily: CARD_FONT.body }}>
        SCAN TO VERIFY
      </text>
      <text x={27} y={64} textAnchor="middle" fontSize="1.6" fill={CARD_HEX.black} style={{ fontFamily: CARD_FONT.body }}>
        CARD {data.cardNumber} · ISSUED {data.issuedOn.toUpperCase()}
      </text>
      <text x={27} y={67.5} textAnchor="middle" fontSize="1.6" fill={CARD_HEX.black} style={{ fontFamily: CARD_FONT.body }}>
        EMERGENCY: {data.emergencyContact}
      </text>
      <text x={27} y={70.5} textAnchor="middle" fontSize="1.6" fill={CARD_HEX.black} style={{ fontFamily: CARD_FONT.body }}>
        PHONE: {data.phone}
      </text>
      <text x={27} y={75} textAnchor="middle" fontSize="1.7" fontWeight="700" fill={CARD_HEX.red} style={{ fontFamily: CARD_FONT.body }}>
        IF FOUND, PLEASE RETURN TO
      </text>
      <text x={27} y={78.4} textAnchor="middle" fontSize="2.6" fontWeight="700" fill={CARD_HEX.black} style={{ fontFamily: CARD_FONT.brand }}>
        {RETURN_TO}
      </text>
      <text x={27} y={84.6} textAnchor="middle" fontSize="1.2" fill={CARD_HEX.white} style={{ fontFamily: CARD_FONT.body }}>
        This card remains the property of Igongo
      </text>
    </>
  );
}

/** One side as an SVG element. Pass [width] (any CSS length) to size it; it scales from the viewBox. */
export function StaffIdCardSide({ side, data, width = "100%" }: { side: CardSide; data: StaffIdCardData; width?: string }) {
  return (
    <svg xmlns="http://www.w3.org/2000/svg" viewBox={`0 0 ${CARD_W_MM} ${CARD_H_MM}`} width={width} role="img" aria-label={`Staff ID card ${side}`}>
      {side === "front" ? <Front data={data} /> : <Back data={data} />}
    </svg>
  );
}
