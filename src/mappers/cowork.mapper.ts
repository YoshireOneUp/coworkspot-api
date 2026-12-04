import { Usuario } from "@/entities/Usuario.entity";
import { Sede } from "@/entities/Sede.entity";
import { Espacio } from "@/entities/Espacio.entity";
import { Membresia } from "@/entities/Membresia.entity";
import { Reservacion } from "@/entities/Reservacion.entity";
import { Suscripcion } from "@/entities/Suscripcion.entity";

export const UsuarioMapper = {
  toDTO(u: Usuario) {
    return {
      id: u.idUsuario,
      nombreCompleto: [u.nombre, u.apellidoPaterno, u.apellidoMaterno]
        .filter(Boolean)
        .join(" "),
      correo: u.correo,
      telefono: u.telefono ?? "No registrado",
      estado: u.estado,
      rol: u.tipoUsuario?.nombre ?? `Tipo #${u.idTipoUsuario}`,
    };
  },
};

export const SedeMapper = {
  toDTO(s: Sede) {
    return {
      id: s.idSede,
      nombre: s.nombre,
      telefono: s.telefono ?? "Sin teléfono",
      estado: s.estado,
      ...(s.direccion && {
        ubicacion: `${s.direccion.tipoVialidad} ${s.direccion.calle} #${s.direccion.numeroExterior}, Col. ${s.direccion.colonia}, ${s.direccion.municipio}`,
      }),
    };
  },
};

export const EspacioMapper = {
  toDTO(e: Espacio) {
    return {
      id: e.idEspacio,
      nombre: e.nombre,
      ubicacion: e.ubicacion ?? "General",
      estado: e.estado,
      ...(e.sede && { sede: e.sede.nombre }),
      ...(e.tipoEspacio && {
        tipo: e.tipoEspacio.nombre,
        capacidad: e.tipoEspacio.capacidad,
      }),
    };
  },
};

export const MembresiaMapper = {
  toDTO(m: Membresia) {
    return {
      id: m.idMembresia,
      nombre: m.nombre,
      descripcion: m.descripcion ?? "",
      costoMXN: Number(m.costo),
      duracionDias: Number(m.duracionDias),
      activa: m.estado === "ACTIVA",
    };
  },
};

export const ReservacionMapper = {
  toDTO(r: Reservacion) {
    return {
      id: r.idReservacion,
      fechaInicio: r.fechaHoraInicio,
      duracionHoras: Number(r.duracionHoras),
      ...(r.usuario && {
        miembro: `${r.usuario.nombre} ${r.usuario.apellidoPaterno}`,
      }),
      ...(r.espacio && {
        espacio: r.espacio.nombre,
        ...(r.espacio.sede && { sede: r.espacio.sede.nombre }),
      }),
      ...(r.estadoReservacion && {
        etapa: r.estadoReservacion.nombre,
      }),
    };
  },
};

export const SuscripcionMapper = {
  toDTO(s: Suscripcion) {
    return {
      id: s.idSuscripcion,
      fechaInicio: s.fechaInicio,
      fechaFin: s.fechaFin,
      miembro: s.usuario
        ? `${s.usuario.nombre} ${s.usuario.apellidoPaterno}`
        : undefined,
      plan: s.membresia?.nombre,
      costoPagado: s.membresia ? Number(s.membresia.costo) : undefined,
    };
  },
};