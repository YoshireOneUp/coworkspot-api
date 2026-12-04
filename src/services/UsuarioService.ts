import { connectDB } from "@/lib/database";
import { Usuario } from "@/entities/Usuario.entity";
import { UsuarioMapper } from "@/mappers/cowork.mapper";

export class UsuarioService {
  static async listar() {
    const db = await connectDB();
    const rows = await db.getRepository(Usuario).find({ order: { idUsuario: "ASC" } });
    return rows.map(UsuarioMapper.toDTO);
  }

  static async obtenerPorId(id: number) {
    const db = await connectDB();
    const row = await db.getRepository(Usuario).findOneBy({ idUsuario: id });
    return row ? UsuarioMapper.toDTO(row) : null;
  }

  static async crear(data: Partial<Usuario>) {
    const db = await connectDB();
    const repo = db.getRepository(Usuario);
    const tipo = Number(data.idTipoUsuario ?? 1);

    // Respeta constraint ck_usuario_campos_por_tipo de Oracle
    const nuevo = repo.create({
      idTipoUsuario: tipo,
      nombre: data.nombre,
      apellidoPaterno: data.apellidoPaterno,
      apellidoMaterno: data.apellidoMaterno ?? null,
      correo: data.correo,
      telefono: data.telefono ?? null,
      estado: data.estado ?? "ACTIVO",
      fechaRegistro: tipo === 1 ? new Date() : null,
      idSede: tipo === 2 ? Number(data.idSede) : null,
      fechaContratacion: tipo !== 1 ? new Date() : null,
    });

    const guardado = await repo.save(nuevo);
    return UsuarioMapper.toDTO(guardado);
  }

  static async actualizar(id: number, data: Partial<Usuario>) {
    const db = await connectDB();
    const repo = db.getRepository(Usuario);
    const existente = await repo.findOneBy({ idUsuario: id });
    if (!existente) return null;

    repo.merge(existente, {
      nombre: data.nombre ?? existente.nombre,
      apellidoPaterno: data.apellidoPaterno ?? existente.apellidoPaterno,
      apellidoMaterno: data.apellidoMaterno ?? existente.apellidoMaterno,
      correo: data.correo ?? existente.correo,
      telefono: data.telefono ?? existente.telefono,
      estado: data.estado ?? existente.estado,
    });

    const actualizado = await repo.save(existente);
    return UsuarioMapper.toDTO(actualizado);
  }

  static async eliminar(id: number) {
    const db = await connectDB();
    const res = await db.getRepository(Usuario).delete({ idUsuario: id });
    return (res.affected ?? 0) > 0;
  }
}