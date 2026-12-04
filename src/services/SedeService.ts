import { connectDB } from "@/lib/database";
import { Sede } from "@/entities/Sede.entity";
import { SedeMapper } from "@/mappers/cowork.mapper";

export class SedeService {
  static async listar() {
    const db = await connectDB();
    const rows = await db.getRepository(Sede).find({ order: { idSede: "ASC" } });
    return rows.map(SedeMapper.toDTO);
  }

  static async obtenerPorId(id: number) {
    const db = await connectDB();
    const row = await db.getRepository(Sede).findOneBy({ idSede: id });
    return row ? SedeMapper.toDTO(row) : null;
  }

  static async crear(data: Partial<Sede>) {
    const db = await connectDB();
    const repo = db.getRepository(Sede);
    const nueva = repo.create({
      idDireccion: Number(data.idDireccion),
      nombre: data.nombre,
      telefono: data.telefono ?? null,
      estado: data.estado ?? "ACTIVA",
    });
    return SedeMapper.toDTO(await repo.save(nueva));
  }

  static async actualizar(id: number, data: Partial<Sede>) {
    const db = await connectDB();
    const repo = db.getRepository(Sede);
    const existente = await repo.findOneBy({ idSede: id });
    if (!existente) return null;

    repo.merge(existente, data);
    return SedeMapper.toDTO(await repo.save(existente));
  }

  static async eliminar(id: number) {
    const db = await connectDB();
    const res = await db.getRepository(Sede).delete({ idSede: id });
    return (res.affected ?? 0) > 0;
  }
}