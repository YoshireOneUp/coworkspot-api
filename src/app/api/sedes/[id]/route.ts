import { NextResponse } from "next/server";
import { SedeService } from "@/services/SedeService";

export async function GET(_: Request, { params }: { params: Promise<{ id: string }> }) {
  try {
    const { id } = await params;
    const data = await SedeService.obtenerPorId(Number(id));
    if (!data) {
      return NextResponse.json({ success: false, message: "Sede no encontrada" }, { status: 404 });
    }
    return NextResponse.json({ success: true, data });
  } catch (error) {
    return NextResponse.json(
      { success: false, message: error instanceof Error ? error.message : "Error interno" },
      { status: 500 }
    );
  }
}

export async function PUT(request: Request, { params }: { params: Promise<{ id: string }> }) {
  try {
    const { id } = await params;
    const body = await request.json();
    const data = await SedeService.actualizar(Number(id), body);
    if (!data) {
      return NextResponse.json({ success: false, message: "Sede no encontrada" }, { status: 404 });
    }
    return NextResponse.json({ success: true, data });
  } catch (error) {
    return NextResponse.json(
      { success: false, message: error instanceof Error ? error.message : "Error al actualizar" },
      { status: 500 }
    );
  }
}

export async function DELETE(_: Request, { params }: { params: Promise<{ id: string }> }) {
  try {
    const { id } = await params;
    const eliminado = await SedeService.eliminar(Number(id));
    if (!eliminado) {
      return NextResponse.json({ success: false, message: "Sede no encontrada" }, { status: 404 });
    }
    return NextResponse.json({ success: true, message: "Sede eliminada correctamente" });
  } catch (error) {
    return NextResponse.json(
      { success: false, message: error instanceof Error ? error.message : "Error al eliminar" },
      { status: 500 }
    );
  }
}