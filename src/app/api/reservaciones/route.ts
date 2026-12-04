import { NextResponse } from "next/server";
import { ReservacionService } from "@/services/ReservacionService";

export async function GET() {
  try {
    const data = await ReservacionService.listar();
    return NextResponse.json({ success: true, total: data.length, data });
  } catch (error) {
    return NextResponse.json(
      { success: false, message: error instanceof Error ? error.message : "Error interno" },
      { status: 500 }
    );
  }
}

export async function POST(request: Request) {
  try {
    const body = await request.json();
    if (!body.idUsuario || !body.idEspacio || !body.fechaHoraInicio || !body.duracionHoras) {
      return NextResponse.json(
        { success: false, message: "idUsuario, idEspacio, fechaHoraInicio y duracionHoras son obligatorios" },
        { status: 400 }
      );
    }
    const data = await ReservacionService.crear(body);
    return NextResponse.json({ success: true, data }, { status: 201 });
  } catch (error) {
    return NextResponse.json(
      { success: false, message: error instanceof Error ? error.message : "Error al crear" },
      { status: 500 }
    );
  }
}