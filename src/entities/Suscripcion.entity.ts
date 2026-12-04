import { Entity, PrimaryGeneratedColumn, Column, ManyToOne, JoinColumn } from "typeorm";
import { Usuario } from "./Usuario.entity";
import { Membresia } from "./Membresia.entity";

@Entity({ name: "SUSCRIPCIONES" })
export class Suscripcion {
  @PrimaryGeneratedColumn("identity", { name: "ID_SUSCRIPCION" })
  idSuscripcion!: number;

  @Column({ name: "ID_USUARIO", type: "number" })
  idUsuario!: number;

  @Column({ name: "ID_MEMBRESIA", type: "number" })
  idMembresia!: number;

  @Column({ name: "FECHA_INICIO", type: "date" })
  fechaInicio!: Date;

  @Column({ name: "FECHA_FIN", type: "date" })
  fechaFin!: Date;

  @ManyToOne(() => Usuario)
  @JoinColumn({ name: "ID_USUARIO" })
  usuario?: Usuario;

  @ManyToOne(() => Membresia)
  @JoinColumn({ name: "ID_MEMBRESIA" })
  membresia?: Membresia;
}