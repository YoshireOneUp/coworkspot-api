import { NextResponse } from "next/server";
import { MembresiaService } from "@/services/MembresiaService";

export async function GET() {
  try {
    const membresias = await MembresiaService.listar();

    return NextResponse.json({
      success: true,
      message: "Conexión exitosa a Oracle Autonomous Database mediante TypeORM + Wallet",
      total: membresias.length,
      data: membresias,
    });
  } catch (error) {
    console.error("Error al conectar con Oracle:", error);

    return NextResponse.json(
      {
        success: false,
        message: "No fue posible conectar o consultar las membresías",
        detail: error instanceof Error ? error.message : "Error desconocido",
      },
      { status: 500 }
    );
  }
}