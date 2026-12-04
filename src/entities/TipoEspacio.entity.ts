import { Entity, PrimaryGeneratedColumn, Column } from "typeorm";

@Entity({ name: "TIPOS_ESPACIO" })
export class TipoEspacio {
  @PrimaryGeneratedColumn("identity", { name: "ID_TIPO_ESPACIO" })
  idTipoEspacio!: number;

  @Column({ name: "NOMBRE", type: "varchar2", length: 50 })
  nombre!: string;

  @Column({ name: "DESCRIPCION", type: "varchar2", length: 200, nullable: true })
  descripcion!: string | null;

  @Column({ name: "CAPACIDAD", type: "number" })
  capacidad!: number;
}