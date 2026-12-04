import { connectDB } from "@/lib/database";
import { Reservacion } from "@/entities/Reservacion.entity";
import { Espacio } from "@/entities/Espacio.entity";
import { Usuario } from "@/entities/Usuario.entity";
import { Sede } from "@/entities/Sede.entity";
import { Suscripcion } from "@/entities/Suscripcion.entity";
import {
  ReservacionMapper,
  EspacioMapper,
  UsuarioMapper,
  SedeMapper,
  SuscripcionMapper,
} from "@/mappers/cowork.mapper";

export class ReporteService {
  // JOIN 1: Reservaciones + Usuarios + Espacios + Sedes + Estados
  static async obtenerReservacionesDetalladas() {
    const db = await connectDB();
    const rows = await db
      .getRepository(Reservacion)
      .createQueryBuilder("r")
      .innerJoinAndSelect("r.usuario", "u")
      .innerJoinAndSelect("r.espacio", "e")
      .innerJoinAndSelect("e.sede", "s")
      .innerJoinAndSelect("r.estadoReservacion", "er")
      .orderBy("r.fechaHoraInicio", "ASC")
      .getMany();

    return rows.map(ReservacionMapper.toDTO);
  }

  // JOIN 2: Espacios + Sedes + Tipos de Espacio
  static async obtenerEspaciosConSedeYTipo() {
    const db = await connectDB();
    const rows = await db
      .getRepository(Espacio)
      .createQueryBuilder("e")
      .innerJoinAndSelect("e.sede", "s")
      .innerJoinAndSelect("e.tipoEspacio", "te")
      .orderBy("e.idEspacio", "ASC")
      .getMany();

    return rows.map(EspacioMapper.toDTO);
  }

  // JOIN 3: Usuarios + Tipos de Usuario
  static async obtenerUsuariosConRol() {
    const db = await connectDB();
    const rows = await db
      .getRepository(Usuario)
      .createQueryBuilder("u")
      .innerJoinAndSelect("u.tipoUsuario", "tu")
      .orderBy("u.idUsuario", "ASC")
      .getMany();

    return rows.map(UsuarioMapper.toDTO);
  }

  // JOIN 4: Sedes + Direcciones
  static async obtenerSedesConDireccion() {
    const db = await connectDB();
    const rows = await db
      .getRepository(Sede)
      .createQueryBuilder("s")
      .innerJoinAndSelect("s.direccion", "d")
      .orderBy("s.idSede", "ASC")
      .getMany();

    return rows.map(SedeMapper.toDTO);
  }

  // JOIN 5: Suscripciones + Usuarios + Membresías
  static async obtenerSuscripcionesActivas() {
    const db = await connectDB();
    const rows = await db
      .getRepository(Suscripcion)
      .createQueryBuilder("sub")
      .innerJoinAndSelect("sub.usuario", "u")
      .innerJoinAndSelect("sub.membresia", "m")
      .orderBy("sub.fechaFin", "DESC")
      .getMany();

    return rows.map(SuscripcionMapper.toDTO);
  }
}