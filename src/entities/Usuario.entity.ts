import { Entity, PrimaryGeneratedColumn, Column, ManyToOne, JoinColumn } from "typeorm";
import { TipoUsuario } from "./TipoUsuario.entity";
import { Sede } from "./Sede.entity";

@Entity({ name: "USUARIOS" })
export class Usuario {
  @PrimaryGeneratedColumn("identity", { name: "ID_USUARIO" })
  idUsuario!: number;

  @Column({ name: "ID_TIPO_USUARIO", type: "number" })
  idTipoUsuario!: number;

  @Column({ name: "NOMBRE", type: "varchar2", length: 60 })
  nombre!: string;

  @Column({ name: "APELLIDO_PATERNO", type: "varchar2", length: 60 })
  apellidoPaterno!: string;

  @Column({ name: "APELLIDO_MATERNO", type: "varchar2", length: 60, nullable: true })
  apellidoMaterno!: string | null;

  @Column({ name: "CORREO", type: "varchar2", length: 100 })
  correo!: string;

  @Column({ name: "TELEFONO", type: "varchar2", length: 20, nullable: true })
  telefono!: string | null;

  @Column({ name: "ESTADO", type: "varchar2", length: 10, default: "ACTIVO" })
  estado!: string;

  @Column({ name: "FECHA_REGISTRO", type: "date", nullable: true })
  fechaRegistro!: Date | null;

  @Column({ name: "ID_SEDE", type: "number", nullable: true })
  idSede!: number | null;

  @Column({ name: "FECHA_CONTRATACION", type: "date", nullable: true })
  fechaContratacion!: Date | null;

  @ManyToOne(() => TipoUsuario)
  @JoinColumn({ name: "ID_TIPO_USUARIO" })
  tipoUsuario?: TipoUsuario;

  @ManyToOne(() => Sede)
  @JoinColumn({ name: "ID_SEDE" })
  sede?: Sede;
}