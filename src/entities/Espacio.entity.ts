import { Entity, PrimaryGeneratedColumn, Column, ManyToOne, JoinColumn } from "typeorm";
import { Sede } from "./Sede.entity";
import { TipoEspacio } from "./TipoEspacio.entity";

@Entity({ name: "ESPACIOS" })
export class Espacio {
  @PrimaryGeneratedColumn("identity", { name: "ID_ESPACIO" })
  idEspacio!: number;

  @Column({ name: "ID_SEDE", type: "number" })
  idSede!: number;

  @Column({ name: "ID_TIPO_ESPACIO", type: "number" })
  idTipoEspacio!: number;

  @Column({ name: "NOMBRE", type: "varchar2", length: 60 })
  nombre!: string;

  @Column({ name: "UBICACION", type: "varchar2", length: 100, nullable: true })
  ubicacion!: string | null;

  @Column({ name: "ESTADO", type: "varchar2", length: 15, default: "DISPONIBLE" })
  estado!: string;

  @ManyToOne(() => Sede)
  @JoinColumn({ name: "ID_SEDE" })
  sede?: Sede;

  @ManyToOne(() => TipoEspacio)
  @JoinColumn({ name: "ID_TIPO_ESPACIO" })
  tipoEspacio?: TipoEspacio;
}