import { NextResponse } from "next/server";
import { UsuarioService } from "@/services/UsuarioService";

export async function GET(_: Request, { params }: { params: Promise<{ id: string }> }) {
  try {
    const { id } = await params;
    const data = await UsuarioService.obtenerPorId(Number(id));
    if (!data) {
      return NextResponse.json({ success: false, message: "Usuario no encontrado" }, { status: 404 });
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
    const data = await UsuarioService.actualizar(Number(id), body);
    if (!data) {
      return NextResponse.json({ success: false, message: "Usuario no encontrado" }, { status: 404 });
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
    const eliminado = await UsuarioService.eliminar(Number(id));
    if (!eliminado) {
      return NextResponse.json({ success: false, message: "Usuario no encontrado" }, { status: 404 });
    }
    return NextResponse.json({ success: true, message: "Usuario eliminado correctamente" });
  } catch (error) {
    return NextResponse.json(
      { success: false, message: error instanceof Error ? error.message : "Error al eliminar" },
      { status: 500 }
    );
  }
}