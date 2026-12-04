import { Entity, PrimaryGeneratedColumn, Column, ManyToOne, JoinColumn } from "typeorm";
import { Direccion } from "./Direccion.entity";

@Entity({ name: "SEDES" })
export class Sede {
  @PrimaryGeneratedColumn("identity", { name: "ID_SEDE" })
  idSede!: number;

  @Column({ name: "ID_DIRECCION", type: "number" })
  idDireccion!: number;

  @Column({ name: "NOMBRE", type: "varchar2", length: 60 })
  nombre!: string;

  @Column({ name: "TELEFONO", type: "varchar2", length: 20, nullable: true })
  telefono!: string | null;

  @Column({ name: "ESTADO", type: "varchar2", length: 10, default: "ACTIVA" })
  estado!: string;

  @ManyToOne(() => Direccion)
  @JoinColumn({ name: "ID_DIRECCION" })
  direccion?: Direccion;
}