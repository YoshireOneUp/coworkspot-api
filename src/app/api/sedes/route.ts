import { NextResponse } from "next/server";
import { SedeService } from "@/services/SedeService";

export async function GET() {
  try {
    const data = await SedeService.listar();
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
    if (!body.idDireccion || !body.nombre) {
      return NextResponse.json(
        { success: false, message: "idDireccion y nombre son obligatorios" },
        { status: 400 }
      );
    }
    const data = await SedeService.crear(body);
    return NextResponse.json({ success: true, data }, { status: 201 });
  } catch (error) {
    return NextResponse.json(
      { success: false, message: error instanceof Error ? error.message : "Error al crear" },
      { status: 500 }
    );
  }
}