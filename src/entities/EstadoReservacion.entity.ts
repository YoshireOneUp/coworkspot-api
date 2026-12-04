import { Entity, PrimaryGeneratedColumn, Column } from "typeorm";

@Entity({ name: "ESTADOS_RESERVACION" })
export class EstadoReservacion {
  @PrimaryGeneratedColumn("identity", { name: "ID_ESTADO_RESERVACION" })
  idEstadoReservacion!: number;

  @Column({ name: "NOMBRE", type: "varchar2", length: 15 })
  nombre!: string;

  @Column({ name: "DESCRIPCION", type: "varchar2", length: 150, nullable: true })
  descripcion!: string | null;

  @Column({ name: "ORDEN", type: "number" })
  orden!: number;
}