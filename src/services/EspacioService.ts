import { connectDB } from "@/lib/database";
import { Espacio } from "@/entities/Espacio.entity";
import { EspacioMapper } from "@/mappers/cowork.mapper";

export class EspacioService {
  static async listar() {
    const db = await connectDB();
    const rows = await db.getRepository(Espacio).find({ order: { idEspacio: "ASC" } });
    return rows.map(EspacioMapper.toDTO);
  }

  static async obtenerPorId(id: number) {
    const db = await connectDB();
    const row = await db.getRepository(Espacio).findOneBy({ idEspacio: id });
    return row ? EspacioMapper.toDTO(row) : null;
  }

  static async crear(data: Partial<Espacio>) {
    const db = await connectDB();
    const repo = db.getRepository(Espacio);
    const nuevo = repo.create({
      idSede: Number(data.idSede),
      idTipoEspacio: Number(data.idTipoEspacio),
      nombre: data.nombre,
      ubicacion: data.ubicacion ?? null,
      estado: data.estado ?? "DISPONIBLE",
    });
    return EspacioMapper.toDTO(await repo.save(nuevo));
  }

  static async actualizar(id: number, data: Partial<Espacio>) {
    const db = await connectDB();
    const repo = db.getRepository(Espacio);
    const existente = await repo.findOneBy({ idEspacio: id });
    if (!existente) return null;

    repo.merge(existente, data);
    return EspacioMapper.toDTO(await repo.save(existente));
  }

  static async eliminar(id: number) {
    const db = await connectDB();
    const res = await db.getRepository(Espacio).delete({ idEspacio: id });
    return (res.affected ?? 0) > 0;
  }
}