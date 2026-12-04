import { connectDB } from "@/lib/database";
import { Reservacion } from "@/entities/Reservacion.entity";
import { ReservacionMapper } from "@/mappers/cowork.mapper";

export class ReservacionService {
  static async listar() {
    const db = await connectDB();
    const rows = await db
      .getRepository(Reservacion)
      .find({ order: { idReservacion: "ASC" } });
    return rows.map(ReservacionMapper.toDTO);
  }

  static async obtenerPorId(id: number) {
    const db = await connectDB();
    const row = await db
      .getRepository(Reservacion)
      .findOneBy({ idReservacion: id });
    return row ? ReservacionMapper.toDTO(row) : null;
  }

  static async crear(data: Partial<Reservacion>) {
    const db = await connectDB();
    const repo = db.getRepository(Reservacion);
    const nueva = repo.create({
      idUsuario: Number(data.idUsuario),
      idEspacio: Number(data.idEspacio),
      idEstadoReservacion: Number(data.idEstadoReservacion ?? 1),
      fechaHoraInicio: new Date(data.fechaHoraInicio as unknown as string),
      duracionHoras: Number(data.duracionHoras),
    });
    return ReservacionMapper.toDTO(await repo.save(nueva));
  }

  static async actualizar(id: number, data: Partial<Reservacion>) {
    const db = await connectDB();
    const repo = db.getRepository(Reservacion);
    const existente = await repo.findOneBy({ idReservacion: id });
    if (!existente) return null;

    repo.merge(existente, data);
    return ReservacionMapper.toDTO(await repo.save(existente));
  }

  static async eliminar(id: number) {
    const db = await connectDB();

    // Eliminar registros hijos generados por el trigger de historial y accesos
    await db.query(`DELETE FROM HISTORIAL_RESERVACIONES WHERE ID_RESERVACION = :1`, [id]);
    await db.query(`DELETE FROM ACCESOS WHERE ID_RESERVACION = :1`, [id]);

    // Eliminar la reservación
    const res = await db.getRepository(Reservacion).delete({ idReservacion: id });
    return (res.affected ?? 0) > 0;
  }
}