import { Entity, PrimaryGeneratedColumn, Column } from "typeorm";

@Entity({ name: "MEMBRESIAS" })
export class Membresia {
  @PrimaryGeneratedColumn("identity", { name: "ID_MEMBRESIA" })
  idMembresia!: number;

  @Column({ name: "NOMBRE", type: "varchar2", length: 50 })
  nombre!: string;

  @Column({ name: "DESCRIPCION", type: "varchar2", length: 200, nullable: true })
  descripcion!: string | null;

  @Column({ name: "COSTO", type: "number" })
  costo!: number;

  @Column({ name: "DURACION_DIAS", type: "number" })
  duracionDias!: number;

  @Column({ name: "ESTADO", type: "varchar2", length: 10, default: "ACTIVA" })
  estado!: string;
}