import { NextResponse } from "next/server";
import { ReservacionService } from "@/services/ReservacionService";

export async function GET(_: Request, { params }: { params: Promise<{ id: string }> }) {
  try {
    const { id } = await params;
    const data = await ReservacionService.obtenerPorId(Number(id));
    if (!data) {
      return NextResponse.json({ success: false, message: "Reservación no encontrada" }, { status: 404 });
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
    const data = await ReservacionService.actualizar(Number(id), body);
    if (!data) {
      return NextResponse.json({ success: false, message: "Reservación no encontrada" }, { status: 404 });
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
    const eliminado = await ReservacionService.eliminar(Number(id));
    if (!eliminado) {
      return NextResponse.json({ success: false, message: "Reservación no encontrada" }, { status: 404 });
    }
    return NextResponse.json({ success: true, message: "Reservación eliminada correctamente" });
  } catch (error) {
    return NextResponse.json(
      { success: false, message: error instanceof Error ? error.message : "Error al eliminar" },
      { status: 500 }
    );
  }
}