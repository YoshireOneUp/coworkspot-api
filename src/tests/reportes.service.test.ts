import { describe, it, expect, vi, beforeEach } from "vitest";
import { ReporteService } from "@/services/ReporteService";
import * as dbModule from "@/lib/database";

vi.mock("@/lib/database", () => ({
  connectDB: vi.fn(),
}));

function mockQueryBuilder(result: unknown, shouldFail = false) {
  const qb = {
    innerJoinAndSelect: vi.fn().mockReturnThis(),
    orderBy: vi.fn().mockReturnThis(),
    getMany: shouldFail
      ? vi.fn().mockRejectedValue(new Error("ORA-12170: TNS:Connect timeout occurred"))
      : vi.fn().mockResolvedValue(result),
  };

  vi.mocked(dbModule.connectDB).mockResolvedValue({
    getRepository: vi.fn().mockReturnValue({
      createQueryBuilder: vi.fn().mockReturnValue(qb),
    }),
  } as never);
}

describe("ReporteService - Consultas INNER JOIN", () => {
  beforeEach(() => {
    vi.clearAllMocks();
  });

  // 1. Reservaciones detalladas
  it("obtenerReservacionesDetalladas: retorna DTO mapeado en caso de éxito", async () => {
    mockQueryBuilder([
      {
        idReservacion: 1,
        fechaHoraInicio: new Date("2026-10-01T09:00:00Z"),
        duracionHoras: 4,
        usuario: { nombre: "Ana", apellidoPaterno: "Lopez" },
        espacio: { nombre: "Escritorio A1", sede: { nombre: "CoWork Centro" } },
        estadoReservacion: { nombre: "CERRADA" },
      },
    ]);

    const res = await ReporteService.obtenerReservacionesDetalladas();
    expect(res).toHaveLength(1);
    expect(res[0]).toEqual({
      id: 1,
      fechaInicio: new Date("2026-10-01T09:00:00Z"),
      duracionHoras: 4,
      miembro: "Ana Lopez",
      espacio: "Escritorio A1",
      sede: "CoWork Centro",
      etapa: "CERRADA",
    });
  });

  it("obtenerReservacionesDetalladas: propaga error cuando falla la BD", async () => {
    mockQueryBuilder(null, true);
    await expect(ReporteService.obtenerReservacionesDetalladas()).rejects.toThrow("ORA-12170");
  });

  // 2. Espacios con Sede y Tipo
  it("obtenerEspaciosConSedeYTipo: retorna espacios con sede y capacidad", async () => {
    mockQueryBuilder([
      {
        idEspacio: 4,
        nombre: "Sala Aurora",
        ubicacion: "Piso 2",
        estado: "DISPONIBLE",
        sede: { nombre: "CoWork Centro" },
        tipoEspacio: { nombre: "Sala de juntas", capacidad: 10 },
      },
    ]);

    const res = await ReporteService.obtenerEspaciosConSedeYTipo();
    expect(res[0].sede).toBe("CoWork Centro");
    expect(res[0].capacidad).toBe(10);
  });

  it("obtenerEspaciosConSedeYTipo: propaga error cuando falla la BD", async () => {
    mockQueryBuilder(null, true);
    await expect(ReporteService.obtenerEspaciosConSedeYTipo()).rejects.toThrow("ORA-12170");
  });

  // 3. Usuarios con Rol
  it("obtenerUsuariosConRol: retorna usuarios mapeados sin campos internos", async () => {
    mockQueryBuilder([
      {
        idUsuario: 1,
        nombre: "Ana",
        apellidoPaterno: "Lopez",
        apellidoMaterno: "Garcia",
        correo: "ana.lopez@mail.com",
        telefono: "4421000001",
        estado: "ACTIVO",
        tipoUsuario: { nombre: "MIEMBRO" },
      },
    ]);

    const res = await ReporteService.obtenerUsuariosConRol();
    expect(res[0].nombreCompleto).toBe("Ana Lopez Garcia");
    expect(res[0].rol).toBe("MIEMBRO");
  });

  it("obtenerUsuariosConRol: propaga error cuando falla la BD", async () => {
    mockQueryBuilder(null, true);
    await expect(ReporteService.obtenerUsuariosConRol()).rejects.toThrow("ORA-12170");
  });

  // 4. Sedes con Dirección
  it("obtenerSedesConDireccion: retorna sedes con dirección formateada", async () => {
    mockQueryBuilder([
      {
        idSede: 1,
        nombre: "CoWork Centro",
        telefono: "4422000001",
        estado: "ACTIVA",
        direccion: {
          tipoVialidad: "AVENIDA",
          calle: "Corregidora",
          numeroExterior: "100",
          colonia: "Centro",
          municipio: "Queretaro",
        },
      },
    ]);

    const res = await ReporteService.obtenerSedesConDireccion();
    expect(res[0].ubicacion).toContain("Corregidora #100");
  });

  it("obtenerSedesConDireccion: propaga error cuando falla la BD", async () => {
    mockQueryBuilder(null, true);
    await expect(ReporteService.obtenerSedesConDireccion()).rejects.toThrow("ORA-12170");
  });

  // 5. Suscripciones activas
  it("obtenerSuscripcionesActivas: retorna miembro y plan de membresía", async () => {
    mockQueryBuilder([
      {
        idSuscripcion: 1,
        fechaInicio: new Date("2026-09-15"),
        fechaFin: new Date("2026-10-15"),
        usuario: { nombre: "Ana", apellidoPaterno: "Lopez" },
        membresia: { nombre: "Profesional", costo: 1800 },
      },
    ]);

    const res = await ReporteService.obtenerSuscripcionesActivas();
    expect(res[0].plan).toBe("Profesional");
    expect(res[0].costoPagado).toBe(1800);
  });

  it("obtenerSuscripcionesActivas: propaga error cuando falla la BD", async () => {
    mockQueryBuilder(null, true);
    await expect(ReporteService.obtenerSuscripcionesActivas()).rejects.toThrow("ORA-12170");
  });
});