import { NextResponse } from "next/server";
import { ReporteService } from "@/services/ReporteService";

export async function GET() {
  try {
    const data = await ReporteService.obtenerReservacionesDetalladas();
    return NextResponse.json({ success: true, total: data.length, data });
  } catch (error) {
    return NextResponse.json(
      { success: false, message: error instanceof Error ? error.message : "Error en consulta JOIN" },
      { status: 500 }
    );
  }
}