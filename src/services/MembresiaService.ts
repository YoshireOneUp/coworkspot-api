import { connectDB } from "@/lib/database";
import { Membresia } from "@/entities/Membresia.entity";
import { MembresiaMapper } from "@/mappers/cowork.mapper";

export class MembresiaService {
  static async listar() {
    const db = await connectDB();
    const rows = await db.getRepository(Membresia).find({ order: { idMembresia: "ASC" } });
    return rows.map(MembresiaMapper.toDTO);
  }

  static async obtenerPorId(id: number) {
    const db = await connectDB();
    const row = await db.getRepository(Membresia).findOneBy({ idMembresia: id });
    return row ? MembresiaMapper.toDTO(row) : null;
  }

  static async crear(data: Partial<Membresia>) {
    const db = await connectDB();
    const repo = db.getRepository(Membresia);
    const nueva = repo.create({
      nombre: data.nombre,
      descripcion: data.descripcion ?? null,
      costo: Number(data.costo),
      duracionDias: Number(data.duracionDias),
      estado: data.estado ?? "ACTIVA",
    });
    return MembresiaMapper.toDTO(await repo.save(nueva));
  }

  static async actualizar(id: number, data: Partial<Membresia>) {
    const db = await connectDB();
    const repo = db.getRepository(Membresia);
    const existente = await repo.findOneBy({ idMembresia: id });
    if (!existente) return null;

    repo.merge(existente, data);
    return MembresiaMapper.toDTO(await repo.save(existente));
  }

  static async eliminar(id: number) {
    const db = await connectDB();
    const res = await db.getRepository(Membresia).delete({ idMembresia: id });
    return (res.affected ?? 0) > 0;
  }
}