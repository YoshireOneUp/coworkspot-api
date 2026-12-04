import { NextResponse } from "next/server";
import { MembresiaService } from "@/services/MembresiaService";

export async function GET() {
  try {
    const data = await MembresiaService.listar();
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
    if (!body.nombre || body.costo === undefined || !body.duracionDias) {
      return NextResponse.json(
        { success: false, message: "nombre, costo y duracionDias son obligatorios" },
        { status: 400 }
      );
    }
    const data = await MembresiaService.crear(body);
    return NextResponse.json({ success: true, data }, { status: 201 });
  } catch (error) {
    return NextResponse.json(
      { success: false, message: error instanceof Error ? error.message : "Error al crear" },
      { status: 500 }
    );
  }
}