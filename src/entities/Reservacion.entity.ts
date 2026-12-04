import { Entity, PrimaryGeneratedColumn, Column, ManyToOne, JoinColumn } from "typeorm";
import { Usuario } from "./Usuario.entity";
import { Espacio } from "./Espacio.entity";
import { EstadoReservacion } from "./EstadoReservacion.entity";

@Entity({ name: "RESERVACIONES" })
export class Reservacion {
  @PrimaryGeneratedColumn("identity", { name: "ID_RESERVACION" })
  idReservacion!: number;

  @Column({ name: "ID_USUARIO", type: "number" })
  idUsuario!: number;

  @Column({ name: "ID_ESPACIO", type: "number" })
  idEspacio!: number;

  @Column({ name: "ID_ESTADO_RESERVACION", type: "number" })
  idEstadoReservacion!: number;

  @Column({ name: "FECHA_HORA_INICIO", type: "timestamp" })
  fechaHoraInicio!: Date;

  @Column({ name: "DURACION_HORAS", type: "number" })
  duracionHoras!: number;

  @Column({ name: "FECHA_SOLICITUD", type: "date", nullable: true })
  fechaSolicitud!: Date;

  @ManyToOne(() => Usuario)
  @JoinColumn({ name: "ID_USUARIO" })
  usuario?: Usuario;

  @ManyToOne(() => Espacio)
  @JoinColumn({ name: "ID_ESPACIO" })
  espacio?: Espacio;

  @ManyToOne(() => EstadoReservacion)
  @JoinColumn({ name: "ID_ESTADO_RESERVACION" })
  estadoReservacion?: EstadoReservacion;
}